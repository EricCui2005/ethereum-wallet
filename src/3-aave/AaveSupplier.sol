// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "src/3-aave/interfaces/IAaveSupplier.sol";
import "src/3-aave/interfaces/IPool.sol";
import "src/3-aave/interfaces/IWETH.sol";
import "src/3-aave/AaveAddresses.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AaveSupplier is IAaveSupplier {
    IPool private pool;
    IWETH private weth;
    
    constructor() {
        pool = IPool(AaveAddresses.POOL);
        weth = IWETH(AaveAddresses.WETH);
    }

    function depositERC20(address asset, uint256 amount) external {

        // Approve the Aave Pool to spend our tokens
        IERC20(asset).approve(address(pool), amount);
        
        // Supply tokens to Aave
        pool.supply(asset, amount, address(this), 0);
    }

    function withdrawERC20(address asset, uint256 amount, address recipient) external {

        // Withdraw tokens from Aave and send to recipient
        pool.withdraw(asset, amount, recipient);
    }

    function depositEth() external payable {

        // Get total ETH balance (contract balance + msg.value)
        uint256 totalEth = address(this).balance;
        
        // Wrap all ETH to WETH
        weth.deposit{value: totalEth}();
        
        // Approve Aave Pool to spend WETH
        IERC20(address(weth)).approve(address(pool), totalEth);
        
        // Supply WETH to Aave
        pool.supply(address(weth), totalEth, address(this), 0);
    }

    function withdrawEth(address recipient) external returns (uint256) {
        
        // Get our aWETH balance (this is how much we can withdraw)
        address aWETH = AaveAddresses.getAToken(address(weth));
        uint256 aWethBalance = IERC20(aWETH).balanceOf(address(this));
        
        // Withdraw all WETH from Aave (use type(uint256).max to withdraw all)
        pool.withdraw(address(weth), aWethBalance, address(this));
        
        // Get the WETH balance we received
        uint256 wethBalance = IERC20(address(weth)).balanceOf(address(this));
        
        // Unwrap WETH to ETH
        weth.withdraw(wethBalance);
        
        // Send ETH to recipient
        (bool success, ) = recipient.call{value: wethBalance}("");
        require(success, "ETH transfer failed");
        
        return wethBalance;
    }
    
    // Allow contract to receive ETH (needed for WETH unwrapping)
    receive() external payable {}
}
