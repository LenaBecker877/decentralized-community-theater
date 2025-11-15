# Decentralized Community Theater Platform

A blockchain-based community theater platform built on Stacks that coordinates productions, manages talent, and promotes local performing arts.

## Overview

The Decentralized Community Theater Platform revolutionizes how community theater groups organize productions, coordinate talent, book venues, and engage with audiences. By leveraging blockchain technology, the platform provides transparent talent management, verifiable production histories, and streamlined coordination tools.

## Features

### Talent Management
- Actor and crew member profiles
- Skills and experience verification
- Portfolio and resume management
- Availability tracking
- Performance history records

### Casting Coordination
- Production casting calls
- Audition scheduling
- Role assignment and tracking
- Cast communication tools
- Understudies and backup management

### Production Management
- Production planning and timeline tracking
- Rehearsal scheduling
- Task assignment and coordination
- Budget tracking
- Production milestone management

### Venue Management
- Venue booking and scheduling
- Technical requirements coordination
- Resource allocation
- Venue availability tracking
- Setup and teardown coordination

### Audience Engagement
- Ticket distribution system
- Show scheduling and announcements
- Audience feedback collection
- Community engagement tools
- Season planning

## Smart Contracts

### theater-production-coordinator
The core contract manages all theater operations including:
- Talent database with casting coordination
- Production planning and rehearsal scheduling
- Venue booking and technical resource management
- Audience engagement and ticket distribution systems
- Performance tracking and community reputation

## Technical Architecture

Built using:
- **Clarity** - Smart contract language for Stacks blockchain
- **Stacks Blockchain** - Layer-1 blockchain for Bitcoin
- **Clarinet** - Development environment and testing framework

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet

### Installation
```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd decentralized-community-theater

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing
```bash
# Run tests
clarinet test

# Interactive console
clarinet console
```

## Contract Functions

### Talent Functions
- `register-talent` - Register as actor or crew member
- `update-talent-profile` - Update skills and availability
- `add-experience` - Add performance history

### Production Functions
- `create-production` - Initialize new theater production
- `schedule-rehearsal` - Schedule rehearsal sessions
- `assign-role` - Assign roles to talent
- `update-production-status` - Track production progress

### Venue Functions
- `register-venue` - Add venue to platform
- `book-venue` - Reserve venue for production
- `update-venue-availability` - Manage venue calendar

### Audience Functions
- `distribute-tickets` - Manage ticket allocation
- `schedule-show` - Set performance dates
- `submit-review` - Collect audience feedback

## Use Cases

1. **Community Theater Groups**: Coordinate all aspects of local theater productions
2. **Independent Producers**: Manage casting and production logistics
3. **Venues**: Track bookings and resource allocation
4. **Performers**: Build verifiable portfolio and find opportunities
5. **Audiences**: Discover local theater and engage with community arts

## Security

- Smart contracts validated for security
- Principal-based authentication
- Role-based access control
- Transparent transaction history
- Verifiable credentials

## Contributing

Contributions are welcome! Please follow standard GitHub workflow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Submit a pull request

## License

MIT License

## Contact

For questions and support, please open an issue in the GitHub repository.

## Acknowledgments

Built to support and promote community theater and local performing arts through blockchain technology.
