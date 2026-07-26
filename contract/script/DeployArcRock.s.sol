// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ArcRockLeaderboard} from "../src/ArcRockLeaderboard.sol";

/**
 * Deploy ArcRockLeaderboard to Arc Testnet.
 *
 * Usage (from contract/ folder):
 *   source .env
 *   forge script script/DeployArcRock.s.sol:DeployArcRock \
 *     --rpc-url arc_testnet --broadcast
 *
 * Required env: PRIVATE_KEY (test wallet, no 0x prefix).
 */
contract DeployArcRock is Script {
    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);
        ArcRockLeaderboard lb = new ArcRockLeaderboard();
        vm.stopBroadcast();
        console.log("ArcRockLeaderboard deployed at:", address(lb));
    }
}
