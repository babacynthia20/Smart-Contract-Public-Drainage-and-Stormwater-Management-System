# Smart Contract Public Drainage and Stormwater Management System

A comprehensive blockchain-based system for managing municipal stormwater infrastructure, maintenance scheduling, and flood control operations.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of public drainage and stormwater infrastructure:

### 1. Storm Drain Maintenance Contract (`storm-drain-maintenance.clar`)
- Coordinates cleaning and repair of storm water drainage systems
- Tracks maintenance schedules and completion status
- Manages contractor assignments and work orders
- Records maintenance history and costs

### 2. Flood Control System Management Contract (`flood-control-management.clar`)
- Manages pumps, levees, and flood barriers during severe weather
- Controls activation/deactivation of flood control equipment
- Tracks system status and operational capacity
- Manages emergency response protocols

### 3. Catch Basin Cleaning Contract (`catch-basin-cleaning.clar`)
- Schedules regular cleaning of street-level storm water collection points
- Tracks debris removal and basin capacity
- Manages cleaning crew assignments
- Records cleaning frequency and effectiveness

### 4. Erosion Control Coordination Contract (`erosion-control-coordination.clar`)
- Manages installation of barriers and vegetation to prevent soil erosion
- Tracks erosion control project status
- Coordinates with environmental agencies
- Monitors effectiveness of erosion prevention measures

### 5. Water Runoff Monitoring Contract (`water-runoff-monitoring.clar`)
- Tracks storm water flow and identifies areas prone to flooding
- Records rainfall data and runoff measurements
- Identifies high-risk flooding areas
- Generates alerts for potential flooding events

## Key Features

- **Decentralized Management**: Each contract operates independently while maintaining data integrity
- **Transparent Operations**: All maintenance activities and system status are recorded on-chain
- **Emergency Response**: Automated alerts and response protocols for severe weather events
- **Cost Tracking**: Comprehensive financial tracking for all maintenance and operations
- **Performance Metrics**: Data-driven insights for system optimization

## Contract Interactions

While contracts operate independently, they share common data structures and error codes for consistency:

- **Common Error Codes**: Standardized error handling across all contracts
- **Shared Data Types**: Consistent data structures for locations, dates, and status tracking
- **Event Logging**: Comprehensive logging for audit trails and reporting

## Deployment Requirements

- Stacks blockchain testnet/mainnet
- Clarinet development environment
- Administrative privileges for contract deployment
- Initial funding for contract operations

## Usage

Each contract provides public functions for:
- Creating and managing work orders/schedules
- Updating system status and measurements
- Querying historical data and current status
- Managing personnel and equipment assignments

## Testing

Comprehensive test suite included using Vitest framework covering:
- Contract deployment and initialization
- Core functionality testing
- Error handling validation
- Edge case scenarios
- Integration testing between contracts

## Security Considerations

- Role-based access control for administrative functions
- Input validation for all public functions
- Proper error handling and state management
- Audit trails for all critical operations
