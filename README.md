# PropertyNFT — Real Estate Tokenization Smart Contract

Phase 1 deliverable for Blockchain Real Estate Platform project on LaborX.

## Overview

ERC-721 NFT contract for real estate property tokenization. Each NFT represents a property deed with on-chain metadata including title deed hash, valuation, location, and legal documents.

## Features

- **Property Minting**: Whitelisted issuers can mint property NFTs with metadata
- **KYC/AML Verification**: Owner can verify properties (simulates compliance checks)
- **Access Control**: Only whitelisted issuers can mint, only owner can verify/update
- **Pausable**: Emergency pause mechanism for security incidents
- **Reentrancy Guard**: Protection against reentrancy attacks
- **Enumerable**: Full ERC-721 Enumerable support for querying owned tokens
- **Valuation Updates**: Owner can update property valuations (oracle integration ready)

## Contract Details

| Property | Value |
|----------|-------|
| Name | RealEstate Property |
| Symbol | REPROP |
| Solidity | ^0.8.25 |
| License | MIT |
| Contract Size | ~35 KB deployed |
| OpenZeppelin | v5.6.1 |

## Functions

| Function | Access | Description |
|----------|--------|-------------|
| `mintProperty(to, deedHash, valuation, location, legalCid)` | Issuer only | Mint a new property NFT |
| `verifyProperty(tokenId)` | Owner only | Mark property as KYC/AML verified |
| `getProperty(tokenId)` | Public | Get full property metadata |
| `updateValuation(tokenId, newValuation)` | Owner only | Update property value (oracle ready) |
| `addIssuer(address)` | Owner only | Whitelist an issuer account |
| `removeIssuer(address)` | Owner only | Remove issuer whitelist |
| `pause()` / `unpause()` | Owner only | Emergency pause/unpause |

## Test Results

```
11/11 tests passed (4.22ms)
```

| Test | Gas |
|------|-----|
| test_MintProperty | 278,229 |
| test_PropertyData | 291,919 |
| test_VerifyProperty | 367,844 |
| test_TransferProperty | 335,199 |
| test_MultipleProperties | 863,651 |
| test_UpdateValuation | 319,553 |
| test_Pause | 69,392 |
| test_Unpause | 321,048 |
| test_AddRemoveIssuer | 91,580 |
| test_CannotMintWithoutIssuer | 46,676 |
| test_CannotMintZeroValuation | 48,630 |

## Deployment

### Prerequisites

- [Foundry](https://book.getfoundry.sh/) (forge, cast, anvil)

### Deploy to Testnet (Sepolia / Base Sepolia)

```bash
# Install dependencies
forge install OpenZeppelin/openzeppelin-contracts

# Set private key
export PRIVATE_KEY=your_deployer_private_key

# Deploy to Sepolia
forge script script/Deploy.s.sol \
  --rpc-url https://rpc.sepolia.org \
  --broadcast \
  --verify \
  -vvv

# Deploy to Base Sepolia
forge script script/Deploy.s.sol \
  --rpc-url https://sepolia.base.org \
  --broadcast \
  --verify \
  --verifier basescan \
  --verifier-url https://api-sepolia.basescan.org/api \
  -vvv
```

### Local Deployment (Anvil)

```bash
anvil --chain-id 84532 &
forge script script/Deploy.s.sol \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast -vvv
```

## Integration Points

### Phase 2 — Oracle Data Sync
`updateValuation()` is designed for Chainlink oracle integration. A Chainlink-compatible consumer contract can call this to update property values based on Zillow/Redfin data.

### Phase 3 — Fractional Ownership (ERC-1155)
An ERC-1155 `PropertyShare` contract can reference PropertyNFT token IDs to represent fractional ownership shares.

### Phase 4 — dApp Frontend
Contract ABI available in `out/PropertyNFT_abi.json`. Use ethers.js or viem with React + MetaMask wallet login.

## Security Considerations

- Access control on all external functions (issuer/owner)
- Reentrancy guard on `mintProperty()`
- Pausable for emergency scenarios
- Input validation on all user-provided data
- Zero address checks throughout
- OpenZeppelin v5.6.1 audited contracts as base

## Project Structure

```
real-estate-nft/
├── src/
│   └── PropertyNFT.sol          # Main contract
├── test/
│   └── PropertyNFT.t.sol         # 11 test cases
├── script/
│   └── Deploy.s.sol              # Deployment script
├── out/
│   └── PropertyNFT_abi.json      # Contract ABI
├── foundry.toml                   # Foundry config
└── remappings.txt                 # Import mappings
```

## Developer

Built by Bao Zeng for LaborX job #102204 — Blockchain Real Estate Platform Architect/Developer.
