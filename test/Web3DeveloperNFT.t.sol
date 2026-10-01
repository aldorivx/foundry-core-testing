// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {Web3DeveloperNFT, MaxSupplyReached, MintFeeIncorrect, TransferFailed} from "../src/Web3DeveloperNFT.sol";
import {IERC721Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract Web3DeveloperNFTTest is Test {
    Web3DeveloperNFT public nft;
    address public owner = makeAddr("owner");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() external {
        vm.prank(owner);
        nft = new Web3DeveloperNFT();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function test_InitialMetadata() public view {
        assertEq(nft.name(), "Web3 Developer Credential");
        assertEq(nft.symbol(), "DEVNFT");
        assertEq(nft.totalSupply(), 0);
    }

    function test_AliceCanMintNFT() public {
        vm.prank(alice);
        uint256 tokenId = nft.mintNFT{value: 0.05 ether}();

        assertEq(tokenId, 0);
        assertEq(nft.ownerOf(0), alice);
        assertEq(nft.balanceOf(alice), 1);
        assertEq(nft.totalSupply(), 1);
        assertEq(address(nft).balance, 0.05 ether);
    }

    function test_RevertWhen_FeeIsIncorrect() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(MintFeeIncorrect.selector, 0.01 ether, 0.05 ether));
        nft.mintNFT{value: 0.01 ether}();
    }

    function test_TransferNFT() public {
        vm.prank(alice);
        nft.mintNFT{value: 0.05 ether}();

        // Alice Transfer NFT with Id 0 to Bob
        vm.prank(alice);
        nft.transferFrom(alice, bob, 0);

        assertEq(nft.ownerOf(0), bob);
        assertEq(nft.balanceOf(alice), 0);
        assertEq(nft.balanceOf(bob), 1);
    }

    function test_RevertWhen_UnauthorizedTransfer() public {
        vm.prank(alice);
        nft.mintNFT{value: 0.05 ether}();

        // Bob try to transfer Alice's token without permission
        vm.prank(bob);
        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721InsufficientApproval.selector, bob, 0));
        nft.transferFrom(alice, bob, 0);
    }

    function test_OwnerCanWithdraw() public {
        vm.prank(alice);
        nft.mintNFT{value: 0.05 ether}();

        vm.prank(nft.owner());
        nft.withdrawFees();

        assertEq(address(nft).balance, 0);
        assertEq(nft.owner().balance, 0.05 ether);
    }

    function test_TokenURIReturnCorrectBaseURI() public {
        vm.prank(alice);
        nft.mintNFT{value: 0.05 ether}();

        assertEq(nft.tokenURI(0), "ipfs://QmWeb3DeveloperCertificatesMetadata/");

        vm.expectRevert(
            abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, 55)
        );
        nft.tokenURI(55);
    }
}
