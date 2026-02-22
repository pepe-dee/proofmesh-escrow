# ProofMesh Escrow

A secure smart contract for managing escrow transactions on the blockchain.

## Features

- 🔒 Fund locking mechanism
- ✅ Multi-party approval system
- ⏱️ Time-based fund release
- 📝 Event logging and audit trails
- 🛡️ Security best practices

## Installation

```bash
npm install
```

## Deployment

```bash
npx hardhat deploy
```

## Usage

```solidity
// Lock funds
escrow.lockFunds(amount, duration);

// Approve release
escrow.approveRelease(partyAddress);

// Withdraw funds
escrow.withdraw();
```

## License

MIT
