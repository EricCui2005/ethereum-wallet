# Programmable Ethereum Wallet

A smart contract wallet on Ethereum with progressively advanced features — from basic ETH transfers to multisig authorization and DeFi yield integration via Aave V3.

## Overview

Rather than relying on a simple EOA (Externally Owned Account), this project implements a wallet as a smart contract with programmable access control. Each module builds on the last, demonstrating the power of on-chain programmable money.

## Features

### Basic Wallet (`src/0-basic/BasicWallet.sol`)
- Owner-based access control with ETH send/receive
- Uses low-level calls instead of Solidity's `transfer` for forward-compatibility and reentrancy safety

### ERC-20 Token Wallet (`src/1-erc20/ERC20Wallet.sol`)
- Safe token transfers and approval management via OpenZeppelin's `SafeERC20`
- Handles quirks of non-standard tokens (e.g., USDT missing return values)

### Multisig Wallet (`src/2-multisig/MultisigWallet.sol`)
- 2-of-3 admin authorization policy with on-chain approval storage
- Flexible execution: `execute()` counts as both approval and execution when called by an admin
- Supports two flows: `approve → approve → execute` or `approve → execute` (by a second admin)
- Event emission (`Approved`, `Executed`) for off-chain observability

### Aave V3 Integration (`src/3-aave/AaveSupplier.sol`)
- Deposit/withdraw ERC-20 tokens to Aave V3 for yield generation
- ETH wrapping/unwrapping with automatic WETH conversion for Aave deposits
- Tested against mainnet state via Foundry fork testing

## Project Structure

```
src/
├── 0-basic/                # Basic ownership and ETH handling
├── 1-erc20/                # ERC-20 token management
├── 2-multisig/             # 2-of-3 multisig authorization
└── 3-aave/                 # Aave V3 yield integration

test/
├── 0-basic/BasicWallet.t.sol
├── 1-erc20/ERC20Wallet.t.sol
├── 2-multisig/MultisigWallet.t.sol
└── 3-aave/AaveSupplier.t.sol
```

## Getting Started

Install [Foundry](https://getfoundry.sh):

```sh
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

### Running Tests

```sh
# Build contracts
forge build

# Run all tests
forge test

# Aave integration tests (requires mainnet RPC for fork testing)
MAINNET_RPC_URL=<your-rpc-url> forge test --mc Checkpoint3
```

## Tech Stack

- **Solidity 0.8.x** — Smart contract language
- **Foundry** — Build, test, and deploy framework
- **OpenZeppelin** — Security primitives (SafeERC20, ReentrancyGuard)
- **Aave V3** — DeFi lending/borrowing protocol
