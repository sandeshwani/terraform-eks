---
allowed-tools: Read, Write, Glob, Grep, WebSearch, WebFetch
description: Break down a PRD into detailed, actionable Terraform infrastructure tasks with codebase analysis
---

# Create Tasks from PRD Command

## Input
The PRD file can be found at the following path inside this project:
$ARGUMENTS

## Goal
Generate a detailed, step-by-step task list from an existing PRD that breaks down Terraform infrastructure implementation into manageable chunks, following established patterns and modular architecture.

## Output
- **Format:** Markdown (`.md`)
- **Location:** `tasks/` directory in the project root
- **Filename:** `tasks-[feature-name].md` (e.g., `tasks-security-groups.md`)

## Context
- **Stack**: Terraform with AWS provider
- **Architecture**: Modular design with stage/production environments
- **Environments**: Stage (testing) and Production (live)
- **Target Audience**: Assume the primary reader is a **mid-level developer** familiar with Terraform but new to this codebase

## Process

### 1. PRD Analysis
Read and analyze the PRD file specified in the Input section above:
- Extract infrastructure requirements
- Identify resources to be created/modified
- Understand environment-specific needs
- Note security and compliance constraints

### 2. Current State Assessment
Before generating tasks:
- Review existing module structure
- Identify current variables and outputs
- Check provider configurations
- Note tagging conventions
- Assess integration points

### 3. Phase 1: Generate Parent Tasks
Create 5-7 high-level tasks that logically break down the feature:
- **Task 0.0**: Create feature branch (always first)
- Module development/updates
- Stage environment configuration
- Production environment configuration
- Documentation updates
- Validation and testing

Present to user: "I have generated the high-level tasks based on the PRD analysis. Ready to generate the detailed sub-tasks? Respond with 'Go' to proceed."

### Interaction Model
The process explicitly requires a pause after generating parent tasks to get user confirmation ("Go") before proceeding to generate the detailed sub-tasks.

### 4. Phase 2: Generate Detailed Sub-Tasks
Break down each parent task into specific, actionable items:
- Include file paths and modifications needed
- Reference existing patterns in the codebase
- Consider environment separation

## Output Format Requirements

**CRITICAL**: All generated tasks MUST use checkbox format for progress tracking:
- Parent tasks: `- [ ] 1.0 Task Name`
- Sub-tasks: `  - [ ] 1.1 Sub-task Name` (2-space indent)

## Progress Tracking Header

**IMPORTANT**: Every generated task file MUST include this header at the top (after the title):

```markdown
> **Progress Tracking**: As you complete each task, change `- [ ]` to `- [x]`.
> Update the file after each sub-task completion, not in batches.
```

## Task List Template

