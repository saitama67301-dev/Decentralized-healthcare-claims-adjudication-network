# Decentralized Healthcare Claims Adjudication Network

## Overview

This project coordinates healthcare claims adjudication between providers (hospitals, clinics), insurers, and regulators using smart contracts. The goal is to reduce fraud and delays by encoding key business rules on-chain and providing a shared, auditable state.

A regional network with 50 hospitals and 10 insurers can use this system to process around 1M claims per year. Standard procedures can be auto-approved using parameterized benefit rules, while exceptions are routed for manual review.

## Architecture

The Clarinet workspace is structured as:

- `Clarinet.toml` – Clarinet configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network and deployment settings
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests and scripts

The design splits responsibilities into four self-contained contracts (no traits or cross-contract calls):

- `provider-registry`
- `policy-benefit-rules`
- `claim-submission-and-routing`
- `claim-adjudication-and-settlement`

## Contracts

### `provider-registry`

Maintains verified identities, licenses, and specialties of healthcare providers. Links providers to allowed billing codes and plan contracts.

### `policy-benefit-rules`

Stores policy benefit tables, co-pay logic, pre-authorization rules, and coverage limits per insurance plan in a parameterized way.

### `claim-submission-and-routing`

Accepts claims from providers, validates basic structure, and routes each claim to the correct insurer/plan, timestamping submission for SLA tracking.

### `claim-adjudication-and-settlement`

Applies benefit rules to claim line items, flags exceptions for manual review, and records settlement outcomes once approved.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and ongoing changes.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used; each contract operates on its own data.
- External systems (portals, batch processors, regulators) can use read-only functions to query the current state of providers, policies, and claims.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

