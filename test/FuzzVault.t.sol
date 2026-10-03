// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {FuzzVault} from "../src/FuzzVault.sol";

/**
 *@dev Implements property-based fuzz tests with bound helper
 */ 
contract FuzzVaultTest is Test {
    FuzzVault public vault;
    address public user = makeAddr("fuzzUser");

    function setUp() external {
        vault = new FuzzVault();
    }
    // Fuzz Test 1: Menguji deposit dengan berbagai variasi nominal acak
    function testFuzz_Deposit(uint256 amount) public {
        // Batasi nilai deposit antara 1 eri hingga 100 ether
        amount = bound(amount, 1 wei, 100 ether);

        vm.deal(user, amount);
        vm.prank(user);
        vault.deposit{value: amount}();

        assertEq(vault.balances(user), amount);
        assertEq(vault.totalVaultBalance(), amount);
        assertEq(address(vault).balance, amount);
    } 

    // Fuzz Test 2: Menguji siklus deposit dan penarikan sebagian secara dinamis
    function testFuzz_Withdraw(uint256 depositAmount, uint256 withdrawAmount) public {
        depositAmount = bound(depositAmount, 1 ether, 50 ether);
        withdrawAmount = bound(withdrawAmount, 1 wei, depositAmount);

        vm.deal(user, depositAmount);
        vm.prank(user);
        vault.deposit{value: depositAmount}();

        vm.prank(user);
        vault.withdraw(withdrawAmount);

        assertEq(vault.balances(user), depositAmount - withdrawAmount);
        assertEq(vault.totalVaultBalance(), depositAmount - withdrawAmount);
        assertEq(address(vault).balance, depositAmount - withdrawAmount);
    }
}