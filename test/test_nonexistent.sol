// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "src/0-basic/BasicWallet.sol";

contract TestNonExistent is Test {
    BasicWallet wallet;
    address owner;
    
    function setUp() public {
        owner = address(this);
        wallet = new BasicWallet();
        
        // Fund the wallet with 10 ETH
        vm.deal(address(wallet), 10 ether);
    }
    
    function testTransferToNonExistentAddress() public {
        // Create a random address that has never been used
        address payable nonExistentAddr = payable(address(0x1234567890123456789012345678901234567890));
        
        // Check: address has zero balance before
        uint256 balanceBefore = nonExistentAddr.balance;
        console.log("Balance before:", balanceBefore);
        assertEq(balanceBefore, 0);
        
        // Transfer to the "non-existent" address
        wallet.transferEth(nonExistentAddr, 1 ether);
        
        // Check: address now has the ETH!
        uint256 balanceAfter = nonExistentAddr.balance;
        console.log("Balance after:", balanceAfter);
        assertEq(balanceAfter, 1 ether);
        
        // The transfer SUCCEEDED even though the address didn't "exist"
        console.log("Transfer to non-existent address: SUCCESS");
    }
}
