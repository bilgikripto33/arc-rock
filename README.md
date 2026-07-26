# ARC ROCK — Ancient Stone Puzzle on Arc

A 3D rolling-stone puzzle built for **Arc Testnet** (Chain ID `5042002`),
with an **on-chain leaderboard** and NFT mint zones for top players.

- **Live app:** _add your Vercel link here_
- **Contract (Arc Testnet):** [`0x39Ba2b1Efbb83373b5C4498e9e0077367A6236F7`](https://testnet.arcscan.app/address/0x39Ba2b1Efbb83373b5C4498e9e0077367A6236F7)
- **Explorer:** https://testnet.arcscan.app

## What it is

Tip the ancient rune-carved rock across floating stone platforms and drop it into
the mainframe slot **standing**. Levels are **procedurally generated from the level
number**, so every player faces the same Level N. As you climb, new mechanics unlock:

- **STONE (1–16):** learn to roll, first pressure plates + stone bridges (soft plates).
- **RUIN (17–39):** ancient pressure plates that only accept a standing rock, cracked slabs.
- **OBSIDIAN (40–69):** move limits — burn extra steps and the level fails.

Levels **1–69** are the current on-chain campaign.

## On-chain leaderboard

All scoring lives in [`ArcRockLeaderboard.sol`](contract/src/ArcRockLeaderboard.sol).
The design is deliberately simple and **cheat-resistant**:

- **Score is derived on-chain:** `score(level) = 1000 + level × 30`. Players cannot
  inflate scores by lying about par or moves.
- **Sequential completion:** you must clear level N-1 before level N counts.
- **Level scores are paid once.** Replays only lower your `bestMoves` (tiebreaker).
- **Ranking:** total score DESC, then total moves ASC.
- **Level cap:** `MAX_LEVEL = 69`.

The frontend calls `submitLevel(level, moves)` after each clear. The wallet is the
identity — no accounts, no usernames.

## Mint zones (Arc Rock Genesis)

- **Rank 1 – 1000 → GTD MINT**
- **Rank 1001 – 3000 → FCFS MINT**

## Project structure

```
arc-rock/
├── index.html           # game (single file, no build)
├── assets/              # menu.jpg, bg.jpg
└── contract/
    ├── src/ArcRockLeaderboard.sol
    ├── script/DeployArcRock.s.sol
    ├── foundry.toml
    └── .env.example
```

## Run locally

Browser wallets don't inject into `file://`, so serve over http:

```bash
cd arc-rock
python3 -m http.server 8000
# open http://localhost:8000
```

## Deploy the leaderboard (Foundry)

```bash
cd contract
forge install foundry-rs/forge-std
cp .env.example .env      # fill in PRIVATE_KEY (test wallet, no 0x)
source .env
forge script script/DeployArcRock.s.sol:DeployArcRock \
  --rpc-url arc_testnet --broadcast
```

Copy the printed address into the `LEADERBOARD` constant in `arc-rock/index.html`.

## Controls

- **← ↑ → ↓ / WASD** — roll the rock
- **R** — retry current level
- **Esc** — main menu

## Security

- `contract/.env` is gitignored — never commit private keys.
- `.env.example` is safe (no secrets).
- Testnet only — do not use mainnet funds.
