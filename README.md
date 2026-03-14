
## Overview

ScholarNFT revolutionizes educational funding by creating a trustless scholarship system where:
- **Sponsors** create scholarship opportunities as NFTs with specific criteria and funding amounts
- **Students** submit applications directly to the blockchain
- **Automatic distribution** ensures transparent and fair allocation of funds
- **NFT ownership** represents successful scholarship awards with permanent proof

## Core Features

### For Sponsors
- Create scholarship NFTs with custom criteria (GPA requirements, field of study, etc.)
- Set funding amounts and application deadlines
- Review and approve applications transparently
- Track scholarship impact and student progress

### For Students
- Browse available scholarships with clear criteria
- Submit applications with required documentation
- Receive NFTs as proof of scholarship awards
- Access funding upon meeting milestone requirements

### System Benefits
- **Transparency**: All transactions and decisions recorded on blockchain
- **Immutability**: Scholarship terms and awards cannot be altered post-creation
- **Efficiency**: Reduced administrative overhead through smart contracts
- **Global Access**: Students worldwide can access opportunities without geographic barriers

## Smart Contract Architecture

The system consists of a single comprehensive smart contract that manages:

1. **Scholarship Creation**: Sponsors mint scholarship NFTs with embedded criteria
2. **Application Management**: Students submit applications linked to specific scholarships
3. **Review Process**: Transparent evaluation and approval mechanisms
4. **Fund Distribution**: Automatic release of funds upon approval
5. **NFT Awards**: Permanent proof of scholarship achievement

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd ScholarNFT

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Usage

1. **Deploy Contract**: Use Clarinet to deploy to testnet/mainnet
2. **Create Scholarships**: Sponsors call `create-scholarship` function
3. **Submit Applications**: Students use `apply-for-scholarship` function
4. **Review Applications**: Sponsors call `review-application` function
5. **Claim Awards**: Approved students call `claim-scholarship` function

## Contract Functions

### Public Functions
- `create-scholarship`: Create a new scholarship opportunity
- `apply-for-scholarship`: Submit application for specific scholarship
- `review-application`: Sponsor reviews and approves/rejects applications
- `claim-scholarship`: Student claims approved scholarship funds
- `update-application-status`: Update application progress

### Read-Only Functions
- `get-scholarship-details`: Retrieve scholarship information
- `get-application-details`: View application status and details
- `get-student-scholarships`: List scholarships awarded to student
- `get-sponsor-scholarships`: List scholarships created by sponsor
- `get-total-scholarships`: Get total number of scholarships created

## Data Structures

### Scholarship NFT
- Unique ID and metadata URI
- Sponsor information
- Funding amount and criteria
- Application deadline
- Selection process details

### Application
- Student wallet address
- Academic credentials
- Personal statement
- Required documents hash
- Application timestamp

## Security Features

- Owner-only functions for scholarship management
- Application deadline enforcement
- Double-spending prevention
- Immutable scholarship terms
- Transparent selection criteria

## Testing

The project includes comprehensive tests for:
- Scholarship creation and management
- Application submission and review
- Fund distribution mechanisms
- NFT minting and transfers
- Edge cases and error handling

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Development

### Adding Features
1. Modify the smart contract in `contracts/scholar-nft.clar`
2. Update tests in `tests/scholar-nft_test.ts`
3. Run `clarinet check` to validate syntax
4. Test thoroughly before deployment

### Contributing
1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit pull request

## License

This project is open source and available under the MIT License.

## Support

For technical support or questions:
- Create an issue in the repository
- Join our Discord community
- Review documentation at docs/

---

**Built with ❤️ for educational equity and blockchain innovation**