// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "src/1-erc20/interfaces/IERC20Wallet.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

using SafeERC20 for IERC20;

contract ERC20Wallet is IERC20Wallet {
    address public owner;

    // Constructor used to set owner when the contract is deployed
    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}

    // Transfer ETH to a recipient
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
        
        // Use SafeERC20 to handle tokens that don't return bool (like USDT)
        IERC20(token).safeTransfer(recipient, amount);
    }

    function approveERC20(address token, address spender, uint256 amount) external {
        
        // Check authorization
        if (msg.sender != owner) revert NotAuthorized();
        
        // Use forceApprove to handle changing approvals safely
        // This works even if there's an existing non-zero allowance
        IERC20(token).forceApprove(spender, amount);
    }
}
