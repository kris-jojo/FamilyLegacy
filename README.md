# FamilyLegacy

A multi-generational gaming system built on the Stacks blockchain where family members' achievements combine to unlock heritage rewards, encouraging gaming as a shared family activity with persistent benefits across generations.

## Overview

FamilyLegacy is a Clarity smart contract that enables families to track gaming achievements collectively across multiple generations. As family members record their gaming accomplishments, the combined family score grows, unlocking special heritage rewards that celebrate the family's gaming legacy. The system promotes intergenerational bonding through shared gaming experiences while maintaining individual achievement records.

## Features

- **Family Creation and Management**: Establish family units on-chain with unique identifiers and founder tracking
- **Multi-Generational Support**: Track family members across different generations with automatic generation counting
- **Achievement Recording**: Individual members can record gaming achievements with custom descriptions and score values
- **Cumulative Scoring**: Personal scores contribute to the overall family total score
- **Heritage Rewards System**: Unlock special rewards based on combined family achievements and generation depth
- **Reward Multipliers**: Claimed rewards apply bonus multipliers to increase family scores
- **Comprehensive Querying**: Read-only functions for retrieving family stats, member data, and achievement details
- **Access Control**: Owner-only functions for managing heritage rewards

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Contract Name**: FamilyLegacy
- **Version**: 1.0.0

### Data Structures

**Families**
- Family ID (unique identifier)
- Family name (up to 50 ASCII characters)
- Founder address (principal)
- Total accumulated score
- Generation count
- Creation timestamp

**Family Members**
- Member address (principal)
- Associated family ID
- Member name (up to 50 ASCII characters)
- Personal score
- Generation number
- Join timestamp

**Achievements**
- Member address and achievement ID (composite key)
- Description (up to 100 ASCII characters)
- Score value
- Achievement timestamp

**Heritage Rewards**
- Reward ID (unique identifier)
- Reward name (up to 50 ASCII characters)
- Description (up to 200 ASCII characters)
- Required score threshold
- Required generation count
- Bonus multiplier
- Active status

**Reward Claims**
- Family ID and reward ID (composite key)
- Claimed status
- Claim timestamp
- Claimer address

### Error Codes

- `u100` - Owner-only function access denied
- `u101` - Entity not found
- `u102` - Entity already exists
- `u103` - Caller is not a family member
- `u104` - Invalid amount provided
- `u105` - Reward not unlocked
- `u106` - Reward already claimed
- `u107` - Insufficient score

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or later
- Node.js v16 or later (for testing framework)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FamilyLegacy
```

2. Navigate to the contract directory:
```bash
cd FamilyLegacy_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Creating a Family

```clarity
;; Create a new family named "The Gamers"
(contract-call? .FamilyLegacy create-family "The Gamers")
;; Returns: (ok u1) - Family ID 1 created
```

### Joining an Existing Family

```clarity
;; Join family ID 1 as "Alice" in generation 2
(contract-call? .FamilyLegacy join-family u1 "Alice" u2)
;; Returns: (ok true)
```

### Recording an Achievement

```clarity
;; Record a gaming achievement worth 100 points
(contract-call? .FamilyLegacy record-achievement "Completed Final Boss" u100)
;; Returns: (ok u0) - Achievement ID 0
```

### Creating a Heritage Reward (Contract Owner Only)

```clarity
;; Create a reward requiring 1000 points and 2 generations
(contract-call? .FamilyLegacy create-heritage-reward
    "Legacy Champion"
    "Awarded to families with 1000+ combined points across 2+ generations"
    u1000
    u2
    u10)
;; Returns: (ok u1) - Reward ID 1 created
;; Bonus multiplier of 10 means claiming adds 10x current score
```

### Claiming a Heritage Reward

```clarity
;; Claim reward ID 1 for your family
(contract-call? .FamilyLegacy claim-heritage-reward u1)
;; Returns: (ok u10000) - Bonus score added (if family had 1000 points with 10x multiplier)
```

### Querying Family Information

