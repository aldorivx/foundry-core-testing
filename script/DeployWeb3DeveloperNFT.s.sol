// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {Web3DeveloperNFT} from "../src/Web3DeveloperNFT.sol";

contract DeployWeb3DeveloperNFT is Script {
    Web3DeveloperNFT public nft;
    function run() external returns(Web3DeveloperNFT) {
        vm.startBroadcast();

        nft = new Web3DeveloperNFT();
        
        vm.stopBroadcast();

    console.log("Successfully deployed Web3DeveloperNFT contract at => ", address(nft));
    return nft;
    }
}