# FamilyLegacy Smart Contract

## Overview
FamilyLegacy is a multi-generational gaming system where family members' achievements combine to unlock heritage rewards, encouraging gaming as a shared family activity with persistent benefits.

## Core Features

### 1. Family Management
- **Create Family**: Users can create a new family and become the founder
- **Join Family**: Users can join existing families and specify their generation
- **Multi-generational Support**: Tracks different generations within a family

### 2. Achievement System
- **Record Achievements**: Family members can record gaming achievements with descriptions and scores
- **Personal Scores**: Each member maintains their individual achievement score
- **Family Score**: All member achievements combine into a total family score
- **Achievement History**: Complete history of all achievements per member

### 3. Heritage Rewards
- **Score-based Unlocks**: Rewards require minimum family scores to unlock
- **Generation Requirements**: Some rewards require multiple generations
- **Bonus Multipliers**: Claiming rewards grants bonus score multipliers to the family
- **One-time Claims**: Each reward can only be claimed once per family
- **Contract Owner Controls**: Only the owner can create and manage rewards

## Public Functions

### Family Functions
- `create-family(family-name)` - Create a new family
- `join-family(family-id, member-name, generation)` - Join an existing family

### Achievement Functions
- `record-achievement(description, score-value)` - Record a new achievement

### Reward Functions
- `create-heritage-reward(name, description, score, generations, multiplier)` - Create reward (owner only)
- `claim-heritage-reward(reward-id)` - Claim an unlocked reward
- `deactivate-reward(reward-id)` - Deactivate a reward (owner only)

## Read-Only Functions
- `get-family(family-id)` - Get family information
- `get-member(member)` - Get member information
- `get-achievement(member, achievement-id)` - Get specific achievement
- `get-achievement-count(member)` - Get member's achievement count
- `get-heritage-reward(reward-id)` - Get reward information
- `get-reward-claim(family-id, reward-id)` - Check if reward is claimed
- `can-claim-reward(family-id, reward-id)` - Check if family can claim reward
- `get-family-stats(family-id)` - Get family statistics

## Data Structure

### Families
- Family ID (auto-incrementing)
- Family name
- Founder (principal)
- Total score (accumulated from all members)
- Generation count (highest generation number)
- Created timestamp

### Family Members
- Member principal
- Family ID
- Member name
- Personal score
- Generation number
- Joined timestamp

### Achievements
- Member principal + achievement ID
- Description
- Score value
- Achieved timestamp

### Heritage Rewards
- Reward ID (auto-incrementing)
- Reward name and description
- Required score and generation count
- Bonus multiplier
- Active status

## Error Codes
- `u100` - Owner only operation
- `u101` - Not found
- `u102` - Already exists
- `u103` - Not a family member
- `u104` - Invalid amount
- `u105` - Reward not unlocked
- `u106` - Reward already claimed
- `u107` - Insufficient score

## Usage Example Flow

1. **User A** creates a family "The Gamers" (Generation 1)
2. **User B** joins "The Gamers" as Generation 1 (spouse/sibling)
3. **User C** joins "The Gamers" as Generation 2 (child)
4. All members record achievements as they play games
5. Family total score accumulates from all achievements
6. Once the family reaches required scores and generations, they can claim heritage rewards
7. Heritage rewards provide bonus multipliers to boost the family score even higher
8. The cycle continues across generations, creating a persistent family gaming legacy

## Compilation Status
✅ Contract compiles successfully with Clarinet
✅ Compatible with Clarity 3
✅ No compilation errors
