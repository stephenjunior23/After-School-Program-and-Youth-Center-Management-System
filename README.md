# After-School Program and Youth Center Management System

A comprehensive blockchain-based management system built on the Stacks blockchain using Clarity smart contracts. This system provides transparent, secure, and efficient operations for youth centers and after-school programs.

## System Overview

This system consists of five interconnected Clarity smart contracts that handle all aspects of youth center operations:

1. **Program Management** - Create and manage after-school programs
2. **Staff Management** - Handle staff qualifications and assignments
3. **Enrollment Management** - Student enrollment and attendance tracking
4. **Communication** - Parent communication and progress reporting
5. **Community Partnership** - Resource coordination and partnerships

## Architecture

### Contract Structure

\`\`\`
contracts/
├── program-management.clar      # Core program operations
├── staff-management.clar        # Staff and qualifications
├── enrollment-management.clar   # Student enrollment and attendance
├── communication.clar          # Parent communication system
└── community-partnership.clar  # Community resources and partnerships
\`\`\`

### Data Models

#### Program Structure
```clarity
{
  id: uint,
  name: (string-ascii 100),
  description: (string-ascii 500),
  capacity: uint,
  min-age: uint,
  max-age: uint,
  fee: uint,
  active: bool,
  created-at: uint
}
