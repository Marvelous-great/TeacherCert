# TeacherCert

A decentralized smart contract system for verifying teaching credentials, endorsements, and background clearances on the Stacks blockchain using Clarity.

## Overview

TeacherCert provides a transparent and immutable system for managing teacher certifications, including professional credentials, subject-specific endorsements, and background clearances. The contract enables authorized educational institutions and licensing boards to issue, update, and revoke certifications while providing public verification capabilities.

## Features

- **Credential Management**: Issue, renew, and revoke teaching credentials with expiration tracking
- **Subject Endorsements**: Manage subject-specific teaching endorsements with multiple proficiency levels
- **Background Clearances**: Track background check statuses with clearance type and validity periods
- **Authorized Verifiers**: Control access through a system of authorized verifiers (educational institutions, licensing boards)
- **Public Verification**: Allow anyone to verify the validity and status of teacher credentials
- **Expiration Tracking**: Automatic validation of credential expiry based on block height
- **Immutable Records**: Leverage blockchain technology for tamper-proof certification records

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

#### Teacher Credentials
- Teacher ID
- Full Name
- Credential Type (Elementary, Secondary, Special Education, etc.)
- Issuing Authority
- Issue Date
- Expiry Date
- Active Status

#### Subject Endorsements
- Subject Name
- Endorsement Level (Basic, Advanced, Specialist)
- Issuing Authority
- Issue Date
- Expiry Date
- Active Status

#### Background Clearances
- Clearance Type (FBI, State, Child Abuse, etc.)
- Clearance Status (Clear, Pending, Flagged)
- Issuing Authority
- Issue Date
- Expiry Date
- Active Status

### Error Codes

- `u100`: ERR-NOT-AUTHORIZED - Caller is not authorized to perform this action
- `u101`: ERR-ALREADY-EXISTS - Credential or endorsement already exists
- `u102`: ERR-NOT-FOUND - Requested record not found
- `u103`: ERR-EXPIRED - Credential has expired
- `u104`: ERR-INVALID-CLEARANCE - Invalid clearance status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TeacherCert
```

2. Navigate to the contract directory:
```bash
cd TeacherCert_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Adding an Authorized Verifier

Only the contract admin can add authorized verifiers:

```clarity
(contract-call? .TeacherCert add-verifier
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    "State Board of Education")
```

### Issuing a Teaching Credential

Authorized verifiers can issue credentials:

```clarity
(contract-call? .TeacherCert issue-credential
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    "TEACH-12345"
    "Jane Smith"
    "Secondary Education"
    u1000
    u52560)
```

### Issuing a Subject Endorsement

```clarity
(contract-call? .TeacherCert issue-endorsement
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    "Mathematics"
    "Advanced"
    u1000
    u52560)
```

### Issuing a Background Clearance

```clarity
(contract-call? .TeacherCert issue-clearance
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    "FBI Background Check"
    "Clear"
    u1000
    u26280)
```

### Verifying a Teacher's Credential

Anyone can verify credentials:

```clarity
(contract-call? .TeacherCert verify-credential
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    block-height)
```

### Verifying a Subject Endorsement

```clarity
(contract-call? .TeacherCert verify-endorsement
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    "Mathematics"
    block-height)
```

### Renewing a Credential

```clarity
(contract-call? .TeacherCert renew-credential
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    u78840)
```

### Revoking a Credential

