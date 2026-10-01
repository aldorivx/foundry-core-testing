// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

error MaxSupplyReached();
error MintFeeIncorrect(uint256 sent, uint256 required);
error TransferFailed();

contract Web3DeveloperNFT is ERC721, Ownable {
    uint256 public constant MINT_FEE = 0.05 ether;
    uint256 public constant MAX_SUPPLY = 100;
    uint256 private s_tokenCounter;

    constructor() ERC721("Web3 Developer Credential", "DEVNFT") Ownable(msg.sender) {}

    function mintNFT() external payable returns (uint256) {
        if (msg.value != MINT_FEE) {
            revert MintFeeIncorrect(msg.value, MINT_FEE);
        }

        if (s_tokenCounter >= MAX_SUPPLY) {
            revert MaxSupplyReached();
        }

        uint256 newItemId = s_tokenCounter;
        s_tokenCounter += 1;

        _safeMint(msg.sender, newItemId);
        return newItemId;
    }

    function withdrawFees() external onlyOwner {
        uint256 balance = address(this).balance;
        (bool success,) = payable(owner()).call{value: balance}("");
        if (!success) revert TransferFailed();
    }

    function totalSupply() external view returns (uint256) {
        return s_tokenCounter;
    }

    function tokenURI(uint256 _tokenId) public view override returns(string memory) {
        _requireOwned(_tokenId);
        return "ipfs://QmWeb3DeveloperCertificatesMetadata/";
    }
}
