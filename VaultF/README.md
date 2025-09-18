# VaultF - Music Royalties Distribution Smart Contract

A decentralized music streaming royalties distribution system built on the Stacks blockchain that enables transparent and automated royalty payments to artists and collaborators.

## 🎵 Overview

VaultF is a smart contract designed to streamline music royalty distribution for record labels and their artists. It provides a transparent, automated system for collecting streaming royalties and distributing them to artists based on predefined royalty shares and earnings caps.

## 🚀 Features

- **Artist Roster Management**: Support for up to 10 artists per label
- **Flexible Royalty Shares**: Configure royalty percentages using basis points (1% = 100 basis points)
- **Earnings Caps**: Set maximum earnings per royalty cycle for each artist
- **Automated Distribution**: Execute royalty payments to all active artists in a single transaction
- **Royalty Status Control**: Toggle artist royalty receiving status (active/inactive)
- **Emergency Withdrawals**: Label emergency fund access for unforeseen circumstances
- **Transparent Tracking**: Monitor total royalties collected and distributed

## 📋 Contract Structure

### Constants

- `MAX-ARTIST-ROSTER`: Maximum of 10 artists per label
- `RECORD-LABEL`: The deploying address (label administrator)

### Error Codes

- `ERR-UNAUTHORIZED-LABEL (500)`: Only record label can perform this action
- `ERR-INVALID-ROYALTY-AMOUNT (501)`: Invalid royalty amount provided
- `ERR-INVALID-ARTIST-POSITION (502)`: Artist position doesn't exist
- `ERR-ARTIST-ROSTER-FULL (503)`: Maximum artists already signed
- `ERR-INSUFFICIENT-ROYALTY-FUNDS (504)`: Not enough funds for operation
- `ERR-INVALID-ROYALTY-SHARE (505)`: Royalty share outside valid range

### Data Structures

#### Artist Roster
Each artist is stored with:
- `musician`: Principal address of the artist
- `royalty-share`: Percentage in basis points (1-10000)
- `earnings-cap`: Maximum earnings per distribution cycle
- `total-royalties`: Cumulative royalties earned
- `receiving-royalties`: Active status for royalty distribution

## 🛠 Functions

### Public Functions

#### `sign-artist-to-label`
**Access**: Record Label Only
```clarity
(sign-artist-to-label (musician principal) (royalty-share uint) (earnings-cap uint))
```
Sign a new artist to the royalty distribution system.

**Parameters**:
- `musician`: Artist's wallet address
- `royalty-share`: Royalty percentage in basis points (1-10000)
- `earnings-cap`: Maximum earnings per cycle in microSTX

**Returns**: Artist position number

#### `toggle-artist-royalty-status`
**Access**: Record Label Only
```clarity
(toggle-artist-royalty-status (artist-position uint) (receiving-royalties bool))
```
Enable or disable royalty payments for a specific artist.

#### `collect-streaming-royalties`
**Access**: Public
```clarity
(collect-streaming-royalties (amount uint))
```
Deposit streaming royalties into the contract (typically called by streaming platforms).

**Parameters**:
- `amount`: Royalty amount in microSTX

#### `execute-royalty-distribution`
**Access**: Public
```clarity
(execute-royalty-distribution)
```
Distribute pending royalties to all active artists based on their royalty shares and earnings caps.

**Returns**: Distribution cycle ID

#### `emergency-label-withdrawal`
**Access**: Record Label Only
```clarity
(emergency-label-withdrawal (amount uint))
```
Emergency withdrawal function for the record label.

### Read-Only Functions

#### `get-artist-position`
```clarity
(get-artist-position (artist-position uint))
```
Retrieve artist information by position number.

## 📊 Usage Examples

### 1. Sign Artists to Label
```clarity
;; Sign Artist 1 with 25% royalty share and 100 STX earnings cap
(contract-call? .vaultf sign-artist-to-label 'ST1ARTIST1... u2500 u100000000)

;; Sign Artist 2 with 15% royalty share and 50 STX earnings cap
(contract-call? .vaultf sign-artist-to-label 'ST1ARTIST2... u1500 u50000000)
```

### 2. Collect Royalties
```clarity
;; Streaming platform deposits 1000 STX in royalties
(contract-call? .vaultf collect-streaming-royalties u1000000000)
```

### 3. Distribute Royalties
```clarity
;; Execute distribution to all active artists
(contract-call? .vaultf execute-royalty-distribution)
```

### 4. Manage Artist Status
```clarity
;; Temporarily disable royalties for artist in position 2
(contract-call? .vaultf toggle-artist-royalty-status u2 false)

;; Re-enable royalties for artist in position 2
(contract-call? .vaultf toggle-artist-royalty-status u2 true)
```

## 🔧 Deployment Instructions

1. **Deploy the Contract**:
   ```bash
   clarinet deploy --testnet
   ```

2. **Initialize Artist Roster**:
   - Use `sign-artist-to-label` to add artists
   - Set appropriate royalty shares and earnings caps

3. **Set Up Royalty Collection**:
   - Integrate with streaming platforms
   - Configure automated `collect-streaming-royalties` calls

4. **Configure Distribution Schedule**:
   - Set up periodic `execute-royalty-distribution` calls
   - Consider monthly or quarterly distributions

## 📈 Royalty Calculation

Royalties are calculated using the following formula:

```
Artist Royalty = (Total Royalty Pool × Artist Share) ÷ 10000
Final Payment = min(Calculated Royalty, Earnings Cap)
```

### Example Calculation
- Total royalty pool: 1000 STX
- Artist share: 2500 basis points (25%)
- Earnings cap: 100 STX
- Calculated royalty: (1000 × 2500) ÷ 10000 = 250 STX
- Final payment: min(250, 100) = 100 STX (capped)

## 🔐 Security Features

- **Access Control**: Only record label can manage artist roster and emergency withdrawals
- **Earnings Caps**: Prevent excessive payouts per cycle
- **Validation**: Input validation for all parameters
- **Transparent Operations**: All transactions are on-chain and auditable

## 🚨 Important Notes

1. **Basis Points**: Royalty shares are specified in basis points (1% = 100 basis points)
2. **STX Units**: All amounts are in microSTX (1 STX = 1,000,000 microSTX)
3. **Artist Limit**: Maximum 10 artists per contract instance
4. **Emergency Access**: Record label retains emergency withdrawal capability
