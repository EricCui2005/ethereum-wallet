// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "src/0-basic/interfaces/IBasicWallet.sol";

contract BasicWallet is IBasicWallet {
    address public owner;

    // ... your code here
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
}
