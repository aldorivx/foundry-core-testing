// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {DonationVault, DonationTooLow, UnauthorizeCaller} from "../src/DonationVault.sol";

contract TestDonationVault is Test {
    DonationVault public vault;
    address public owner;
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() external {
        owner = address(this);
        vault = new DonationVault();

        // Injeksi saldo awal
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function test_AliceCanDonate() public {
        vm.prank(alice);
        vault.donate{value: 1 ether}();

        assertEq(vault.donorBalances(alice), 1 ether);
        assertEq(vault.totalDonations(), 1 ether);
        assertEq(address(vault).balance, 1 ether);
    }

    function test_RevertWhen_DonationBellowMinimum() public {
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(DonationTooLow.selector, 0.005 ether, 0.01 ether)
        );
        vault.donate{value: 0.005 ether}();
    }

    function test_RevertWhen_NonOwnerWithdraws() public {
        vm.prank(alice);
        vault.donate{value: 1 ether}();

        vm.prank(bob);
        vm.expectRevert(UnauthorizeCaller.selector);
        vault.withdraw();
    }

    function test_OwnerCanWithdraw() public {
        vm.prank(alice);
        vault.donate{value: 2 ether}();

        uint256 ownerBalanceBefore = address(this).balance;

        vault.withdraw();

        assertEq(address(vault).balance, 0);
        assertEq(address(this).balance, ownerBalanceBefore + 2 ether);
    }

    function test_MultipleDonorsAccumulate() public {
        vm.prank(alice);
        vault.donate{value: 1.5 ether}();

        vm.prank(bob);
        vault.donate{value: 2.5 ether}();

        assertEq(vault.donorBalances(alice), 1.5 ether);
        assertEq(vault.donorBalances(bob), 2.5 ether);
        assertEq(vault.totalDonations(), 4 ether);
    }

    receive() external payable {}
}