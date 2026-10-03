// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {ProtocolToken, ExceedsMaxSupply} from "../src/ProtocolToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract ProtocolTokenTest is Test {
    ProtocolToken public token;
    address public deployer = address(this);
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 public constant MAX_SUPPLY = 10_000 ether;
    uint256 public constant INITIAL_SUPPLY = 1_000 ether;

    function setUp() external {
        token = new ProtocolToken("Protocol Token", "PROT", MAX_SUPPLY, INITIAL_SUPPLY);
    }

    function test_InitialState() public view {
        assertEq(token.name(), "Protocol Token");
        assertEq(token.symbol(), "PROT");
        assertEq(token.decimals(), 18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY);
        assertEq(token.maxSupply(), MAX_SUPPLY);
    }

    function test_OwnerCanMintWithinCap() public {
        uint256 mintAmount = 500 ether;
        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY + mintAmount);
    }

    function test_RevertWhen_NonOwnerMints() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        token.mint(alice, 100 ether);
    }

    function test_RevertWhen_MintExceedsCap() public {
        uint256 excessiveAmount = MAX_SUPPLY - INITIAL_SUPPLY + 1;

        vm.expectRevert(abi.encodeWithSelector(ExceedsMaxSupply.selector, INITIAL_SUPPLY + excessiveAmount, MAX_SUPPLY));
        token.mint(alice, excessiveAmount);
    }

    function test_TransferBetweenUsers() public {
        token.transfer(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);

        vm.prank(alice);
        token.transfer(bob, 40 ether);

        assertEq(token.balanceOf(alice), 60 ether);
        assertEq(token.balanceOf(bob), 40 ether);
    }

    function test_UserCanBurnOwnTokens() public {
        token.transfer(alice, 100 ether);
        vm.prank(alice);
        token.burn(30 ether);

        assertEq(token.balanceOf(alice), 70 ether);
        assertEq(token.totalSupply(), INITIAL_SUPPLY - 30 ether);
    }

    function testFuzz_TransferMaintainsTotalSupply(uint256 transferAmount) public {
        transferAmount = bound(transferAmount, 1 wei, 1000 ether);

        token.transfer(alice, transferAmount);
        assertEq(token.balanceOf(deployer) + token.balanceOf(alice), 1_000 ether);
    }
}
