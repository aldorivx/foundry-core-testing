// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

error ZeroDepositAmount();
error InsufficientBalance();
error TransferFailed();

contract FuzzVault {
    mapping(address => uint256) public balances;
    uint256 public totalVaultBalance;

    function deposit() external payable {
        if(msg.value == 0) revert ZeroDepositAmount();

        balances[msg.sender] += msg.value;
        totalVaultBalance += msg.value;
    }

    function withdraw(uint256 _amount) external {
        if(_amount == 0) revert ZeroDepositAmount();
        if(balances[msg.sender] < _amount) revert InsufficientBalance();

        balances[msg.sender] -= _amount;
        totalVaultBalance -= _amount;

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        if(!success) revert TransferFailed();
    }
}