```clarity
(contract-call? .TeacherCert revoke-credential
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### Administrative Functions

#### `add-verifier`
Adds an authorized verifier to the system.
- **Access**: Contract admin only
- **Parameters**:
  - `verifier` (principal): Address of the verifier
  - `name` (string-ascii 100): Name of the verifying organization
- **Returns**: `(ok bool)`

#### `deactivate-verifier`
Deactivates an authorized verifier.
- **Access**: Contract admin only
- **Parameters**:
  - `verifier` (principal): Address of the verifier to deactivate
- **Returns**: `(ok bool)` or `ERR-NOT-FOUND`

### Credential Management Functions

#### `issue-credential`
Issues a new teaching credential.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `teacher-id` (string-ascii 50): Unique teacher identifier
  - `full-name` (string-ascii 100): Teacher's full name
  - `credential-type` (string-ascii 50): Type of credential
  - `issue-date` (uint): Issue date in block height
  - `expiry-date` (uint): Expiry date in block height
- **Returns**: `(ok bool)` or error

#### `renew-credential`
Renews an existing credential with a new expiry date.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `new-expiry-date` (uint): New expiry date in block height
- **Returns**: `(ok bool)` or error

#### `revoke-credential`
Revokes a teacher's credential.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
- **Returns**: `(ok bool)` or `ERR-NOT-FOUND`

### Endorsement Management Functions

#### `issue-endorsement`
Issues a subject-specific endorsement.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `subject` (string-ascii 50): Subject name
  - `endorsement-level` (string-ascii 50): Level of endorsement
  - `issue-date` (uint): Issue date in block height
  - `expiry-date` (uint): Expiry date in block height
- **Returns**: `(ok bool)` or error

#### `revoke-endorsement`
Revokes a subject endorsement.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `subject` (string-ascii 50): Subject name
- **Returns**: `(ok bool)` or `ERR-NOT-FOUND`

### Background Clearance Functions

#### `issue-clearance`
Issues a background clearance record.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `clearance-type` (string-ascii 50): Type of clearance
  - `clearance-status` (string-ascii 20): Status (Clear, Pending, Flagged)
  - `issue-date` (uint): Issue date in block height
  - `expiry-date` (uint): Expiry date in block height
- **Returns**: `(ok bool)`

#### `update-clearance-status`
Updates the status of a background clearance.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `teacher` (principal): Teacher's address
  - `clearance-status` (string-ascii 20): New status
- **Returns**: `(ok bool)` or `ERR-NOT-FOUND`

### Read-Only Functions

#### `is-authorized-verifier`
Checks if a principal is an authorized and active verifier.
- **Parameters**: `verifier` (principal)
- **Returns**: `bool`

#### `get-credential`
Retrieves a teacher's credential information.
- **Parameters**: `teacher` (principal)
- **Returns**: `(ok (optional credential-data))`

#### `get-endorsement`
Retrieves a teacher's endorsement for a specific subject.
- **Parameters**:
  - `teacher` (principal)
  - `subject` (string-ascii 50)
- **Returns**: `(ok (optional endorsement-data))`

#### `get-clearance`
Retrieves a teacher's background clearance information.
- **Parameters**: `teacher` (principal)
- **Returns**: `(ok (optional clearance-data))`

#### `verify-credential`
Verifies if a teacher has a valid, non-expired, active credential.
- **Parameters**:
  - `teacher` (principal)
  - `current-block-height` (uint)
- **Returns**: `(ok {valid: bool, credential: (optional credential-data)})`

#### `verify-endorsement`
Verifies if a teacher has a valid endorsement for a specific subject.
- **Parameters**:
  - `teacher` (principal)
  - `subject` (string-ascii 50)
  - `current-block-height` (uint)
- **Returns**: `(ok {valid: bool, endorsement: (optional endorsement-data)})`

#### `verify-clearance`
Verifies if a teacher has a valid background clearance with "Clear" status.
- **Parameters**:
  - `teacher` (principal)
  - `current-block-height` (uint)
- **Returns**: `(ok {valid: bool, clearance: (optional clearance-data)})`

#### `get-verifier-info`
Retrieves information about a verifier.
- **Parameters**: `verifier` (principal)
- **Returns**: `(ok (optional verifier-data))`

## Deployment Guide

### Testing on Devnet

1. Start the local devnet:
```bash
clarinet integrate
```

2. Deploy the contract in the Clarinet console:
```clarity
::deploy_contract TeacherCert ./contracts/TeacherCert.clar
```

### Deploying to Testnet

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Deploying to Mainnet

1. Review and update mainnet configuration in `settings/Mainnet.toml`

2. Ensure you have sufficient STX in your deployment wallet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment:
```bash
stacks-cli contract get <contract-address> TeacherCert
```

## Security Notes

### Access Control

- Only the contract admin can add or deactivate verifiers
- Only authorized and active verifiers can issue, renew, or revoke credentials
- All verification functions are public and read-only
- The contract owner is set to `tx-sender` at deployment time

### Best Practices

1. **Verifier Management**: Regularly audit authorized verifiers and deactivate unused or compromised accounts
2. **Expiration Dates**: Set realistic expiration dates based on regulatory requirements
3. **Status Updates**: Keep clearance statuses updated to reflect the most current information
4. **Block Height**: Use consistent block height references for expiration checks
5. **Credential Types**: Maintain standardized naming conventions for credential types, endorsement levels, and clearance types

### Limitations

- Once issued, credential historical data cannot be modified (only status can be changed)
- Each teacher can have only one primary credential record
- Endorsements are per subject - multiple endorsements require separate records
- Background clearances are stored as single records and updated in place
- The contract does not implement automatic expiration - verification must check block height

### Audit Recommendations

- Regular review of authorized verifiers
- Monitoring of credential issuance patterns
- Validation of expiration date logic
- Testing of revocation and renewal workflows
- Review of clearance status updates

## License

This project is provided as-is for educational and certification management purposes.

## Contributing

Contributions are welcome. Please ensure all changes pass Clarinet checks and include appropriate tests.

## Support

For questions or issues, please open an issue in the repository or contact the contract administrator.
