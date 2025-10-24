# Dragon Hatchery Tournament 

A mystical dragon breeding competition smart contract built on the Stacks blockchain. Dragon keepers compete to become the Supreme Breeder by entering tournaments and breeding the most powerful dragons.

## Overview

The Dragon Hatchery Tournament is a decentralized competition system where dragon keepers stake essence (STX tokens) to participate in breeding seasons. At the end of each season, one Supreme Breeder is crowned and receives the accumulated essence pool, minus a small arcane tithe.

## Key Features

- **Breeding Seasons**: Periodic tournaments where dragon keepers compete
- **Essence Pool**: All registration fees accumulate into a prize pool
- **Random Selection**: Winner determined through cryptographic randomness
- **Arcane Tithe**: 5% commission goes to the Grand Dragonkeeper
- **Transparent Records**: All tournament results permanently recorded on-chain

## Contract Details

### Constants

- **Registration Fee**: 1 STX (1,000,000 micro-STX)
- **Min Keepers**: 2 participants required
- **Max Keepers**: 100 participants per season
- **Arcane Tithe**: 5% of total essence pool

### Main Functions

#### `commence-breeding-season`
Starts a new breeding tournament (Grand Dragonkeeper only)

#### `join-hatchery-tournament`
Enter the current breeding season by paying the registration fee

#### `announce-supreme-breeder`
Concludes the tournament and awards the Supreme Breeder

#### `dragonkeeper-force-conclusion`
Allows Grand Dragonkeeper to manually end a season

### Read-Only Functions

- `get-hatchery-details`: Returns current tournament status
- `get-active-participants`: Lists all enrolled dragon keepers
- `is-keeper-enrolled`: Check if an address is participating
- `get-breeding-chronicle`: View historical tournament results

## How to Play

1. Wait for a breeding season to commence
2. Call `join-hatchery-tournament` with 1 STX
3. Wait for minimum participants or max capacity
4. Supreme Breeder automatically crowned when conditions met
5. Winner receives essence pool minus 5% tithe

## Tournament Mechanics

The Supreme Breeder is selected using a deterministic but unpredictable algorithm combining:
- Block timestamp
- Current block height
- Total essence pool size

This ensures fairness while maintaining complete transparency.

## Security Features

- Only Grand Dragonkeeper can start/end seasons
- Prevents double enrollment
- Enforces capacity limits
- Emergency functions for fund recovery
- All state changes properly validated

## Deployment

Deploy this contract to Stacks mainnet or testnet using Clarinet or your preferred deployment tool.

```bash
clarinet contract deploy dragon-hatchery-tournament
```
