# 🐉 DracarysStake

> *"Dracarys"* - Where dragons guard their treasure and earn mystical rewards

## Overview

DracarysStake is a fantasy-themed staking protocol built on the Stacks blockchain that transforms traditional DeFi staking into an immersive dragon-lore experience. Users become dragon guardians who hoard STX treasure in mystical vaults, earning ranked powers and governing through ancient dragon councils.

## 🏰 Key Features

### Dragon Hierarchy System
- **Wyrmling** (100+ STX): Entry-level dragons with 1x treasure multiplier
- **Young Dragon** (1,000+ STX): Mid-tier dragons with 1.25x treasure multiplier  
- **Ancient Dragon** (10,000+ STX): Elite dragons with 1.5x treasure multiplier

### Mystical Mechanics
- **Flame Breath Cooldown**: 100-block withdrawal cooldown period
- **Bloodline Bonds**: Referral system with 1% bonus rewards
- **Ancient Council**: Governance system for Young Dragons and above
- **Seasonal Treasures**: Periodic reward distributions based on dragon rank
- **Emergency Exodus**: Time-locked emergency withdrawal system (24-hour delay)

## 📜 Contract Functions

### Core Staking Functions

#### `guard-treasure(gold-amount)`
Stake STX tokens to join the dragon hoard
- **Parameters**: `gold-amount` (uint) - Amount of STX to stake (minimum 100 STX)
- **Returns**: Amount successfully staked
- **Effects**: Updates dragon rank based on total hoard size

#### `release-treasure(gold-amount)`
Withdraw staked STX tokens from your hoard
- **Parameters**: `gold-amount` (uint) - Amount of STX to withdraw
- **Returns**: Amount successfully withdrawn
- **Constraints**: 100-block cooldown between withdrawals
- **Effects**: May downgrade dragon rank if hoard falls below threshold

### Governance Functions

#### `inscribe-ancient-scroll(inscription)`
Create a new governance proposal (requires Young Dragon rank or higher)
- **Parameters**: `inscription` (string-utf8 256) - Proposal description
- **Returns**: Unique scroll ID
- **Duration**: 10-day voting period (~1,440 blocks)

#### `cast-council-vote(scroll-id, aye-vote)`
Vote on an active governance proposal
- **Parameters**: 
  - `scroll-id` (uint) - ID of the proposal to vote on
  - `aye-vote` (bool) - true for yes, false for no
- **Voting Power**: Based on hoard size × dragon rank ÷ 100
- **Constraints**: One vote per guardian per proposal

### Bloodline System

#### `forge-bloodline(ancestor)`
Establish a bloodline bond with another guardian
- **Parameters**: `ancestor` (principal) - Address of the referring guardian
- **Returns**: Bloodline blessing amount (1% of total protocol hoard)
- **Benefits**: Enhanced reward calculations for both parties

### Read-Only Functions

#### `get-guardian-hoard(guardian)`
Check the total STX hoard of any guardian
- **Parameters**: `guardian` (principal) - Guardian address to query
- **Returns**: Total STX staked by the guardian

#### `get-bloodline-blessing(ancestor, descendant)`
Query bloodline bond strength between two guardians
- **Parameters**: 
  - `ancestor` (principal) - Ancestor guardian address
  - `descendant` (principal) - Descendant guardian address
- **Returns**: Bloodline blessing amount

#### `divine-gem-rewards(guardian)`
Calculate pending reward gems for a guardian
- **Parameters**: `guardian` (principal) - Guardian address
- **Returns**: Calculated gem rewards based on rank and seasonal distribution

## 🎯 Dragon Ranks & Powers

| Rank | Threshold | Power Multiplier | Governance | Special Abilities |
|------|-----------|------------------|------------|-------------------|
| 🐲 Wyrmling | 100 STX | 1.0x | Council Vote | Basic hoarding |
| 🐉 Young Dragon | 1,000 STX | 1.25x | Council Vote + Propose | Ancient scroll creation |
| 🔥 Ancient Dragon | 10,000 STX | 1.5x | Council Vote + Propose | Maximum influence |

