# 🐄 Livestock Ownership Tokens

A Clarity smart contract for tokenizing livestock ownership on the Stacks blockchain. Transform traditional livestock management into decentralized, verifiable ownership records.

## 🌟 Features

- **🔐 Secure Ownership**: NFT-based livestock ownership with transfer capabilities
- **🐮 Animal Registry**: Track animal type, breed, gender, weight, and health status
- **🧬 Breeding System**: Breed animals and maintain genetic lineage records
- **💰 Marketplace**: List and sell livestock tokens with STX payments
- **📊 Analytics**: View comprehensive statistics and ownership history
- **⏰ Age Tracking**: Automatic age calculation based on birth blocks
- **🏥 Health Management**: Update and monitor animal health status

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet/) installed
- Stacks wallet for testing

### Installation
```bash
git clone <your-repo>
cd Livestock-Ownership-Tokens
clarinet check
```

## 📖 Usage Guide

### 🐎 Minting New Livestock

Only the contract owner can mint new livestock tokens:

```clarity
(contract-call? .Livestock-Ownership-Tokens mint-livestock
  'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE    ;; recipient
  "cattle"                                        ;; animal-type
  "angus"                                        ;; breed  
  "female"                                       ;; gender
  u500)                                          ;; weight in kg
```

### 🔄 Transferring Ownership

Transfer livestock to another wallet:

```clarity
(contract-call? .Livestock-Ownership-Tokens transfer-token
  u1                                             ;; token-id
  'ST1SENDER...                                  ;; sender
  'ST1RECIPIENT...)                              ;; recipient
```

### 🏪 Marketplace Operations

#### List for Sale
```clarity
(contract-call? .Livestock-Ownership-Tokens list-for-sale
  u1                                             ;; token-id
  u1000000)                                      ;; price in microSTX
```

#### Buy Livestock
```clarity
(contract-call? .Livestock-Ownership-Tokens buy-livestock
  u1)                                            ;; token-id
```

#### Remove from Sale
```clarity
(contract-call? .Livestock-Ownership-Tokens unlist-from-sale
  u1)                                            ;; token-id
```

### 🧬 Breeding Animals

Breed two compatible animals (different genders, minimum age):

```clarity
(contract-call? .Livestock-Ownership-Tokens breed-livestock
  u1                                             ;; mother-id (must be female)
  u2)                                            ;; father-id (must be male)
```

**Breeding Requirements:**
- Animals must be different genders
- Both animals must be at least 1 year old (52,560 blocks)
- Mother must not have bred in the last 6 months (26,280 blocks)
- Both animals must be owned by the caller

### 📊 Data Management

#### Update Weight
```clarity
(contract-call? .Livestock-Ownership-Tokens update-weight
  u1                                             ;; token-id
  u600)                                          ;; new weight in kg
```

#### Update Health Status (Owner Only)
```clarity
(contract-call? .Livestock-Ownership-Tokens update-health-status
  u1                                             ;; token-id
  "sick")                                        ;; new status
```

## 🔍 Read-Only Functions

### 📋 Get Token Information
```clarity
(contract-call? .Livestock-Ownership-Tokens get-token-info u1)
```

### 👤 Get User's Tokens
```clarity
(contract-call? .Livestock-Ownership-Tokens get-user-tokens 'ST1USER...)
```

### 🏪 Get Listing Details
```clarity
(contract-call? .Livestock-Ownership-Tokens get-listing-info u1)
```

### 🧬 Check Breeding Compatibility
```clarity
(contract-call? .Livestock-Ownership-Tokens can-breed u1 u2)
```

### 📈 Contract Statistics
```clarity
(contract-call? .Livestock-Ownership-Tokens get-contract-stats)
```

### ⏰ Get Token Age
```clarity
(contract-call? .Livestock-Ownership-Tokens get-token-age-blocks u1)
```

## 🗂️ Data Structure

### Animal Token Properties
- **owner**: Current owner's principal
- **animal-type**: Type of animal (e.g., "cattle", "sheep", "pig")
- **breed**: Specific breed (e.g., "angus", "holstein", "merino")
- **gender**: "male" or "female"
- **birth-block**: Block height when token was minted
- **health-status**: Current health status
- **weight**: Current weight in kg
- **parents**: Optional parent token IDs for bred animals
- **breeding-count**: Number of times used for breeding
- **last-bred-block**: Last breeding block (females only)

## 🛡️ Security Features

- **Owner-only minting**: Only contract owner can create new tokens
- **Ownership verification**: All transfers require sender authorization  
- **Breeding restrictions**: Age and cooldown period enforcement
- **Input validation**: Parameter checking for all functions
- **Pausable contract**: Emergency pause functionality

## ⚠️ Error Codes

- `u100`: Owner only operation
- `u101`: Not token owner
- `u102`: Token already exists
- `u103`: Token not found
- `u104`: Listing not found
- `u105`: Insufficient funds
- `u106`: Not for sale
- `u107`: Invalid price
- `u108`: Breeding failed
- `u109`: Same gender breeding attempted
- `u110`: Animals too young to breed
- `u111`: Invalid input parameters

## 🧪 Testing

```bash
npm install
npm test
```

## 📄 License

MIT License - see LICENSE file for details.

---

Built with ❤️ for the future of livestock management on Stacks blockchain 🥞
