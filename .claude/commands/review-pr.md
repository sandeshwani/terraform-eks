---
allowed-tools: Bash, Read, Glob, Grep
description: Review GitHub pull requests with comprehensive Terraform analysis and proper formatting
---

# Review Pull Request Command

## Input
- **PR Number**: The pull request number to review (required)
- **Focus Areas**: Specific aspects to review (optional)

Example: `Review PR #123` or `Review PR #123, focus on security groups`

## Goal
Provide a single comprehensive technical review for a GitHub pull request. If a previous AI-generated review exists, **replace it entirely** rather than adding another comment.

## Critical Rules

1. **One Review Per PR**: Never have multiple AI-generated reviews. Always find and replace existing ones.
2. **Checks Must Pass**: Only review when all checks are GREEN or pending approval.
3. **Complete Analysis**: Review ALL changes in the PR, not just the latest commit.
4. **Replace, Don't Append**: When re-reviewing, delete the old AI review and post a fresh one.
5. **Terraform Focus**: Analyze Terraform-specific concerns (resources, state, security).

## Process

### Step 1: Verify Check Status

```bash
gh pr checks PR_NUMBER
```

- **All passing**: Proceed with review
- **Some failing**: Stop - do not review until fixed
- **Running**: Wait for completion

### Step 2: Get Current Time and User

```bash
CURRENT_TIME=$(TZ='America/New_York' date '+%B %d, %Y %l:%M %p ET')
USERNAME=$(whoami)
echo "Review by: $USERNAME at $CURRENT_TIME"
```

### Step 3: Check for Existing AI Review

Find and delete any previous AI-generated review:

```bash
# Get all comments on the PR
COMMENTS=$(gh api repos/:owner/:repo/issues/PR_NUMBER/comments --paginate 2>/dev/null)

# Find comment ID containing our AI signature
AI_COMMENT_ID=$(echo "$COMMENTS" | jq -r '.[] | select(.body | contains("AUTO-GENERATED REVIEW by")) | .id' | head -1)

if [ -n "$AI_COMMENT_ID" ] && [ "$AI_COMMENT_ID" != "null" ]; then
    echo "Found existing AI review (comment ID: $AI_COMMENT_ID). Deleting..."
    gh api repos/:owner/:repo/issues/comments/$AI_COMMENT_ID --method DELETE
    echo "Deleted previous AI review. Will post fresh review."
else
    echo "No existing AI review found. Will create new review."
fi
```

### Step 4: Gather PR Information

```bash
# View PR details
gh pr view PR_NUMBER

# Get all commits in the PR
gh pr view PR_NUMBER --json commits | jq -r '.commits[] | "\(.oid[:7]) \(.messageHeadline)"'

# View all changes
gh pr diff PR_NUMBER

# Get changed files
gh pr diff PR_NUMBER --name-only
```

### Step 5: Analyze ALL Changes

Review the complete PR diff for:

| Aspect | What to Check for Terraform |
|--------|------------------------------|
| **Resources** | Correct resource types, naming, configuration |
| **Variables** | Proper types, descriptions, defaults, validation |
| **Outputs** | Useful outputs with descriptions |
| **Security** | IAM permissions, security groups, encryption |
| **State** | Potential state migration issues |
| **Modules** | Proper module structure and reusability |
| **Environments** | Consistent stage/production configurations |

**Important**: Analyze the entire PR, not just recent commits.

### Step 6: Terraform-Specific Checks

```bash
# Check formatting
terraform fmt -recursive -check

# Validate stage
cd stage && terraform init -backend=false && terraform validate && cd ..

# Validate production
cd production && terraform init -backend=false && terraform validate && cd ..
```

### Step 7: Determine Review Outcome

Based on analysis, determine:
- **Grade**: A+, A, A-, B+, B, B-, C+, C, etc.
- **Recommendation**: APPROVE or NEEDS_CHANGES
- **Issues Found**: List of specific problems (if any)

### Step 8: Post the Review

**For clean code (APPROVE):**

```bash
gh pr comment PR_NUMBER --body "$(cat <<'EOF'
## Terraform Infrastructure Review - [Brief Description]

**AUTO-GENERATED REVIEW by USERNAME's Claude Code - CURRENT_TIME**

---

### Overview

[1-2 sentence summary of what this PR accomplishes]

**Commits Reviewed**: [X commits from first_commit to latest_commit]

### Changes Summary

1. [Major change 1]
2. [Major change 2]
3. [Major change 3]

### Terraform Analysis

#### Module Changes
[Analysis of module modifications with specific observations]

#### Environment Configuration
[Analysis of stage/production changes]

#### Resource Review
| Resource | Action | Notes |
|----------|--------|-------|
| [resource_type.name] | [create/modify/destroy] | [observations] |

### Quality Assessment

| Criteria | Status |
|----------|--------|
| Terraform Formatting | [Passed/Issues] |
| Variable Definitions | [Assessment] |
| Output Definitions | [Assessment] |
| Tagging Consistency | [Assessment] |
| Security Configuration | [Assessment] |
| Environment Parity | [Assessment] |

### Security Review

- [ ] IAM permissions follow least privilege
- [ ] Security groups properly restricted
- [ ] Sensitive values not hardcoded
- [ ] Encryption configured where applicable

### Verdict

**Grade: [GRADE]**

**RECOMMENDATION: APPROVE**

[Brief closing statement]

---
*Reviewed by USERNAME's Claude Code - CURRENT_TIME*
EOF
)"
```

