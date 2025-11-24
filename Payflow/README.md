# Payflow

**Smart payment management system on Stacks blockchain**

Payflow is a decentralized protocol for creating and managing payment workflows with Bitcoin-backed security. Streamline payment requests, automate settlements, and maintain transparent transaction records—all powered by the Stacks blockchain.

## 🚀 Features

- **Create Records**: Generate payment records with amounts, memos, and deadlines
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security guarantees
- **Instant Fulfillment**: Fast transaction processing with smart contract automation
- **Sender Assignment**: Optional sender specification for directed payments
- **Record Tracking**: Monitor pending, fulfilled, and cancelled records in real-time
- **Deadline Management**: Automatic deadline enforcement with update capabilities
- **Cancellation Support**: Receivers can cancel outstanding records as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain interactions

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/IckyVEE/payflow.git
cd payflow

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `create-record`
Create a new payment record with specified parameters.

```clarity
(contract-call? .payflow create-record 
  u4000000  ;; amount in microSTX (4 STX = 4,000,000 microSTX)
  "Marketing services - January 2025"  ;; memo
  u1800  ;; deadline (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional sender
```

#### `fulfill-record`
Fulfill a pending record by transferring STX to the receiver.

```clarity
(contract-call? .payflow fulfill-record u1)  ;; record-id
```

#### `cancel-record`
Cancel a pending record (receiver only).

```clarity
(contract-call? .payflow cancel-record u1)  ;; record-id
```

#### `update-deadline`
Update the deadline of a pending record (receiver only).

```clarity
(contract-call? .payflow update-deadline u1 u2200)  ;; record-id, new-deadline
```

### Read-Only Functions

#### `get-record`
Retrieve complete record information by ID.

```clarity
(contract-call? .payflow get-record u1)
```

#### `is-fulfilled`
Check fulfillment status of a record.

```clarity
(contract-call? .payflow is-fulfilled u1)
```

#### `is-lapsed`
Verify if a record has passed its deadline.

```clarity
(contract-call? .payflow is-lapsed u1)
```

## 🏗️ Architecture

Payflow consists of three core components:

1. **Smart Contract Layer** (`payflow.clar`) - On-chain payment logic and state management
2. **Web Application** (Coming Soon) - User-friendly interface for record management
3. **Backend Services** (Coming Soon) - Notification system and analytics platform

### Data Model

Each payment record contains:
- Receiver address (principal)
- Optional sender address (principal)
- Amount in microSTX (uint)
- Memo/description (string)
- State (pending/fulfilled/cancelled)
- Initiation timestamp
- Payment deadline
- Fulfillment details (timestamp, fulfiller)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (requires sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Freelance Payments**: Contractors can request payment with clear expectations
- **Subscription Services**: Automate recurring payment workflows
- **Service Providers**: Manage client payments with transparent records
- **E-commerce**: Generate payment links for online transactions
- **Cross-Border Transactions**: Enable global payments without traditional banking
- **Rental Payments**: Landlords can create monthly payment records
- **B2B Settlements**: Streamline business-to-business payment processes
- **Crowdfunding**: Manage contribution records for projects

## 🔐 Security

- Smart contract-enforced payment processing removes intermediaries
- Atomic STX transfers guarantee secure fund movement
- Role-based authorization restricts record modifications
- Deadline enforcement prevents processing of expired records
- Immutable blockchain records provide audit trail
- Non-custodial architecture—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] React-based web dashboard
- [ ] Email and push notifications for record events
- [ ] Customizable record templates
- [ ] Multi-currency display options
- [ ] sBTC integration for native Bitcoin payments
- [ ] Mobile applications (iOS and Android)
- [ ] REST API for third-party integrations
- [ ] Recurring payment automation
- [ ] Analytics and reporting dashboard
- [ ] Bulk record creation tools
- [ ] Payment scheduling features
- [ ] Multi-signature support
- [ ] Split payment functionality

## 🤝 Contributing

We welcome contributions from the community! To contribute:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes (`git commit -m 'Add your feature'`)
4. Push to the branch (`git push origin feature/your-feature`)
5. Open a Pull Request