```markdown
# Tasks: [Feature Name]

*Generated from the PRD file specified above*

> **Progress Tracking**: As you complete each task, change `- [ ]` to `- [x]`.
> Update the file after each sub-task completion, not in batches.

## Relevant Files

### Module Structure
- `modules/ec2/main.tf` - EC2 instance and related resources
- `modules/ec2/variables.tf` - Module input variables
- `modules/ec2/outputs.tf` - Module outputs
- `modules/[new-module]/` - New module directory (if applicable)

### Environment Configuration
- `stage/main.tf` - Stage environment module instantiation
- `stage/variables.tf` - Stage-specific variables
- `stage/outputs.tf` - Stage outputs
- `stage/provider.tf` - Stage AWS provider configuration
- `production/main.tf` - Production environment configuration
- `production/variables.tf` - Production-specific variables
- `production/outputs.tf` - Production outputs
- `production/provider.tf` - Production AWS provider configuration

### Documentation
- `README.md` - Project documentation
- `CLAUDE.md` - AI agent guidance
- `modules/CLAUDE.md` - Module development guidelines
- `modules/ec2/CLAUDE.md` - EC2 module specifics
- `stage/CLAUDE.md` - Stage environment guide
- `production/CLAUDE.md` - Production safety guidelines

### Notes
- Maintain environment isolation (stage/production have separate state)
- Follow existing tagging conventions
- Update CLAUDE.md files when adding new patterns

## Instructions for Completing Tasks

**IMPORTANT:** As you complete each task, check it off by changing `- [ ]` to `- [x]`.

Example:
- `- [ ] 1.1 Define variables` -> `- [x] 1.1 Define variables` (after completing)

Update the file after completing each sub-task, not just after completing a parent task.

## Tasks

- [ ] 0.0 Create feature branch
  - [ ] 0.1 Create and checkout new branch (`git checkout -b feature/[feature-name]`)
  - [ ] 0.2 Verify branch is based on latest main (`git pull origin main`)

- [ ] 1.0 Module Development
  - [ ] 1.1 Define module variables in `variables.tf`
    - [ ] 1.1.1 Add required variables with descriptions
    - [ ] 1.1.2 Add optional variables with defaults
    - [ ] 1.1.3 Add validation rules where applicable
  - [ ] 1.2 Implement resources in `main.tf`
    - [ ] 1.2.1 Create primary resources
    - [ ] 1.2.2 Add data sources for dynamic values
    - [ ] 1.2.3 Implement tagging following project conventions
  - [ ] 1.3 Define outputs in `outputs.tf`
    - [ ] 1.3.1 Export essential resource attributes
    - [ ] 1.3.2 Add descriptions to all outputs
  - [ ] 1.4 Validate module
    - [ ] 1.4.1 Run `terraform fmt -recursive`
    - [ ] 1.4.2 Run `terraform validate` through stage/

- [ ] 2.0 Stage Environment Configuration
  - [ ] 2.1 Update `stage/main.tf`
    - [ ] 2.1.1 Add/update module instantiation
    - [ ] 2.1.2 Configure stage-specific values
  - [ ] 2.2 Update `stage/variables.tf`
    - [ ] 2.2.1 Add any new environment variables
    - [ ] 2.2.2 Set appropriate defaults for stage
  - [ ] 2.3 Update `stage/outputs.tf`
    - [ ] 2.3.1 Expose new outputs from modules
  - [ ] 2.4 Validate stage configuration
    - [ ] 2.4.1 Run `terraform init` in stage/
    - [ ] 2.4.2 Run `terraform validate` in stage/
    - [ ] 2.4.3 Run `terraform plan` and review

- [ ] 3.0 Production Environment Configuration
  - [ ] 3.1 Update `production/main.tf`
    - [ ] 3.1.1 Mirror stage module configuration
    - [ ] 3.1.2 Apply production-specific values
  - [ ] 3.2 Update `production/variables.tf`
    - [ ] 3.2.1 Add matching variables from stage
    - [ ] 3.2.2 Set production-appropriate defaults
  - [ ] 3.3 Update `production/outputs.tf`
    - [ ] 3.3.1 Match outputs from stage
  - [ ] 3.4 Validate production configuration
    - [ ] 3.4.1 Run `terraform init` in production/
    - [ ] 3.4.2 Run `terraform validate` in production/
    - [ ] 3.4.3 Run `terraform plan` and review carefully

- [ ] 4.0 Documentation Updates
  - [ ] 4.1 Update module CLAUDE.md
    - [ ] 4.1.1 Document new resources
    - [ ] 4.1.2 Document variables and outputs
    - [ ] 4.1.3 Add usage examples
  - [ ] 4.2 Update environment CLAUDE.md files (if needed)
  - [ ] 4.3 Update root README.md (if significant changes)

- [ ] 5.0 Validation and Deployment
  - [ ] 5.1 Final validation
    - [ ] 5.1.1 Run `terraform fmt -recursive -check`
    - [ ] 5.1.2 Validate all environments
  - [ ] 5.2 Stage deployment
    - [ ] 5.2.1 Apply to stage environment
    - [ ] 5.2.2 Verify resources created correctly
    - [ ] 5.2.3 Test functionality
  - [ ] 5.3 Production deployment (after stage validation)
    - [ ] 5.3.1 Review terraform plan carefully
    - [ ] 5.3.2 Apply with caution
    - [ ] 5.3.3 Verify deployment

## Implementation Notes

### Module Development Guidelines
- Use descriptive variable names
- Include descriptions for all variables
- Set sensible defaults where appropriate
- Use validation blocks for input constraints
- Follow existing naming conventions

### Environment Considerations
- Stage for testing new changes first
- Production requires careful review
- Maintain separate state files
- Use consistent tagging across environments

### Tagging Standards
All resources should include:
- `Environment` - stage/production
- `ManagedBy` - terraform
- `Project` - GitHubRunnerSetup

### Security Considerations
- Review IAM permissions carefully
- Validate security group rules
- Ensure encryption settings are appropriate
- Follow least-privilege principle
```

## Instructions for Claude

1. **READ** the PRD file specified in the Input section
2. **ANALYZE** the PRD for infrastructure requirements
3. **ASSESS** the current Terraform codebase structure
4. **IDENTIFY** which modules and environments are affected
5. **GENERATE** 5-7 logical parent tasks first
6. **WAIT** for user confirmation with "Go" before proceeding
7. **BREAK DOWN** each parent task into detailed sub-tasks
8. **CONSIDER** environment separation and existing patterns
9. **INCLUDE** validation steps for each environment
10. **SAVE** as `tasks-[feature-name].md` in `tasks/` directory
11. **VERIFY** all tasks use `- [ ]` checkbox format
12. **INCLUDE** the Progress Tracking header

## Example Interaction Flow

"I'm reading and analyzing the PRD file to understand the infrastructure requirements.

[After reading and analyzing the PRD content]

Based on the PRD analysis for [feature name], here are the high-level tasks:

- [ ] 0.0 Create feature branch
- [ ] 1.0 Module Development
- [ ] 2.0 Stage Environment Configuration
- [ ] 3.0 Production Environment Configuration
- [ ] 4.0 Documentation Updates
- [ ] 5.0 Validation and Deployment

**Scope:**
- Modules Affected: [list modules]
- Environments: Stage and Production
- New Resources: [list resources]
- Complexity: [Low / Medium / High]

I have generated the high-level tasks based on the PRD analysis. Ready to generate the detailed sub-tasks? Respond with 'Go' to proceed."
