# Product Liability Insurance System

A comprehensive blockchain-based product liability insurance system for manufacturers built on Stacks using Clarity smart contracts.

## Overview

This system provides manufacturers with a complete product liability insurance solution that tracks product safety, manages recalls, coordinates legal defense, calculates risk-based premiums, and ensures regulatory compliance.

## System Architecture

The system consists of five interconnected smart contracts:

### 1. Product Registry Contract (`product-registry.clar`)
- Manages product registration and safety certifications
- Tracks product lifecycle and safety testing results
- Maintains manufacturer product portfolios

### 2. Recall Management Contract (`recall-management.clar`)
- Coordinates product recalls and customer notifications
- Tracks recall effectiveness and customer response rates
- Manages recall costs and timeline compliance

### 3. Legal Defense Contract (`legal-defense.clar`)
- Coordinates legal defense for liability claims
- Manages settlement negotiations and payments
- Tracks legal case outcomes and precedents

### 4. Risk Assessment Contract (`risk-assessment.clar`)
- Calculates risk scores based on product data and history
- Determines premium rates using algorithmic models
- Updates risk profiles based on claims and recalls

### 5. Compliance Monitor Contract (`compliance-monitor.clar`)
- Monitors regulatory compliance across jurisdictions
- Tracks safety standard adherence
- Manages compliance reporting and audits

## Key Features

- **Decentralized Product Safety Tracking**: Immutable records of safety tests and certifications
- **Automated Risk Assessment**: Algorithm-driven premium calculation based on real data
- **Efficient Recall Management**: Streamlined recall processes with customer notification tracking
- **Legal Defense Coordination**: Centralized management of liability claims and settlements
- **Regulatory Compliance**: Automated monitoring of safety standards and regulations

## Data Models

### Product
- Product ID, name, category, manufacturer
- Safety certifications and test results
- Risk score and insurance premium
- Regulatory compliance status

### Recall
- Recall ID, affected products, severity level
- Customer notification status and response rates
- Recall costs and timeline compliance
- Resolution status and effectiveness metrics

### Legal Case
- Case ID, claim type, settlement amount
- Legal defense costs and timeline
- Case outcome and precedent value
- Impact on manufacturer risk profile

### Risk Profile
- Manufacturer ID and historical data
- Product category risk factors
- Claims history and recall frequency
- Current premium rates and adjustments

## Getting Started

1. Deploy contracts in the following order:
    - product-registry.clar
    - risk-assessment.clar
    - recall-management.clar
    - legal-defense.clar
    - compliance-monitor.clar

2. Initialize system parameters and regulatory standards

3. Register manufacturers and their product portfolios

4. Begin tracking safety certifications and compliance data

## Testing

Run the comprehensive test suite:

\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios using Vitest.

## Security Considerations

- All contracts use proper access controls and validation
- Risk calculations are transparent and auditable
- Settlement funds are held in secure escrow
- Compliance data is immutable and verifiable

## License

MIT License - See LICENSE file for details
