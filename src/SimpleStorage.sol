// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract SimpleStorage {
    event NumberStored(uint256 indexed newNumber, address indexed sender);
    
    uint256 public favoriteNumber;
    address public immutable owner;

    constructor() {
        owner = msg.sender;
    }

    function store(uint256 _newNumber) external {
        favoriteNumber = _newNumber;
        emit NumberStored(_newNumber, msg.sender);
    }

    function incrementNumber() external {
        favoriteNumber += 1;
    }
}
