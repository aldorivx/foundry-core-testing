// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

error ExceedsMaxSupply(uint256 attemptedTotal, uint256 maxSupply);

contract ProtocolToken is ERC20, Ownable {
    uint256 public immutable maxSupply;

    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _maxSupply,
        uint256 _initialSupply    
    ) ERC20(_name, _symbol) Ownable(msg.sender) {
        maxSupply = _maxSupply;
        if(_initialSupply > _maxSupply) {
            revert ExceedsMaxSupply(_initialSupply, _maxSupply);
        }
        _mint(msg.sender, _initialSupply);
    }

    function mint(address _to, uint256 _amount) external onlyOwner {
        if(totalSupply() + _amount > maxSupply) {
            revert ExceedsMaxSupply(totalSupply() + _amount, maxSupply);
        }
        _mint(_to, _amount);
    }
    function burn(uint256 _amount) external {
        _burn(msg.sender, _amount);
    }
}