**For code needing changes (NEEDS_CHANGES):**

```bash
gh pr comment PR_NUMBER --body "$(cat <<'EOF'
## Terraform Infrastructure Review - [Brief Description]

**AUTO-GENERATED REVIEW by USERNAME's Claude Code - CURRENT_TIME**

---

### Overview

[1-2 sentence summary of what this PR accomplishes]

**Commits Reviewed**: [X commits from first_commit to latest_commit]

### Issues Found

#### Issue 1: [Title]
**Location**: `file.tf:line`
**Problem**: [Description of the Terraform issue]
**Suggestion**: [How to fix - specific Terraform code if helpful]

#### Issue 2: [Title]
**Location**: `file.tf:line`
**Problem**: [Description]
**Suggestion**: [How to fix]

### Terraform Validation Results

```
[Include any terraform validate errors if applicable]
```

### What's Working Well

- [Positive aspect 1]
- [Positive aspect 2]

### Verdict

**Grade: [GRADE]**

**RECOMMENDATION: NEEDS_CHANGES**

Please address the issues above and request a re-review.

---
*Reviewed by USERNAME's Claude Code - CURRENT_TIME*
EOF
)"
```

### Step 9: Verify Review Posted

```bash
gh pr view PR_NUMBER --comments | head -50
```

## Re-Review Workflow

When the user runs this command again on the same PR:

1. **Step 3 will find and delete** the previous AI-generated review
2. **Fresh analysis** of the current state of ALL changes
3. **New review posted** reflecting the complete, updated PR

This ensures:
- Only ONE AI review exists at any time
- The review always reflects the complete PR state
- No clutter from multiple review comments

## Grading Scale

| Grade | Criteria |
|-------|----------|
| **A+** | Exceptional - clean, well-structured Terraform with best practices |
| **A** | Excellent - meets all standards, proper module design |
| **A-** | Very Good - minor improvements possible |
| **B+** | Good - some issues but functional |
| **B** | Acceptable - multiple issues to address |
| **C+** | Needs Work - significant changes required |

## Terraform Review Checklist

### Module Design
- [ ] Variables have descriptions and appropriate types
- [ ] Outputs are useful and documented
- [ ] Resources follow naming conventions
- [ ] Tags are consistent with project standards

### Security
- [ ] No hardcoded secrets or credentials
- [ ] Security groups follow least-privilege
- [ ] IAM roles/policies are minimal
- [ ] Encryption is enabled where applicable

### Best Practices
- [ ] terraform fmt passes
- [ ] terraform validate passes
- [ ] No deprecated syntax or providers
- [ ] Resources have proper dependencies

### Environment Consistency
- [ ] Stage and production configurations are consistent
- [ ] Variables match between environments
- [ ] Only intentional differences exist

## Error Handling

### Checks Not Ready
```
All checks must pass before reviewing.
Current status: [STATUS]
Action: Wait for checks or fix failures first.
```

### Cannot Delete Old Review
If the API delete fails, manually delete via GitHub UI or proceed with adding a new comment.

### PR Not Found
```bash
gh auth status  # Verify authentication
gh pr view PR_NUMBER  # Check PR exists
```

## Notes

- **Complete Review**: Always review the entire PR diff, not just latest commits
- **One Review**: Delete old AI reviews before posting new ones
- **Professional Tone**: Constructive, specific, actionable feedback
- **Terraform Focus**: Emphasize infrastructure-specific concerns
- **Replace Pattern**: The signature "AUTO-GENERATED REVIEW by" identifies AI reviews

## Instructions for Claude

1. **ALWAYS** verify checks are passing before reviewing
2. **ALWAYS** check for and delete existing AI reviews
3. **ANALYZE** all Terraform changes completely
4. **RUN** terraform fmt and validate as part of review
5. **FOCUS** on Terraform-specific concerns
6. **PROVIDE** specific, actionable feedback with file:line references
7. **USE** the appropriate template based on APPROVE/NEEDS_CHANGES
8. **VERIFY** the review was posted successfully
