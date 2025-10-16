# Livestock Insurance System

## Overview
Added a comprehensive livestock insurance system that allows livestock owners to purchase insurance policies for their animals, file claims for losses or damages, and receive payouts. This independent feature operates alongside the existing livestock management system without requiring cross-contract interactions.

## Technical Implementation

### New Data Structures
- **Insurance Policies**: Maps token IDs to policy details including coverage amount, premium paid, policy type, and duration
- **Insurance Claims**: Tracks claim requests with approval status and processing state  
- **Insurance Fund**: Centralized fund that collects premiums and pays out approved claims

### Key Functions Added
- `purchase-insurance`: Buy insurance policy (basic/comprehensive/premium) for specified duration
- `file-insurance-claim`: Submit insurance claim for covered losses
- `process-insurance-claim`: Owner-only function to approve/deny claims  
- `renew-insurance-policy`: Extend existing policy duration
- `calculate-premium`: Calculate insurance costs based on animal weight and policy type
- `is-policy-active`: Check if insurance policy is currently valid

### Premium Calculation
- Base premium: 100,000 microSTX
- Coverage multipliers: Basic (2x), Comprehensive (5x), Premium (10x)
- Coverage amount: Animal weight × multiplier × 1,000 microSTX
- Duration scaling: Cost scales linearly with policy length

## Testing & Validation
- ✅ Contract passes clarinet check
- ✅ All npm tests successful  
- ✅ CI/CD pipeline configured
- ✅ Clarity v3 compliant with proper error handling
- ✅ Independent feature with no cross-contract dependencies
- ✅ Comprehensive input validation and security checks