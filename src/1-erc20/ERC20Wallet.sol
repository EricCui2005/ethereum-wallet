// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "src/1-erc20/interfaces/IERC20Wallet.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

using SafeERC20 for IERC20;

contract ERC20Wallet is IERC20Wallet {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}


    function transferEth(address payable recipient, uint256 amount) external {
        
        // Check authorization
        // revert keyword stops execution and undoes all changes in the current transaction
        if (msg.sender != owner) revert NotAuthorized();

        // Check sufficient balance
        require(address(this).balance >= amount, "Insufficient balance");

        // Transfer funds
        (bool success,) = recipient.call{value: amount}("");
        if (!success) revert FailedTransfer();
    }

    function transferERC20(address token, address recipient, uint256 amount) external {

        // Check authorization
        if (msg.sender != owner) revert NotAuthorized();
        
        // Call the token contract's transfer function
        bool success = IERC20(token).transfer(recipient, amount);
        if (!success) revert FailedTransfer();
    }

    function approveERC20(address token, address spender, uint256 amount) external {
        
        // Check authorization
        if (msg.sender != owner) revert NotAuthorized();
        
        // Call the token contract's approve function
        // This allows 'spender' to spend up to 'amount' of this wallet's tokens
        bool success = IERC20(token).approve(spender, amount);
        if (!success) revert FailedTransfer();
    }
}
