// SPDF-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {ProtocolToken} from "../src/ProtocolToken.sol";

contract DeployProtocolToken is Script {
    uint256 public constant MAX_SUPPLY = 1_000_000 ether;
    uint256 public constant INITIAL_SUPPLY = 100_000  ether;

    function run() external returns(ProtocolToken) {
        // 1. Start transaction broadcast to network
        vm.startBroadcast();

        ProtocolToken token = new ProtocolToken(
            "Protocol Token",
            "PROT",
            MAX_SUPPLY,
            INITIAL_SUPPLY
        );

        // 2. Stop transaction broadcast
        vm.stopBroadcast();

        console.log("ProtocolToken succesfully deployed at:", address(token));
        return token;
    }
}