## ⚔️ Battle-Tested Security

### Cooldown Mechanisms
- **Flame Breath Cooldown**: Prevents rapid withdraw/deposit attacks
- **Emergency Binding**: 24-hour timelock on emergency functions

### Access Controls
- **Dragon Master**: Contract deployer with emergency powers only
- **Guardian Verification**: All functions verify caller permissions
- **Rank Validation**: Governance functions check minimum dragon rank

### Economic Safeguards
- **Minimum Stake**: 100 STX minimum prevents dust attacks
- **Proportional Rewards**: Rewards scale with contribution and rank
- **Bloodline Limits**: Referral bonuses capped at 1% of total hoard

## 🚀 Getting Started

### For Dragon Guardians

1. **Join the Hoard**: Call `guard-treasure()` with at least 100 STX
2. **Ascend the Ranks**: Increase your hoard to unlock higher dragon ranks
3. **Forge Alliances**: Use `forge-bloodline()` to create referral bonds
4. **Participate in Governance**: Vote on ancient scrolls or propose your own

### For Developers

```clarity
;; Example: Stake 500 STX to become a Wyrmling
(contract-call? .dracarys-stake guard-treasure u500000000)

;; Example: Vote on proposal #1
(contract-call? .dracarys-stake cast-council-vote u1 true)

;; Example: Check your current hoard
(contract-call? .dracarys-stake get-guardian-hoard tx-sender)
```

## 📊 Tokenomics

### Reward Distribution
- **Seasonal Treasures**: Distributed proportionally based on hoard size and dragon rank
- **Bloodline Bonuses**: 1% of total protocol hoard shared among bloodline pairs
- **Rank Multipliers**: Higher ranks earn proportionally more rewards

### Fee Structure
- **Staking**: No fees for guarding treasure
- **Withdrawal**: Subject to flame breath cooldown only
- **Governance**: Free proposal creation for Young Dragons and above

## 🛡️ Emergency Procedures

### Emergency Exodus Protocol
1. **Initiation**: Dragon Master calls `initiate-emergency-exodus()`
2. **Timelock**: 24-hour waiting period begins
3. **Execution**: After timelock, `execute-emergency-exodus()` withdraws all funds
4. **Use Case**: Only for critical contract vulnerabilities or protocol upgrades

## 🔮 Advanced Features

### Ancient Council Governance
- Proposals require minimum Young Dragon rank (1,000+ STX)
- Voting power scales with hoard size and dragon rank
- 10-day voting periods ensure adequate deliberation time
- Results calculated by weighted vote tallies

### Mystical Price Oracle
- Dragon Master can update mystical price feeds
- Used for advanced reward calculations
- Enables future integration with external price data

### Bloodline Network Effects
- Referral system encourages organic growth  
- Ancestors and descendants both benefit from bonded relationships
- Network effects increase total protocol value

## 📈 Contract Statistics

Track these key metrics to monitor protocol health:
- `total-hoard`: Total STX locked in the protocol
- `treasure-season`: Current reward distribution cycle
- `ancient-scroll-id`: Number of governance proposals created
- Dragon rank distribution across all guardians

## 🤝 Contributing

DracarysStake welcomes contributions from the dragon community:

- **Bug Reports**: Submit issues for any discovered vulnerabilities
- **Feature Requests**: Propose new mystical abilities for dragons
- **Code Reviews**: Help audit the ancient dragon magic (smart contract code)
- **Documentation**: Improve the sacred scrolls (documentation)

## ⚠️ Risk Disclaimers

- **Smart Contract Risk**: DracarysStake is experimental software
- **Market Risk**: STX price volatility affects staked value
- **Governance Risk**: Ancient Council decisions may impact protocol
- **Technical Risk**: Flame breath cooldowns may delay withdrawals
