# Decentralized Food Safety and Traceability System

A comprehensive blockchain-based system for ensuring food safety and traceability in local farmers markets using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides end-to-end traceability and safety verification for local food products through five interconnected smart contracts:

1. **Farmer Certification Contract** - Validates organic, pesticide-free, and other farming certifications
2. **Product Origin Tracking Contract** - Records where each product was grown and harvested
3. **Temperature Monitoring Contract** - Ensures perishable foods maintain safe temperatures during transport
4. **Allergen Labeling Contract** - Provides accurate allergen information for consumers
5. **Food Safety Incident Reporting Contract** - Tracks and responds to foodborne illness reports

## Key Features

### 🌱 Farmer Certification
- Verify organic certifications
- Track pesticide-free status
- Manage certification expiry dates
- Support multiple certification types

### 📍 Product Origin Tracking
- Record farm location and details
- Track harvest dates and methods
- Maintain product batch information
- Verify authenticity of local products

### 🌡️ Temperature Monitoring
- Monitor cold chain compliance
- Record temperature readings during transport
- Alert on temperature violations
- Ensure perishable food safety

### ⚠️ Allergen Management
- Comprehensive allergen labeling
- Consumer safety alerts
- Accurate ingredient tracking
- Regulatory compliance

### 🚨 Incident Reporting
- Track foodborne illness reports
- Rapid response system
- Product recall management
- Consumer protection

## Smart Contract Architecture

### Data Structures

Each contract uses optimized data structures for efficient storage and retrieval:

- **Maps** for key-value storage (farmer records, product batches, etc.)
- **Variables** for system configuration and counters
- **Lists** for tracking related items

### Security Features

- **Access Control**: Role-based permissions for farmers, inspectors, and administrators
- **Data Validation**: Comprehensive input validation and error handling
- **Immutable Records**: Blockchain-based audit trail
- **Emergency Controls**: Circuit breakers for critical situations

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository
2. Install dependencies: \`npm install\`
3. Run tests: \`npm test\`
4. Deploy contracts: \`clarinet deploy\`

### Usage

#### For Farmers
1. Register with certification details
2. Add products with origin information
3. Monitor temperature during transport
4. Update allergen information

#### For Consumers
1. Verify product authenticity
2. Check certification status
3. View allergen information
4. Report safety incidents

#### For Market Operators
1. Verify farmer certifications
2. Monitor compliance
3. Handle incident reports
4. Maintain system integrity

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment
- Function execution
- Error handling
- Edge cases
- Integration scenarios

## Contract Specifications

### Error Codes

- \`u100-u199\`: Farmer certification errors
- \`u200-u299\`: Product origin errors
- \`u300-u399\`: Temperature monitoring errors
- \`u400-u499\`: Allergen labeling errors
- \`u500-u599\`: Incident reporting errors

### Data Types

- **Principal**: User addresses and contract identifiers
- **Uint**: Numeric values (IDs, timestamps, temperatures)
- **String-ascii**: Text data (names, descriptions)
- **Bool**: Status flags and validation results

## Security Considerations

- All functions include proper access control
- Input validation prevents malicious data
- Emergency pause functionality for critical issues
- Audit trail for all operations

## Future Enhancements

- Integration with IoT sensors for automated monitoring
- Mobile app for consumer verification
- Advanced analytics and reporting
- Cross-market compatibility

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For technical support or questions, please open an issue in the repository.
