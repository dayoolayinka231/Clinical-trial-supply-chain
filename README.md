# Clinical Trial Supply Chain

## Overview

The Clinical Trial Supply Chain platform is a blockchain-based pharmaceutical research system that manages investigational drug distribution, temperature monitoring, and inventory tracking for clinical trials with complete regulatory compliance and audit trails.

## Purpose

This platform modernizes clinical trial supply management by:

- **Distributing Investigational Drugs**: Track drug shipments from manufacturing to clinical sites
- **Monitoring Storage Temperatures**: Real-time temperature compliance verification
- **Tracking Inventory**: Maintain accurate drug inventory across all trial sites
- **Coordinating Shipments**: Optimize delivery logistics and chain of custody
- **Ensuring Protocol Compliance**: Maintain regulatory compliance throughout the supply chain

## Key Features

### Drug Distribution Management
- Batch tracking and lot number management
- Expiration date monitoring
- Dosage form and strength tracking
- Distribution to multiple clinical sites
- Chain of custody verification

### Temperature Monitoring
- Real-time temperature logging
- Excursion detection and alerts
- Compliance verification
- Temperature-sensitive product handling
- Cold chain integrity maintenance

### Inventory Tracking
- Site-level inventory management
- Stock level monitoring
- Automated reorder triggers
- Drug accountability records
- Wastage and destruction tracking

### Shipment Coordination
- Multi-site distribution planning
- Courier assignment and tracking
- Delivery confirmation
- Transit time monitoring
- Emergency shipment prioritization

### Protocol Compliance
- GCP (Good Clinical Practice) compliance
- FDA/EMA regulatory requirements
- Audit trail maintenance
- Protocol deviation tracking
- Investigator oversight

## Smart Contract Architecture

### Trial Supply Coordinator Contract

The core `trial-supply-coordinator` contract manages:

- **Drug Registry**: Investigational product information and specifications
- **Shipment Tracking**: Distribution records and chain of custody
- **Inventory System**: Site-level stock management
- **Temperature Logs**: Environmental monitoring data
- **Compliance Records**: Regulatory audit trails

## Use Cases

### Pharmaceutical Sponsors
- Oversee global trial drug supply
- Ensure compliance and quality
- Track drug accountability
- Manage supply forecasting

### Clinical Research Organizations (CROs)
- Coordinate multi-site distributions
- Monitor inventory levels
- Handle logistics operations
- Generate compliance reports

### Clinical Sites
- Receive and track drug shipments
- Monitor storage conditions
- Manage site inventory
- Report dispensing activities

### Regulatory Auditors
- Verify compliance records
- Review audit trails
- Inspect temperature logs
- Validate chain of custody

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/dayoolayinka231/Clinical-trial-supply-chain.git

# Navigate to project directory
cd Clinical-trial-supply-chain

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

## Contract Functions

### Administrative Functions
- `register-drug-product`: Add investigational drugs to registry
- `create-shipment`: Initiate drug distribution
- `update-temperature-threshold`: Set compliance limits
- `approve-site`: Authorize clinical sites

### Operational Functions
- `record-shipment-delivery`: Confirm receipt at site
- `log-temperature-reading`: Record storage conditions
- `update-inventory`: Adjust stock levels
- `report-deviation`: Flag protocol violations

### Query Functions
- `get-drug-details`: Retrieve product information
- `get-shipment-status`: Track distribution progress
- `get-site-inventory`: View stock levels
- `get-temperature-log`: Access monitoring data

## Regulatory Compliance

This platform supports compliance with:
- FDA 21 CFR Part 11 (Electronic Records)
- ICH GCP Guidelines
- EU Clinical Trials Regulation
- Good Distribution Practice (GDP)
- Chain of Custody requirements

## License

MIT License - See LICENSE file for details

## Support

For questions or issues:
- Open a GitHub issue
- Contact: dayoolayinka231@gmail.com

## Acknowledgments

Built with Clarity smart contracts on the Stacks blockchain for transparent and compliant clinical trial supply chain management.
