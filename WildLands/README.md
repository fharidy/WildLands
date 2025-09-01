# WildLands 🌿

An innovative eco-adventure and conservation smart contract platform built on Stacks that gamifies environmental stewardship through nature-based expeditions and rewards.

## Overview

WildLands combines adventure tourism with conservation efforts by creating a blockchain-based ecosystem where explorers can join expeditions, earn conservation credits, and contribute to environmental protection through biome-specific coalitions.

## Features

### 🎒 Expedition System
- **Adventure Expeditions**: Rangers can launch themed expeditions with custom names, schedules, and participant limits
- **Dynamic Participation**: Explorers can join open expeditions and earn unique NFT badges
- **Biome Integration**: Each expedition can be tagged with specific biomes for targeted conservation efforts

### 🏆 NFT Rewards
- **Expedition Badges**: Unique NFTs minted for each expedition participant
- **Nature Essence**: Additional NFT system for enhanced rewards (future implementation)
- **Badge Collection**: Explorers can build collections of expedition badges over time

### 🌍 Conservation Credits System
- **Earning Credits**: Participate in expeditions to earn conservation credits
- **Biome Bonuses**: Extra credits based on biome-specific conservation multipliers
- **Credit Donation**: Donate earned credits to support conservation efforts
- **Transparency**: Full tracking of earned vs. donated credits

### 🏞️ Biome Coalitions
- **Ecosystem Focus**: Support specific biomes (forests, wetlands, mountains, etc.)
- **Conservation Multipliers**: Enhanced rewards for participating in priority biome expeditions
- **Community Building**: Build specialized communities around different ecosystems

## Smart Contract Architecture

### Core Data Structures

#### Expeditions
```clarity
{
    adventure-name: (string-ascii 50),     // Expedition title
    departure-time: uint,                  // When expedition starts
    max-explorers: uint,                   // Maximum participants
    current-explorers: uint,               // Current participant count
    conservation-credits: uint,            // Base credits awarded
    biome-tags: (list 10 (string-ascii 20)) // Associated biomes
}
```

#### Explorer Profiles
```clarity
{
    badges: (list 100 uint),              // Collected expedition badges
    total-credits: uint,                   // Total conservation credits earned
    donated-credits: uint,                 // Credits donated to conservation
    biome-affinities: (list 10 uint)      // Preferred biome types
}
```

#### Biome Coalitions
```clarity
{
    conservation-multiplier: uint          // Bonus multiplier for biome expeditions
}
```

## Key Functions

### For Rangers (Administrators)

#### `establish-biome-coalition`
Creates or updates conservation multipliers for specific biomes.
```clarity
(establish-biome-coalition "rainforest" u2) ;; 2x multiplier for rainforest expeditions
```

#### `launch-expedition`
Creates a new expedition with specified parameters.
```clarity
(launch-expedition 
    "Amazon Basin Discovery" 
    u1000000      ;; Departure block height
    u50           ;; Max 50 explorers
    u100          ;; Base 100 conservation credits
    (list "rainforest" "river")  ;; Biome tags
)
```

### For Explorers

#### `join-expedition`
Join an available expedition and earn rewards.
```clarity
(join-expedition u1) ;; Join expedition #1
```

#### `donate-conservation-credits`
Donate earned credits to conservation efforts.
```clarity
(donate-conservation-credits u50) ;; Donate 50 credits
```

### Read-Only Functions

#### `get-explorer-badges`
View an explorer's badge collection.

#### `get-explorer-conservation`
Check conservation credit balance and donation history.

#### `get-expedition-details`
View expedition information and availability.

#### `get-biome-coalition`
Check conservation multiplier for specific biomes.

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees
- Access to Stacks testnet or mainnet

### Deployment
1. Deploy the contract to Stacks blockchain
2. Initialize biome coalitions with appropriate multipliers
3. Launch initial expeditions
4. Invite explorers to participate

### For Explorers
1. Connect your Stacks wallet
2. Browse available expeditions
3. Join expeditions that interest you
4. Earn expedition badges and conservation credits
5. Donate credits to support conservation efforts

## Security Features

### Input Validation
- Adventure names limited to 50 characters
- Maximum 1000 explorers per expedition
- Conservation credits capped at 10,000 per expedition
- Biome tags limited to 10 per expedition
- All string inputs validated for length and format

### Access Control
- Ranger authority verification for administrative functions
- Duplicate participation prevention
- Credit balance validation before donations

### Error Handling
Comprehensive error codes for different failure scenarios:
- `ERR-UNAUTHORIZED-ACCESS` (100): Insufficient permissions
- `ERR-EXPEDITION-CLOSED` (101): Expedition full or unavailable
- `ERR-ALREADY-JOINED` (102): Explorer already participating
- `ERR-INSUFFICIENT-CREDITS` (103): Not enough credits for operation
- `ERR-INVALID-EXPEDITION-PARAMS` (105): Invalid expedition parameters
- `ERR-INVALID-BIOME-TAG` (107): Malformed biome tag

## Example Biomes

WildLands supports diverse biome types, including:
- `rainforest` - Tropical rainforest ecosystems
- `ocean` - Marine and coastal environments
- `desert` - Arid and semi-arid regions
- `mountain` - Alpine and highland areas
- `wetland` - Marshes, swamps, and wetland systems
- `grassland` - Prairie and savanna ecosystems
- `arctic` - Polar and tundra regions
- `coral-reef` - Coral reef systems
- `forest` - Temperate forest ecosystems

## Conservation Impact

### Credit Economics
- Base credits awarded per expedition participation
- Biome-specific multipliers encourage focus on priority ecosystems
- Donation system channels credits toward real conservation efforts
- Transparent tracking of individual and collective impact

### Community Building
- Badge collections create achievement-based engagement
- Biome affinities help build specialized conservation communities
- Expedition participation fosters collaborative environmental action

## Future Enhancements

### Planned Features
- **Nature Essence NFTs**: Advanced reward system with utility features
- **Real-world Integration**: Partner with conservation organizations
- **Carbon Credit Bridge**: Connect to verified carbon offset programs
- **Mobile App**: User-friendly interface for expedition discovery
- **Social Features**: Explorer profiles and conservation leaderboards

### Technical Roadmap
- Cross-chain compatibility
- Oracle integration for real-world conservation data
- Advanced biome analytics and reporting
- Governance token for platform decisions
