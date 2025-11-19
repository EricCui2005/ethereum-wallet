// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "src/2-multisig/interfaces/IMultisigWallet.sol";

contract MultisigWallet is IMultisigWallet {
// Event emitted when an action is executed

    // Array of admin addresses
    address[] public admins;
    
    // Mapping action hashes to a map of admin addresses and their approval status of the action
    mapping(bytes32 => mapping(address => bool)) public approvals;

    // Constructor to set the admins
    constructor(address[] memory _admins) {

        // Check to make sure there are exactly 3 admins
        if (_admins.length != 3) {
            revert BadConfig();
        }
        
        // Check for null addresses and uniqueness
        for (uint256 i = 0; i < _admins.length; i++) {

            // Null checking
            if (_admins[i] == address(0)) {
                revert BadConfig();
            }

            // Address-uniqueness check
            for (uint256 j = i + 1; j < _admins.length; j++) {
                if (_admins[i] == _admins[j]) {
                    revert BadConfig();
                }
            }
        }
        
        // Setting admins array after all checks pass
        admins = _admins;
    }
    
    // Helper function to check if an address is a stored admin address
    function isAdmin(address addr) internal view returns (bool) {
        for (uint256 i = 0; i < admins.length; i++) {
            if (admins[i] == addr) {
                return true;
            }
        }
        return false;
    }
    
    // Helper function to count how many approvals an action has
    function getApprovalCount(bytes32 actionHash) internal view returns (uint256) {
        uint256 count = 0;
        for (uint256 i = 0; i < admins.length; i++) {
            if (approvals[actionHash][admins[i]]) {
                count++;
            }
        }
        return count;
    }

    // Function to approve an action (passed in as byte data)
    function approve(bytes calldata action) external {

        // Only admins can approve
        if (!isAdmin(msg.sender)) {
            revert NotAuthorized();
        }
        
        // Get the hash of the action for fixed-size mapping
        bytes32 actionHash = keccak256(action);
        
        // Check if this admin has already approved this action
        if (approvals[actionHash][msg.sender]) {
            revert AlreadyApproved();
        }
        
        // Record the approval
        approvals[actionHash][msg.sender] = true;
        
        // Emit the Approved event
        emit Approved(msg.sender, action);
    }

    function execute(bytes calldata action) external {

        // Get the hash of the action
        bytes32 actionHash = keccak256(action);
        
        // Count current approvals
        uint256 approvalCount = getApprovalCount(actionHash);
        
        // If the caller is an admin and hasn't approved yet, additionally count their approval
        if (isAdmin(msg.sender) && !approvals[actionHash][msg.sender]) {
            approvals[actionHash][msg.sender] = true;
            approvalCount++;
            emit Approved(msg.sender, action);
        }
        
        // Check if we have at least 2 approvals
        if (approvalCount < 2) {
            revert NotAuthorized();
        }
        
        // Clear approvals to prevent re-execution
        for (uint256 i = 0; i < admins.length; i++) {
            approvals[actionHash][admins[i]] = false;
        }
        
        // If multisig conditions are met, execute action
        (bool success,) = address(this).call(action);
        require(success);

        // Emit the executed event
        emit Executed(msg.sender, action);
    }

    // Function to transfer ETH to a recipient
    function transferEth(address payable recipient, uint256 amount) external {

        // MUST be called through execute() only
        if (msg.sender != address(this)) revert NotAuthorized();
        
        // Check sufficient balance
        require(address(this).balance >= amount, "Insufficient balance");

        // Transfer funds
        (bool success,) = recipient.call{value: amount}("");
        if (!success) revert FailedTransfer();
    }
}