```clarity
;; Get family details
(contract-call? .FamilyLegacy get-family u1)

;; Get member information
(contract-call? .FamilyLegacy get-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get family statistics
(contract-call? .FamilyLegacy get-family-stats u1)

;; Check if family can claim a reward
(contract-call? .FamilyLegacy can-claim-reward u1 u1)
```

## Contract Functions Documentation

### Public Functions

#### `create-family`
Creates a new family and registers the caller as the founder.

**Parameters:**
- `family-name` (string-ascii 50): Name of the family

**Returns:** `(response uint uint)`
- Success: Family ID
- Error: `err-already-exists` if caller is already in a family

**Effects:**
- Creates new family entry
- Registers caller as first member (generation 1)
- Initializes achievement counter

---

#### `join-family`
Allows a user to join an existing family.

**Parameters:**
- `family-id` (uint): ID of the family to join
- `member-name` (string-ascii 50): Name of the member
- `generation` (uint): Generation number (must be > 0)

**Returns:** `(response bool uint)`
- Success: `true`
- Error: `err-not-found`, `err-already-exists`, or `err-invalid-amount`

**Effects:**
- Adds member to family
- Updates generation count if necessary
- Initializes achievement counter

---

#### `record-achievement`
Records a gaming achievement for the calling member.

**Parameters:**
- `description` (string-ascii 100): Description of the achievement
- `score-value` (uint): Point value (must be > 0)

**Returns:** `(response uint uint)`
- Success: Achievement ID
- Error: `err-not-family-member`, `err-not-found`, or `err-invalid-amount`

**Effects:**
- Creates achievement record
- Updates member's personal score
- Updates family's total score
- Increments achievement counter

---

#### `create-heritage-reward`
Creates a new heritage reward (contract owner only).

**Parameters:**
- `reward-name` (string-ascii 50): Name of the reward
- `description` (string-ascii 200): Detailed description
- `required-score` (uint): Minimum family score required (must be > 0)
- `required-generations` (uint): Minimum generation count required (must be > 0)
- `bonus-multiplier` (uint): Score multiplier applied upon claiming

**Returns:** `(response uint uint)`
- Success: Reward ID
- Error: `err-owner-only` or `err-invalid-amount`

**Effects:**
- Creates new heritage reward entry
- Sets reward as active

---

#### `claim-heritage-reward`
Claims a heritage reward for the caller's family.

**Parameters:**
- `reward-id` (uint): ID of the reward to claim

**Returns:** `(response uint uint)`
- Success: Bonus score added to family
- Error: Various validation errors

**Effects:**
- Records claim with timestamp and claimer
- Applies bonus multiplier to family total score

**Validation:**
- Reward must be active
- Family must not have already claimed the reward
- Family score must meet or exceed required score
- Family generation count must meet or exceed requirement

---

#### `deactivate-reward`
Deactivates a heritage reward (contract owner only).

**Parameters:**
- `reward-id` (uint): ID of the reward to deactivate

**Returns:** `(response bool uint)`
- Success: `true`
- Error: `err-owner-only` or `err-not-found`

**Effects:**
- Sets reward's `is-active` flag to `false`

---

### Read-Only Functions

#### `get-family`
Retrieves family information by ID.

**Parameters:**
- `family-id` (uint): Family ID to query

**Returns:** `(response (optional family-data) uint)`

---

#### `get-member`
Retrieves member information by principal.

**Parameters:**
- `member` (principal): Member address to query

**Returns:** `(response (optional member-data) uint)`

---

#### `get-achievement`
Retrieves a specific achievement for a member.

**Parameters:**
- `member` (principal): Member address
- `achievement-id` (uint): Achievement ID

**Returns:** `(response (optional achievement-data) uint)`

---

#### `get-achievement-count`
Gets the total number of achievements for a member.

**Parameters:**
- `member` (principal): Member address

**Returns:** `(response (optional {count: uint}) uint)`

---

#### `get-heritage-reward`
Retrieves heritage reward information.

