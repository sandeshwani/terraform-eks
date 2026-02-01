---
allowed-tools: Bash, Read, Glob, Grep
description: Create or update GitHub pull requests with proper formatting
---

# Create/Update Pull Request Command

## Input
Provide the following information:
- **Action**: "create" for new PR or "update" for existing PR
- **PR Type**: FEATURE, FIX, REFACTOR, DOCS, CHORE, or INFRA
- **Title**: Brief descriptive title (will be formatted automatically)
- **Target Branch**: Target branch for PR (default: main)
- **Draft**: Whether to create as draft PR (default: false)
- **PR Number**: Required only for updates

Example inputs:
- Create: `INFRA, "Add EC2 instance tags", main`
- Create Draft: `FEATURE, "Work in progress module", main, draft`
- Update: `Update PR #123 with new commits`

## Goal
Create new GitHub pull requests or update existing ones with properly formatted descriptions and comprehensive change documentation following project standards.

## Context
- **Project Type**: Terraform infrastructure project for GitHub Runner EC2 setup
- **PR Format**: Must include AI-generated header and structured sections
- **Header**: `**AUTO-GENERATED DESCRIPTION by [USERNAME]'s Local Claude Code Instance - [DATE] [TIME] ET**`
- **Title Format**: `[TYPE]: Brief descriptive title`
- **GitHub CLI**: Uses `gh` command for PR operations
- **Time Zone**: All timestamps must be in Eastern Time (ET)
- **Branch Convention**: `username/description` or `feature/description`

## Process

### 1. Validate Prerequisites
Check git status, branch naming, and remote status:
```bash
# Get current branch name
BRANCH=$(git branch --show-current)
echo "Current branch: $BRANCH"

# Verify we're NOT on main/master
if [[ "$BRANCH" == "main" || "$BRANCH" == "master" ]]; then
  echo "ERROR: Cannot create PR from main/master branch"
  exit 1
fi

# Check for uncommitted changes
git status --porcelain

# Validate Terraform formatting
terraform fmt -recursive -check
```

### 2. Ensure Branch is Pushed
Push branch to remote if not already pushed:
```bash
# Check if branch exists on remote
if ! git ls-remote --heads origin "$BRANCH" | grep -q "$BRANCH"; then
  echo "Branch not pushed. Pushing with upstream tracking..."
  git push -u origin "$BRANCH"
else
  git push origin "$BRANCH"
fi
```

### 3. Check for Existing PR
Determine if PR already exists:
```bash
# Check for existing PR on current branch
EXISTING_PR=$(gh pr list --head "$BRANCH" --json number 2>/dev/null)
if [[ -n "$EXISTING_PR" && "$EXISTING_PR" != "[]" ]]; then
  echo "Existing PR found. Proceeding to update workflow."
  PR_NUMBER=$(echo "$EXISTING_PR" | jq -r '.[0].number')
else
  echo "No existing PR. Proceeding to create workflow."
fi
```
- If PR exists -> Proceed to update workflow (Step 5B)
- If no PR -> Proceed to create workflow (Step 5A)

### 4. Get Current Eastern Time and Username
```bash
CURRENT_TIME=$(TZ='America/New_York' date '+%B %d, %Y %l:%M %p ET')
USERNAME=$(whoami)
echo "Current time: $CURRENT_TIME"
echo "Username: $USERNAME"
```

### 5A. Create New PR (if no existing PR)

#### Gather Information
```bash
# Review commits to be included
git log --oneline main..HEAD

# See changed files
git diff main...HEAD --name-only

# Get commit count
COMMIT_COUNT=$(git rev-list --count main..HEAD)

# Get detailed stats
git diff main...HEAD --stat

# CRITICAL: Get the FULL DIFF to understand ALL changes
git diff main...HEAD
```

#### Analyze Changes
Before writing the description, Claude **MUST**:
1. **Run `git diff main...HEAD`** to see the COMPLETE diff
2. Read the diff carefully to understand WHAT changed in each file
3. Identify Terraform resources added/modified/removed
4. Note any breaking changes or new dependencies
5. Check which environments are affected (stage, production, or both)

#### Generate PR Description
Create a **concise, value-focused** description:

```bash
# Set variables
USERNAME=$(whoami)
CURRENT_TIME=$(TZ='America/New_York' date '+%B %d, %Y %l:%M %p ET')
COMMIT_COUNT=$(git rev-list --count main..HEAD)
PR_TYPE="INFRA"  # Replace with actual type
PR_TITLE="Brief descriptive title"  # Replace with actual title
TARGET_BRANCH="main"

# Create PR with formatted description
gh pr create \
  --title "[${PR_TYPE}]: ${PR_TITLE}" \
  --base "${TARGET_BRANCH}" \
  --label "ai-generated" \
  --body "$(cat <<EOF
**AUTO-GENERATED DESCRIPTION by ${USERNAME}'s Local Claude Code Instance - ${CURRENT_TIME}**

## Overview

[1-2 sentences: What infrastructure change does this PR make and why?]

## Changes

[Bulleted list of specific Terraform changes. Group by directory/module.]

- **modules/ec2**: [What changed and why]
- **stage/**: [Environment-specific changes]
- **production/**: [Environment-specific changes]

## Environments Affected

- [ ] Stage
- [ ] Production

## Terraform Plan Summary

[Brief summary of resources to be added/changed/destroyed]

<!-- CONDITIONAL SECTIONS: Only include if applicable -->

## Breaking Changes
<!-- ONLY include if there ARE breaking changes -->
- [Describe what breaks and migration path]

## Dependencies
<!-- ONLY include if new providers/modules added -->
- [New dependency]: [Justification]

## Review Notes
<!-- ONLY include if specific areas need attention -->
- [Areas requiring careful review]

## Validation

- [ ] \`terraform fmt -recursive\` passes
- [ ] \`terraform validate\` passes in stage/
- [ ] \`terraform validate\` passes in production/
- [ ] \`terraform plan\` reviewed for stage
- [ ] \`terraform plan\` reviewed for production

---
${COMMIT_COUNT} commits
EOF
)"
```

