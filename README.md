
LearnAid is a decentralized autonomous organization built on the Stacks blockchain that facilitates educational grants for displaced individuals worldwide. The platform connects donors, educators, and refugees through a transparent, community-driven governance model that ensures learning resources reach those who need them most.

## Core Mission

Provide accessible, verifiable, and sustainable learning grants to refugees and displaced persons, enabling them to pursue education despite geographic and economic barriers.

## Key Features

### Grant Management
- **Application System**: Refugees submit detailed education funding requests with verification credentials
- **Multi-tier Grants**: Support for various educational needs (language courses, vocational training, university degrees, certification programs)
- **Milestone Tracking**: Break large grants into phases with deliverable checkpoints
- **Progress Verification**: Community validators review and approve milestone completions

### Governance Framework
- **Member Voting**: Token-weighted governance for grant approvals and policy changes
- **Proposal System**: Community members submit and vote on funding allocations
- **Transparency**: All transactions and decisions recorded immutably on-chain
- **Emergency Override**: Multi-signature safety mechanism for urgent situations

### Donor Ecosystem
- **Direct Contributions**: Send funds directly to specific applicants or general pool
- **Recurring Donations**: Set up automated monthly contributions
- **Impact Tracking**: Monitor how contributions are utilized by recipients
- **Recognition System**: Donor tiers and achievement badges for sustained support

### Validator Network
- **Educational Verification**: Community members validate enrollment and progress
- **Reputation Scoring**: Track validator accuracy and participation history
- **Incentive Structure**: Earn rewards for accurate verification work
- **Dispute Resolution**: Challenge and review verification decisions

## Technical Architecture

### Smart Contract Components

**Grant Registry**
- Stores all grant applications with metadata
- Tracks funding status and disbursement history
- Manages milestone definitions and completions

**Governance Module**
- Handles proposal creation and voting mechanics
- Implements quorum requirements and time locks
- Manages member registration and voting power

**Treasury Management**
- Secures donated funds in escrow
- Automates disbursements upon milestone approval
- Maintains reserve pools for operational costs

**Validator System**
- Records verification submissions and reviews
- Calculates reputation scores based on accuracy
- Distributes rewards for validation work

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet configured
- Node.js environment

### Installation

```bash
git clone <repository-url>
cd learn-aid
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test

# Deploy to devnet
clarinet integrate
```

## Grant Application Process

1. **Registration**: Create applicant profile with refugee status documentation
2. **Submission**: Complete grant application with education plan and budget
3. **Community Review**: Members evaluate application merit and legitimacy
4. **Voting Period**: Governance token holders vote on approval
5. **Milestone Setup**: Break approved grant into verifiable phases
6. **Disbursement**: Receive funds as milestones are validated and completed
7. **Reporting**: Submit progress updates and completion certificates

## Governance Participation

### Becoming a Member
- Contribute donations to receive governance tokens
- Stake existing tokens to increase voting weight
- Participate in validator network to earn additional influence

### Proposal Types
- Grant approval requests
- Policy amendments
- Treasury allocation adjustments
- Validator reward rate changes
- Emergency fund activations

### Voting Mechanics
- One token equals one vote
- Minimum quorum required for passage
- Time-locked implementation periods
- Veto power for critical changes

## Security Considerations

- Multi-signature requirements for large transactions
- Time-delayed execution for governance decisions
- Emergency pause functionality
- Transparent audit logs for all operations
- Rate limiting on withdrawals

## Roadmap

**Phase 1**: Core grant application and approval system
**Phase 2**: Milestone tracking and validation network
**Phase 3**: Governance token distribution and voting
**Phase 4**: Mobile application for refugee access
**Phase 5**: Integration with education platforms and credential verification services

## Contributing

We welcome contributions from developers, educators, and humanitarian organizations. Please review our contribution guidelines and code of conduct before submitting pull requests.

## License

MIT License - See LICENSE file for details

## Contact

- Website: [learnaid.org]
- Discord: [community channel]
- Email: support@learnaid.org

## Acknowledgments

Built with support from refugee advocacy organizations, educational institutions, and the Stacks blockchain community.