**Parameters:**
- `reward-id` (uint): Reward ID to query

**Returns:** `(response (optional reward-data) uint)`

---

#### `get-reward-claim`
Checks if a family has claimed a specific reward.

**Parameters:**
- `family-id` (uint): Family ID
- `reward-id` (uint): Reward ID

**Returns:** `(response (optional claim-data) uint)`

---

#### `can-claim-reward`
Determines if a family is eligible to claim a reward.

**Parameters:**
- `family-id` (uint): Family ID
- `reward-id` (uint): Reward ID

**Returns:** `(response bool uint)`
- Returns `true` if all conditions are met:
  - Reward is active
  - Family has not claimed it yet
  - Family score meets requirement
  - Generation count meets requirement

---

#### `get-family-stats`
Retrieves summarized statistics for a family.

**Parameters:**
- `family-id` (uint): Family ID

**Returns:** `(response stats-data uint)`
- Returns: family name, total score, generation count, and founder address

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract FamilyLegacy
```

3. Interact with the contract using the console commands.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"

[accounts.deployer]
mnemonic = "<your-testnet-mnemonic>"
```

2. Deploy to testnet:
```bash
clarinet deployments apply --manifest deployments/default.devnet-plan.yaml
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet).

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`:
```toml
[network]
name = "mainnet"

[accounts.deployer]
mnemonic = "<your-mainnet-mnemonic>"
```

2. Review and test thoroughly on testnet before mainnet deployment.

3. Deploy to mainnet:
```bash
clarinet deployments apply --manifest deployments/default.mainnet-plan.yaml
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=mainnet).

## Security Notes

### Access Control

- **Owner Privileges**: Only the contract deployer (`contract-owner`) can create heritage rewards and deactivate them. This is enforced by the `err-owner-only` check.
- **Member Restrictions**: Only registered family members can record achievements and claim rewards for their family.

### Data Integrity

- **Immutable Memberships**: Members cannot change families once registered. Users should carefully choose which family to join.
- **Achievement Integrity**: Achievements are permanently recorded with timestamps using `stacks-block-height`.
- **Score Accumulation**: Scores are cumulative and cannot be decreased, ensuring legacy preservation.

### Known Limitations

1. **No Member Removal**: The contract does not include functionality to remove members from families.
2. **No Score Adjustments**: Once recorded, achievement scores cannot be modified or deleted.
3. **Single Family Membership**: Each address can only belong to one family.
4. **Reward Claims**: Rewards can only be claimed once per family and cannot be undone.
5. **No Family Deletion**: Families cannot be deleted after creation.

### Best Practices

1. **Generation Numbering**: Use consistent generation numbering within families (e.g., 1 for founders, 2 for children, etc.).
2. **Score Calibration**: Establish clear score value standards before recording achievements.
3. **Reward Design**: Set heritage reward thresholds thoughtfully to provide meaningful milestones.
4. **Testing**: Thoroughly test all interactions on devnet/testnet before mainnet deployment.
5. **Documentation**: Maintain records of family IDs, reward IDs, and achievement standards off-chain.

### Audit Recommendations

Before production use, consider:
- Professional security audit of the contract code
- Comprehensive unit and integration testing
- Gas cost analysis for all functions
- Edge case validation (overflow scenarios, extreme values)
- Review of business logic and game theory implications

## Development and Testing

### Running Tests

```bash
clarinet test
```

### Code Coverage

```bash
clarinet check
```

### Local Testing Workflow

1. Start Clarinet console
2. Create test families
3. Add test members
4. Record sample achievements
5. Create heritage rewards
6. Test reward claiming logic
7. Verify read-only functions

## License

Please refer to the LICENSE file in the repository for licensing information.

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass before submitting
- Documentation is updated for new features
- Security considerations are addressed

## Support

For questions, issues, or feature requests, please open an issue in the repository.

---

**Version**: 1.0.0
**Last Updated**: 2024
**Contract Type**: Gaming / Social / Multi-generational
