# Ethelo Groups Platform

Matrix-based encrypted group communication platform with AT Protocol integration and Bluesky federation.

## Project Structure

```
ethelo-platform/
├── api-server/              # REST API server (Node.js/TypeScript)
│   ├── src/
│   │   ├── routes/          # API route definitions
│   │   ├── controllers/     # Request handlers
│   │   ├── services/        # Business logic
│   │   ├── models/          # Database models (TypeORM/Prisma)
│   │   ├── middleware/      # Auth, validation, logging
│   │   ├── utils/           # Helper functions
│   │   └── types/           # TypeScript type definitions
│   ├── config/              # Configuration files
│   └── tests/               # Unit tests
│
├── at-protocol-bridge/      # AT Protocol integration service
│   ├── src/
│   │   ├── did/             # DID generation and management
│   │   ├── lexicon/         # Custom AT Protocol schemas
│   │   ├── signing/         # Cryptographic signing service
│   │   ├── relay/           # Relay integration
│   │   └── storage/         # DID document storage
│   ├── config/
│   └── tests/
│
├── infrastructure/          # Infrastructure-as-Code
│   ├── terraform/           # Terraform modules
│   │   ├── modules/         # Reusable modules
│   │   └── environments/    # Environment configs
│   ├── helm-charts/         # Kubernetes Helm charts
│   ├── ansible/             # Configuration management
│   └── kubernetes/          # K8s manifests
│
├── database/                # Database management
│   ├── migrations/          # Schema migrations
│   ├── seeds/               # Seed data
│   └── schemas/             # Schema documentation
│
├── docs/                    # Documentation
│   ├── architecture/        # Architecture decisions
│   ├── api/                 # API documentation
│   ├── security/            # Security documentation
│   └── deployment/          # Deployment guides
│
├── scripts/                 # Utility scripts
│   ├── provisioning/        # Group provisioning scripts
│   ├── backup/              # Backup scripts
│   └── maintenance/         # Maintenance scripts
│
└── tests/                   # Integration tests
    ├── integration/         # Integration tests
    ├── e2e/                 # End-to-end tests
    └── performance/         # Load tests
```

## Technology Stack

- **API Server**: Node.js + TypeScript + Express
- **Database**: PostgreSQL 14+
- **ORM**: Prisma (or TypeORM)
- **Matrix Server**: Synapse (Python)
- **Identity**: AT Protocol DIDs (did:web)
- **Infrastructure**: Terraform + Kubernetes + Helm
- **Monitoring**: Prometheus + Grafana
- **Logging**: Grafana Loki

## Key Features

### Security & Authentication
- **End-to-End Encryption**: Matrix Megolm protocol
- **Cryptographic User Verification**: Posts signed with user's private key
- **DID-based Identity**: AT Protocol DIDs for federated identity
- **Admin Access Controls**: Admins cannot impersonate users (cryptographic guarantee)

### Core Functionality
- Encrypted group chat with threading
- Direct messages with blocking
- Member management and moderation
- Configurable message history visibility
- AT Protocol integration for public posting
- Automated group provisioning

## Security Architecture: User Verification

### Problem: Preventing Admin/Hacker Impersonation

The platform implements **cryptographic proof-of-authorship** to ensure that only the actual user can create posts attributed to them.

**Key Principles**:
1. **User-Controlled Key Pairs**: Each user has a private key that only they control
2. **Client-Side Signing**: Posts are signed on the user's device before transmission
3. **Public Verification**: Anyone can verify that a post was signed by the claimed user
4. **Immutable Audit Trail**: All signatures are logged and cannot be forged

### Implementation

See: `docs/security/USER_VERIFICATION.md` for detailed implementation

**Components**:
- `at-protocol-bridge/src/signing/` - Signing service
- `at-protocol-bridge/src/did/` - Key management
- `database/schemas/user_keys.sql` - Key storage schema
- `api-server/src/middleware/verify-signature.ts` - Signature verification

## Getting Started

### Prerequisites

- Node.js 18+
- PostgreSQL 14+
- Docker & Kubernetes (for local development)
- Terraform 1.5+

### Quick Start

```bash
# 1. Clone the repository
git clone <repo-url>
cd ethelo-platform

# 2. Install API server dependencies
cd api-server
npm install

# 3. Set up database
cd ../database
npm run migrate

# 4. Configure environment
cp .env.example .env
# Edit .env with your configuration

# 5. Start development servers
cd ../api-server
npm run dev

cd ../at-protocol-bridge
npm run dev
```

## Development

### Running Tests

```bash
# Unit tests
npm test

# Integration tests
npm run test:integration

# E2E tests
npm run test:e2e
```

### Database Migrations

```bash
cd database
npm run migrate:create <migration-name>
npm run migrate:up
npm run migrate:down
```

### Infrastructure

```bash
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

## Documentation

- [Architecture Overview](docs/architecture/OVERVIEW.md)
- [API Reference](docs/api/README.md)
- [Security Model](docs/security/README.md)
- [User Verification System](docs/security/USER_VERIFICATION.md)
- [DID Integration](docs/architecture/DID_INTEGRATION.md)
- [Deployment Guide](docs/deployment/README.md)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development guidelines.

## License

[License TBD]

## References

- [Matrix Specification](https://spec.matrix.org/)
- [AT Protocol Specification](https://atproto.com/)
- [Bluesky Documentation](https://docs.bsky.app/)
