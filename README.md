# Learn Solidity Contracts

Educational Solidity contracts for teaching students blockchain development.

## Contracts

| Contract | Description | Difficulty |
|----------|-------------|------------|
| `SimpleStorage.sol` | Basic storage - learn state variables | Beginner |
| `SimpleToken.sol` | ERC20 token - learn token standards | Beginner |
| `UnstableFaucet.sol` | Token faucet for classrooms | Beginner |
| `GuessTheNumber.sol` | Guessing game - learn about gas | Intermediate |
| `EventLogger.sol` | Events and logs | Intermediate |
| `MultiSig.sol` | Multi-signature wallet | Advanced |

## Setup

```bash
npm install
```

## Compile

```bash
npm run compile
```

## Test

```bash
npm run test
```

## Deploy

```bash
# Local network
npm run deploy:local

# Sepolia testnet (requires .env with PRIVATE_KEY and SEPOLIA_URL)
npm run deploy:sepolia
```

## Learning Resources

- [Solidity Docs](https://docs.soliditylang.org/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Hardhat Docs](https://hardhat.org/docs)

## Disclaimer

These contracts are for educational purposes only. Do not use in production with real funds.