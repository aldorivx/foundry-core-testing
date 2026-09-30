// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

contract SimpleStorageTest is Test {
    SimpleStorage public simpleStorage;

    function setUp() external {
        simpleStorage = new SimpleStorage();
    }

    function test_InitialFavoriteNumberIsZero() public view {
        assertEq(simpleStorage.favoriteNumber(), 0);
    }

    function test_CanStoreNumber() public {
        simpleStorage.store(77);
        assertEq(simpleStorage.favoriteNumber(), 77);
    }

    function test_CanIncrement() public {
        simpleStorage.store(10);
        simpleStorage.incrementNumber();
        assertEq(simpleStorage.favoriteNumber(), 11);
    }
}
