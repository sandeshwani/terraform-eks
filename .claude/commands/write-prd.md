---
allowed-tools: Read, WebSearch, WebFetch
description: Generate a comprehensive Product Requirements Document (PRD) for Terraform infrastructure features
---

# Create PRD Command

## Goal
Generate a detailed Product Requirements Document (PRD) that helps break down Terraform infrastructure features into implementable tasks, with a focus on modular design, environment separation, and clear technical direction.

## Context
- **Stack**: Terraform with AWS provider (~> 5.0)
- **Infrastructure**: EC2-based GitHub Runner setup
- **Architecture**: Modular design with stage/production environments
- **Region**: us-east-1
- **Target**: Features will be split into small, manageable Terraform tasks

## Process

### 1. Initial Analysis
When given a feature request, first understand:
- Infrastructure problem being solved
- Target environments (stage, production, or both)
- Target users (DevOps, development teams)
- Integration requirements with existing infrastructure

### 2. Clarifying Questions
Before writing the PRD, ask targeted clarifying questions. **Only ask questions where the answer isn't reasonably inferable from the initial prompt**.

**Formatting Requirements:**
- Number all questions (1, 2, 3, etc.)
- List options for each question as A, B, C, D
- Make it simple for users to respond with selections like "1A, 2B, 3C"

**Question Categories (pick relevant ones only):**

**Infrastructure Context:**
1. What infrastructure challenge does this solve?
2. Who are the primary users?
   A. DevOps/Platform teams
   B. Development teams
   C. Security teams
   D. All teams

**Scope:**
1. Which environments are affected?
   A. Stage only (testing)
   B. Production only
   C. Both environments
   D. New environment needed
2. Which modules need changes?
   A. Existing EC2 module
   B. New module required
   C. Multiple modules
   D. Environment configs only

**Technical Scope:**
1. Does this require new AWS resources?
   A. Yes, new resource types
   B. Modify existing resources
   C. Configuration only
   D. New provider/data sources
2. Complexity level?
   A. Simple variable/output addition
   B. New resource in existing module
   C. New module creation
   D. Major architectural change

### Example Question Format
```
1. What is the primary goal of this infrastructure change?
   A. Enable new functionality (e.g., security groups, IAM)
   B. Improve security posture
   C. Optimize cost/performance
   D. Enable monitoring/observability

2. Which modules need modification?
   A. EC2 module only
   B. New module required
   C. Multiple existing modules
   D. Environment configuration only

3. What level of changes are needed?
   A. Add variables/outputs to existing module
   B. Add new resources to existing module
   C. Create new module entirely
   D. Restructure architecture

Please respond with your choices (e.g., 1A, 2B, 3C) and any additional context.
```

### 3. Generate PRD Structure

## PRD Template

```markdown
# PRD: [Feature Name]

## Overview
Brief description of the infrastructure feature and the problem it solves.

## Business Goals
- Primary objective (e.g., improve security, enable functionality)
- Success metrics (specific and measurable)
- Expected impact on operations

## User Stories
- As a [DevOps engineer/developer], I want to [action] so that [benefit]
- Include operational scenarios
- Consider failure modes and recovery

## Functional Requirements

### Core Features
1. [Numbered list of must-have functionality]
2. [Be specific about Terraform resources]
3. [Include validation and constraints]

### Terraform Requirements
- New resources to create
- Variables required (with types and descriptions)
- Outputs to expose
- Data sources needed

### Environment Requirements
- Stage environment specifics
- Production environment specifics
- Differences between environments (if any)

## Technical Implementation Notes

### Module Design
- Module location and structure
- Interface (variables and outputs)
- Resource naming conventions
- Tagging requirements

### AWS Resources
- Resource types and configurations
- IAM requirements (if any)
- Security group rules (if any)
- Networking considerations

### State Considerations
- Impact on existing state
- Migration requirements (if any)
- Dependency ordering

## Non-Goals (Out of Scope)
- Clear boundaries of what this feature will NOT include
- Future iterations explicitly excluded
- Other AWS services not in scope

## Success Metrics
- Terraform apply succeeds in both environments
- Resources created as expected
- No disruption to existing infrastructure
- Documentation updated

## Task Breakdown Preparation
- Module development tasks
- Stage environment tasks
- Production environment tasks
- Documentation tasks
- Validation tasks

## Deployment Considerations
- Order of operations (stage before production)
- Rollback strategy
- Verification steps
- Monitoring/alerting needs

## Open Questions
- Specific implementation details to resolve
- Stakeholder decisions needed
- Security/compliance approvals

## Acceptance Criteria
- Specific, measurable criteria for completion
- terraform fmt passes
- terraform validate passes (all environments)
- terraform plan shows expected changes
- terraform apply succeeds
- Resources function as expected
- Documentation updated
```

## Instructions for Claude

1. **DO NOT** start writing the PRD immediately
2. **ALWAYS** ask clarifying questions first, but only where answers aren't inferable
3. **SELECT** questions from categories based on what's unclear
4. **FORMAT** questions with numbered questions and lettered options
5. **FOCUS** on Terraform infrastructure value
6. **CONSIDER** how changes affect both stage and production
7. **ASSUME** the reader is a developer familiar with Terraform but new to this codebase
8. **SAVE** the final PRD as `prd-[feature-name].md` in the `prds/` directory
9. **INCLUDE** specific Terraform resource types and configurations

## Example Question Flow

"I see you want to add [feature] to the infrastructure. Before I create the PRD, let me ask a few clarifying questions:

1. What infrastructure challenge does this solve?
   A. Enable new functionality
   B. Improve security
   C. Optimize cost/performance
   D. Enable monitoring

2. Which modules are affected?
   A. EC2 module only
   B. New module required
   C. Multiple modules
   D. Environment configs only

3. What level of Terraform changes?
   A. Add variables/outputs
   B. Add resources to existing module
   C. Create new module
   D. Restructure architecture

4. Any AWS resources beyond EC2?
   A. Security groups
   B. IAM roles/policies
   C. Other networking
   D. No additional resources

Please respond with your choices (e.g., 1A, 2B, 3C, 4A) and any additional context about the infrastructure needs."

## Context About This Project

- **Purpose**: Terraform infrastructure for GitHub Runner EC2 instances
- **Structure**: Modular architecture with `modules/`, `stage/`, `production/`
- **Current Module**: EC2 module with Ubuntu 22.04 AMI selection
- **Environment**: AWS us-east-1, Terraform >= 1.0.0, AWS provider ~> 5.0
- **Users**: DevOps and development teams
- **Tagging**: Environment, ManagedBy, Project tags on all resources

## About the PRD

$ARGUMENTS
