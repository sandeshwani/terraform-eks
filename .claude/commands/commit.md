---
allowed-tools: Bash, Read, Edit, Grep, Glob
description: Create properly formatted git commits with Terraform validation
---

# Git Commit Command

## Input
Provide the following information:
- **Commit Message**: Brief description of changes in imperative mood
- **Files to Commit**: Specific files/paths or "all" for all changed files

Example input: `Add instance tags to EC2 module`

## Goal
Create a git commit following the project's workflow requirements, including mandatory Terraform validation and proper message formatting.

## Context
- **Project Type**: Terraform infrastructure project for GitHub Runner EC2 setup
- **Validation**: `terraform fmt` and `terraform validate` must pass
- **Message Format**: Conventional commit style - brief, imperative mood description
- **CI/CD**: GitHub Actions pipeline runs after push
- **Structure**: Modular architecture with `modules/`, `stage/`, and `production/` directories

## Process

### 1. Initial Validation
Check git status and working directory:
```bash
git status
```
- Identify modified files
- Verify we're on the correct branch
- Ensure no merge conflicts

### 2. Run Terraform Validation (MANDATORY)

#### Format Check
```bash
# Format all Terraform files recursively
terraform fmt -recursive

# Verify formatting (returns non-zero if changes needed)
terraform fmt -recursive -check
```

#### Validate Configuration
For each environment directory that has changes:
```bash
# If stage/ files changed
cd stage && terraform init -backend=false && terraform validate && cd ..

# If production/ files changed
cd production && terraform init -backend=false && terraform validate && cd ..

# If modules/ files changed, validate through stage
cd stage && terraform init -backend=false && terraform validate && cd ..
```

### 3. Stage Files
Stage the appropriate files:
```bash
# For specific files
git add <file1> <file2> ...

# For all changes
git add .
```

### 4. Re-check Formatting After Staging
Run formatting again after staging:
```bash
terraform fmt -recursive
```
If any files were modified by formatting, re-stage them:
```bash
git status
git add <modified-files>
```

### 5. Create Commit
Format the commit message properly:
```bash
git commit -m "$(cat <<'EOF'
<description>
EOF
)"
```

### 6. Verify Commit
Check the commit was created correctly:
```bash
git log --oneline -1
```

### 7. Push Changes (if requested)
Push to the remote branch:
```bash
git push origin <branch-name>
```

### 8. Check for Existing PR and Auto-Update (AUTOMATED)
After pushing to remote, automatically check if a PR exists and update it:
```bash
# Get current branch name
BRANCH=$(git branch --show-current)

# Check for existing PR on current branch
EXISTING_PR=$(gh pr list --head "$BRANCH" --json number 2>/dev/null)

if [[ -n "$EXISTING_PR" && "$EXISTING_PR" != "[]" ]]; then
  echo "Existing PR found for branch: $BRANCH"
  echo "Automatically updating PR description..."
  # Claude should invoke the /create-pr command here
fi
```

**CRITICAL WORKFLOW**: If a PR exists after pushing:
1. Claude MUST automatically invoke the `/create-pr` command
2. The `/create-pr` command will detect the existing PR and update it
3. This ensures PR descriptions stay synchronized with the latest commits

## Command Examples

### Example 1: Commit Specific Files
```
Input: "Add instance tags to EC2 module"
Files: modules/ec2/main.tf, modules/ec2/variables.tf

Process:
1. terraform fmt -recursive
2. terraform validate (in stage/)
3. git add modules/ec2/main.tf modules/ec2/variables.tf
4. terraform fmt -recursive
5. git add modules/ec2/main.tf modules/ec2/variables.tf
6. git commit -m "Add instance tags to EC2 module"
```

### Example 2: Commit All Changes with Push
```
Input: "Update stage environment instance type"
Files: all
Push: yes

Process:
1. terraform fmt -recursive
2. cd stage && terraform validate && cd ..
3. git add .
4. terraform fmt -recursive
5. git add .
6. git commit -m "Update stage environment instance type"
7. git push origin feature/instance-type-update
8. Check for existing PR: gh pr list --head feature/instance-type-update
9. PR exists -> Automatically invoke /create-pr command
```

## Error Handling

### Terraform Format Failures
If terraform fmt modifies files:
1. Files are auto-formatted
2. Re-stage modified files
3. Proceed with commit

### Terraform Validation Failures
If validation fails:
1. Read the error message carefully
2. Fix the configuration issue
3. Re-run validation
4. Repeat until all validations pass

### Modified Files After Staging
If files are modified by terraform fmt after staging:
1. This is expected behavior
2. Always re-stage modified files
3. Use `git status` to identify modified files

## Commit Message Format

### Required Format
```
<description>
```

### Guidelines
1. **Imperative mood**: "Add feature" not "Added feature"
2. **Brief**: 50-72 characters recommended
3. **Descriptive**: Explain what the change does

### Good Examples
- `Add EC2 instance tagging to module`
- `Configure production instance type`
- `Update provider version constraints`
- `Fix security group ingress rules`
- `Refactor variable definitions for clarity`

### Bad Examples
- `fixed stuff` (too vague)
- `Updated the terraform` (past tense, too vague)
- `Changes` (not descriptive)

## Quality Checklist

Before creating any commit:
- [ ] Terraform format check passes (`terraform fmt -recursive -check`)
- [ ] Terraform validation passes (`terraform validate`)
- [ ] Commit message is in imperative mood
- [ ] Files modified by fmt are re-staged
- [ ] Commit contains only related changes

## Notes

### Terraform Validation Workflow
The project requires:
1. **terraform fmt**: Auto-formats HCL files for consistency
2. **terraform validate**: Validates configuration syntax and internal consistency

### Directory-Specific Validation
- **modules/**: Validate by running validate in stage/ or production/
- **stage/**: Initialize and validate directly
- **production/**: Initialize and validate directly

### CI/CD Integration
After pushing:
- GitHub Actions pipeline runs automatically
- Monitor pipeline status
- Fix issues if pipeline fails

### PR Integration (Automated)
When pushing to a branch with an existing PR:
- Claude automatically detects the existing PR
- Claude automatically invokes `/create-pr` to update the PR description
- The PR description is regenerated to reflect all commits

## Instructions for Claude

1. **ALWAYS** run terraform fmt before committing
2. **ALWAYS** run terraform validate before committing
3. **ALWAYS** re-stage files after final formatting check
4. **NEVER** skip validation - commits will fail CI/CD
5. **VERIFY** commit message is clear and descriptive
6. **CHECK** git status after each major step
7. **REFUSE** to commit if terraform validation doesn't pass
8. **CRITICAL - AUTO-UPDATE PR**: After pushing to remote:
   - Check if a PR exists using `gh pr list --head`
   - If a PR exists, **AUTOMATICALLY invoke the `/create-pr` command**
   - This is fully automated - no user intervention required

## Troubleshooting

### "Terraform format keeps changing files"
- Run `terraform fmt -recursive` until no changes
- Re-stage all modified files
- Then commit

### "Terraform validation fails"
- Read error messages carefully
- Check variable references
- Verify provider configuration
- Ensure modules are properly referenced

### "Commit message unclear"
- Use imperative mood ("Add" not "Added")
- Be specific about what changed
- Keep it concise (50-72 chars recommended)
