# Blockchain-Based Public Weights and Measures Inspection System

## Overview

This system provides transparent, immutable inspection records for commercial measuring devices using Clarity smart contracts on the Stacks blockchain. It ensures public accountability for weights and measures accuracy in commercial transactions.

## System Components

### 1. Commercial Scale Calibration Contract (`scale-calibration.clar`)
- Records calibration data for commercial scales
- Tracks accuracy measurements and tolerances
- Manages inspector certifications
- Provides public verification of scale accuracy

### 2. Fuel Pump Inspection Contract (`fuel-pump-inspection.clar`)
- Monitors gasoline and diesel fuel dispenser accuracy
- Records flow rate calibrations
- Tracks temperature compensation settings
- Maintains inspection schedules and compliance

### 3. Package Labeling Verification Contract (`package-labeling.clar`)
- Verifies product weight and content accuracy
- Records sampling and testing results
- Tracks labeling compliance violations
- Manages product recall notifications

### 4. Price Scanner Accuracy Contract (`price-scanner-accuracy.clar`)
- Tests retail price scanner accuracy
- Records price verification results
- Tracks overcharge/undercharge incidents
- Manages compliance reporting

### 5. Measuring Device Certification Contract (`device-certification.clar`)
- Certifies measuring equipment accuracy
- Manages device registration and licensing
- Tracks calibration schedules
- Maintains equipment service history

## Key Features

- **Immutable Records**: All inspection data stored permanently on blockchain
- **Public Transparency**: Citizens can verify any device's inspection status
- **Inspector Accountability**: All inspections tied to certified inspector identities
- **Automated Compliance**: Smart contracts enforce inspection schedules
- **Real-time Verification**: Instant access to device certification status

## Data Structures

### Device Registration
- Unique device ID
- Owner information
- Device type and specifications
- Installation location
- Certification status

### Inspection Records
- Inspector ID and credentials
- Inspection date and time
- Test results and measurements
- Pass/fail status
- Next inspection due date

### Compliance Tracking
- Violation history
- Penalty assessments
- Corrective actions taken
- Appeal processes

## Usage

### For Inspectors
1. Register as certified inspector
2. Conduct device inspections
3. Record results on blockchain
4. Issue compliance certificates

### For Business Owners
1. Register commercial devices
2. Schedule required inspections
3. View compliance status
4. Access inspection history

### For Consumers
1. Verify device certification
2. Check inspection dates
3. Report suspected violations
4. Access public compliance data

## Technical Implementation

- **Language**: Clarity smart contracts
- **Blockchain**: Stacks
- **Testing**: Vitest framework
- **Data Storage**: On-chain immutable records
- **Access Control**: Role-based permissions

## Installation

\`\`\`bash
npm install
clarinet check
clarinet test
\`\`\`

## Testing

\`\`\`bash
npm test
\`\`\`

## Deployment

\`\`\`bash
clarinet deploy
\`\`\`

## Compliance Standards

This system implements standards from:
- National Institute of Standards and Technology (NIST)
- International Organization of Legal Metrology (OIML)
- State weights and measures regulations
- Federal Trade Commission guidelines

## Security Features

- Multi-signature inspector authorization
- Tamper-evident inspection records
- Cryptographic proof of measurements
- Audit trail for all modifications