#### Draft PR Option
For work-in-progress changes:
```bash
gh pr create \
  --title "Draft: [${PR_TYPE}]: ${PR_TITLE}" \
  --base "${TARGET_BRANCH}" \
  --label "ai-generated" \
  --draft \
  --body "..."
```

### 5B. Update Existing PR (if PR exists)

When updating an existing PR, **regenerate the entire description from scratch** by analyzing all commits from main to HEAD.

```bash
# Set variables
USERNAME=$(whoami)
CURRENT_TIME=$(TZ='America/New_York' date '+%B %d, %Y %l:%M %p ET')
PR_NUMBER=123  # Replace with actual PR number

# Get existing PR details
gh pr view ${PR_NUMBER} --json title

# Review ALL commits
git log --oneline main..HEAD

# Get FULL CUMULATIVE DIFF
git diff main...HEAD

# Get commit count
COMMIT_COUNT=$(git rev-list --count main..HEAD)
```

#### Regenerate Complete PR Description
```bash
gh pr edit ${PR_NUMBER} --body "$(cat <<EOF
**AUTO-GENERATED DESCRIPTION by ${USERNAME}'s Local Claude Code Instance - ${CURRENT_TIME}**

## Overview

[1-2 sentences describing the complete PR scope]

## Changes

[Complete list of all changes across all commits]

- **modules/ec2**: [All changes to this module]
- **stage/**: [All stage changes]
- **production/**: [All production changes]

## Environments Affected

- [ ] Stage
- [ ] Production

## Terraform Plan Summary

[Summary of all resources affected]

## Validation

- [ ] \`terraform fmt -recursive\` passes
- [ ] \`terraform validate\` passes in stage/
- [ ] \`terraform validate\` passes in production/
- [ ] \`terraform plan\` reviewed for stage
- [ ] \`terraform plan\` reviewed for production

---
${COMMIT_COUNT} commits
EOF
)"
```

### 6. Verify PR Creation/Update
```bash
# View the PR
gh pr view ${PR_NUMBER} --web

# Or view details
gh pr view ${PR_NUMBER}
```

### 7. Monitor Pipeline Status
```bash
# Check workflow status
gh run list --branch $(git branch --show-current)

# View specific run
gh run view
```

## PR Title Format

### Required Format
```
[TYPE]: Brief descriptive title
```

### Type Options
- `[INFRA]` - Infrastructure changes (most common for Terraform)
- `[FEATURE]` - New functionality
- `[FIX]` - Bug fixes
- `[REFACTOR]` - Code structure improvements
- `[DOCS]` - Documentation changes
- `[CHORE]` - Maintenance tasks

### Examples
- `[INFRA]: Add EC2 instance tags to module`
- `[FIX]: Correct security group ingress rules`
- `[REFACTOR]: Simplify variable definitions`

## Error Handling

### Branch Not Pushed
```bash
git push -u origin $(git branch --show-current)
```

### PR Already Exists
1. Get existing PR number
2. Switch to update workflow
3. Regenerate complete description

### GitHub CLI Not Authenticated
```bash
gh auth login
gh auth status
```

## Quality Checklist

Before creating/updating any PR:
- [ ] Terraform formatting passes
- [ ] Terraform validation passes
- [ ] Title includes type prefix
- [ ] Description includes Overview and Changes sections
- [ ] Eastern Time is accurate
- [ ] No placeholder text remains
- [ ] **For updates**: Description covers ALL changes from `git diff main...HEAD`

## Notes

### Required Description Sections
1. **Overview** - 1-2 sentence summary
2. **Changes** - Bulleted list by directory/module
3. **Environments Affected** - Which environments change
4. **Validation** - Checklist of validation steps

### Conditional Sections
- **Breaking Changes** - Only if there ARE breaking changes
- **Dependencies** - Only if new providers/modules added
- **Review Notes** - Only if specific areas need attention

### Terraform-Specific Considerations
- Always note which environments are affected
- Include terraform plan summary when possible
- Reference specific resources being modified
- Note any state migrations required

## Instructions for Claude

### Critical Rules
1. **ALWAYS** check for existing PR before creating new one
2. **ALWAYS** use current Eastern Time via bash command
3. **ALWAYS** push branch before attempting to create PR
4. **ALWAYS** analyze changed files to understand the changes
5. **NEVER** leave placeholder text in final description
6. **NEVER** create duplicate PRs - update existing ones

### Content Guidelines
- **INCLUDE** Overview, Changes, Environments, and Validation sections
- **OMIT** conditional sections if not applicable
- **BE CONCISE** - every line should add value
- **REGENERATE** complete description when updating
- **ANALYZE** Terraform changes to provide specific, accurate descriptions

### Full Diff Analysis for Updates
When updating an existing PR:
1. **ALWAYS run `git diff main...HEAD`**
2. The diff shows CUMULATIVE changes across ALL commits
3. Description MUST cover ALL changes, not just the latest commit

## Troubleshooting

### "Cannot create PR"
- Ensure branch is pushed to remote
- Check if PR already exists
- Verify gh authentication

### "Time format incorrect"
- Always use: `TZ='America/New_York' date '+%B %d, %Y %l:%M %p ET'`
- Never manually type timestamps

### "Description only shows latest commit"
- Run `git diff main...HEAD` (NOT `git diff HEAD~1`)
- Analyze the FULL diff output
- Re-run `/create-pr` after fixing
