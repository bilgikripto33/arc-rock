// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title  ArcRockLeaderboard
 * @notice On-chain leaderboard for Arc Rock on Arc Testnet.
 *
 *         Anti-cheat design (MVP):
 *         - Score is DERIVED on-chain from the level number only:
 *              score(level) = BASE_SCORE + PER_LEVEL_BONUS * level
 *           Players cannot inflate scores by lying about `par` or `moves`.
 *         - Players must complete levels IN ORDER (1 → 2 → 3 ...).
 *         - Every level pays out its score exactly ONCE per wallet. Replays
 *           can only lower `bestMoves` (used as the tiebreaker), never score.
 *         - `MAX_LEVEL` is capped at 69 for this launch.
 *
 *         Ranking key: (totalScore DESC, totalMoves ASC, firstSeen ASC).
 *         The frontend does the sort off-chain over the small player set.
 */
contract ArcRockLeaderboard {
    uint16 public constant MAX_LEVEL = 69;
    uint32 public constant BASE_SCORE = 1000;
    uint32 public constant PER_LEVEL_BONUS = 30;
    uint16 public constant MAX_MOVES = 500;
    uint16 public constant MIN_MOVES = 1;

    struct PlayerData {
        uint32 totalScore;
        uint32 totalMoves;
        uint16 highestLevel;
        uint64 firstSeen;
        uint64 lastUpdate;
    }

    mapping(address => PlayerData) public data;
    // wallet -> level -> best (lowest) move count. 0 = not completed yet.
    mapping(address => mapping(uint16 => uint16)) public bestMoves;

    address[] public players;
    mapping(address => bool) private known;

    event LevelCompleted(address indexed player, uint16 indexed level, uint16 moves, uint32 addedScore, uint32 totalScore);
    event MovesImproved(address indexed player, uint16 indexed level, uint16 oldMoves, uint16 newMoves);

    error BadLevel();
    error BadMoves();
    error OutOfOrder();
    error LevelLocked();

    /**
     * @notice Submit a completed level. Awards score the first time only.
     * @param level  Level number in [1, MAX_LEVEL].
     * @param moves  Move count used to finish the level.
     */
    function submitLevel(uint16 level, uint16 moves) external {
        if (level == 0 || level > MAX_LEVEL) revert BadLevel();
        if (moves < MIN_MOVES || moves > MAX_MOVES) revert BadMoves();

        PlayerData storage p = data[msg.sender];
        uint16 prev = bestMoves[msg.sender][level];

        // Enforce sequential completion for the FIRST clear of each level.
        if (prev == 0) {
            if (level > 1 && bestMoves[msg.sender][level - 1] == 0) revert OutOfOrder();

            bestMoves[msg.sender][level] = moves;
            uint32 add = BASE_SCORE + uint32(PER_LEVEL_BONUS) * uint32(level);
            p.totalScore += add;
            p.totalMoves += moves;
            if (level > p.highestLevel) p.highestLevel = level;
            p.lastUpdate = uint64(block.timestamp);

            if (!known[msg.sender]) {
                known[msg.sender] = true;
                p.firstSeen = uint64(block.timestamp);
                players.push(msg.sender);
            }
            emit LevelCompleted(msg.sender, level, moves, add, p.totalScore);
        } else if (moves < prev) {
            // Improved a personal record — update tiebreaker moves, no score change.
            p.totalMoves = p.totalMoves - prev + moves;
            p.lastUpdate = uint64(block.timestamp);
            bestMoves[msg.sender][level] = moves;
            emit MovesImproved(msg.sender, level, prev, moves);
        }
        // else: same or worse than personal best — no-op
    }

    // ---------- views ----------

    function playerCount() external view returns (uint256) { return players.length; }

    /// @notice Read a page of the raw player list for the frontend to sort.
    function getPlayers(uint256 offset, uint256 limit)
        external
        view
        returns (
            address[] memory addrs,
            uint32[] memory totalScores,
            uint32[] memory totalMoves,
            uint16[] memory highests,
            uint64[] memory firstSeen
        )
    {
        uint256 total = players.length;
        if (offset >= total) {
            return (new address[](0), new uint32[](0), new uint32[](0), new uint16[](0), new uint64[](0));
        }
        uint256 end = offset + limit;
        if (end > total) end = total;
        uint256 n = end - offset;
        addrs = new address[](n);
        totalScores = new uint32[](n);
        totalMoves = new uint32[](n);
        highests = new uint16[](n);
        firstSeen = new uint64[](n);
        for (uint256 i = 0; i < n; i++) {
            address a = players[offset + i];
            PlayerData memory pd = data[a];
            addrs[i] = a;
            totalScores[i] = pd.totalScore;
            totalMoves[i] = pd.totalMoves;
            highests[i] = pd.highestLevel;
            firstSeen[i] = pd.firstSeen;
        }
    }
}
