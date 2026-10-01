// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

error DonationTooLow(uint256 sent, uint256 minimum);
error UnauthorizeCaller();
error TransferFailed();

contract DonationVault {
    event Donated(address indexed donatur, uint256 indexed amount);
    event Withdrawn(address indexed caller, uint256 amount);

    address public immutable owner;
    uint256 public constant MINIMUM_DONATION = 0.01 ether;

    mapping(address => uint256) public donorBalances;
    uint256 public totalDonations;

    constructor() {
        owner = msg.sender;
    }

    function donate() external payable {
        if (msg.value < MINIMUM_DONATION) revert DonationTooLow(msg.value, MINIMUM_DONATION);

        donorBalances[msg.sender] += msg.value;
        totalDonations += msg.value;
    }

    function withdraw() external onlyOwner {
        uint256 contractBalance = address(this).balance;
        (bool success,) = payable(owner).call{value: contractBalance}("");
        if (!success) revert TransferFailed();
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert UnauthorizeCaller();
        _;
    }
}
