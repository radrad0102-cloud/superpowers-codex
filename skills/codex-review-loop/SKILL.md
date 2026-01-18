---
name: codex-review-loop
description: Automatic code review loop using Codex (gpt-5.2-codex). Reviews code, requests fixes, re-reviews until PASS or max iterations reached.
---

# Codex Review Loop

## Overview

Automatic code review cycle using Codex (gpt-5.2-codex) for cost efficiency. Reviews recent changes, identifies issues, Claude Opus fixes them, then re-reviews until PASS or escalates after max iterations.

**Cost Savings:** ~85% cheaper than Claude Opus for code reviews.

**Announce at start:** "I'm using the codex-review-loop skill to review the code with Codex."

**When to Use:**
- After completing implementation
- After each chunk in chunked execution
- When requesting code review
- Before merging/PR creation
- As part of CI/CD validation

**When NOT to Use:**
- For architecture discussions (use Claude directly)
- When Codex is unavailable (fallback to Claude senior-code-reviewer)
- For exploratory code analysis

## The Process

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         CODEX REVIEW LOOP                                │
└─────────────────────────────────────────────────────────────────────────┘

    Code Changes
         │
         ▼
┌─────────────────────┐
│  1. START REVIEW    │  codex_start_review()
│  Submit to Codex    │  - Recent git diff
│  (iteration 1/3)    │  - Review prompt
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  2. WAIT & GET      │  codex_wait_for_job()
│  Poll until done    │  codex_get_output()
│  (timeout: 180s)    │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  3. PARSE VERDICT   │  Look for:
│                     │  - "PASS" → Done!
│                     │  - "NEEDS_FIXES" → Continue
└──────────┬──────────┘
           │
           ├──── PASS ────────────────────────────┐
           │                                       │
           ▼                                       ▼
┌─────────────────────┐                  ┌────────────────┐
│  4. CLAUDE FIXES    │                  │  REVIEW PASSED │
│  Opus implements    │                  │  Code is ready │
│  Codex suggestions  │                  └────────────────┘
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  5. INCREMENT &     │  iteration++
│  CHECK LIMIT        │  if iteration > 3 → ESCALATE
└──────────┬──────────┘
           │
           ├──── iteration <= 3 ──── (loop back to step 1)
           │
           ▼
┌─────────────────────────────┐
│  6. ESCALATE TO HUMAN       │
│  Max iterations reached     │
│  Request manual review      │
└─────────────────────────────┘
```

## Review Prompt Template

Send this prompt to Codex for code review:

```
Review the recent code changes for quality, correctness, and best practices.

## Review Criteria
1. **Correctness**: Logic errors, edge cases, potential bugs
2. **Security**: Vulnerabilities, injection risks, auth issues
3. **Performance**: N+1 queries, unnecessary computations, memory leaks
4. **Code Style**: Consistency, naming, readability
5. **Architecture**: SOLID principles, separation of concerns
6. **Error Handling**: Missing try/catch, unhandled promises
7. **Testing**: Adequate coverage, missing test cases

## Changes to Review
{git_diff_or_file_changes}

## Output Format

Respond with ONE of these verdicts:

### PASS
All checks passed. Code is ready for merge.

### NEEDS_FIXES
Issues found that must be addressed:

#### Critical (must fix)
- [Issue 1]: file.py:42 - Description
- [Issue 2]: file.js:15 - Description

#### Warnings (should fix)
- [Warning 1]: file.py:100 - Description

#### Suggestions (optional)
- [Suggestion 1]: Consider...

---
VERDICT: [PASS or NEEDS_FIXES]
```

**Hard requirement:** The **final line** must be exactly:

```
VERDICT: PASS
```

or

```
VERDICT: NEEDS_FIXES
```

If uncertain, choose **NEEDS_FIXES** and list the missing info or risks.
```

## Iteration Logic

```python
MAX_ITERATIONS = 3

iteration = 1
while iteration <= MAX_ITERATIONS:
    # Run Codex review
    review_result = codex_run_review(prompt)

    # Parse verdict
    if "VERDICT: PASS" in review_result:
        return "PASS - Code review complete"

    if "VERDICT: NEEDS_FIXES" in review_result:
        # Extract issues
        issues = parse_issues(review_result)

        # Claude Opus fixes the issues
        fix_issues(issues)

        iteration += 1
        continue

    # Ambiguous result - treat as needs manual review
    break

# Max iterations exceeded
return "ESCALATE - Max iterations (3) reached, needs human review"
```

## Commands

```bash
# Source the integration library
source ~/.claude/plugins/local/superpowers-codex/lib/codex-integration.sh

# Check if Codex is available (fallback to Claude if not)
if ! codex_is_available >/dev/null; then
    echo "Codex unavailable - falling back to Claude senior-code-reviewer"
    # Invoke Skill tool with senior-code-reviewer
    exit 0
fi

# Get changes to review
GIT_DIFF=$(git diff HEAD~1 --no-color 2>/dev/null || git diff --cached --no-color)

# Start review job
REVIEW_PROMPT="Review the following code changes for quality and correctness.
You MUST end with a single final line: VERDICT: PASS or VERDICT: NEEDS_FIXES.
If uncertain, choose NEEDS_FIXES and list missing info/risks.

$GIT_DIFF

Output format: VERDICT: PASS or VERDICT: NEEDS_FIXES with issue list"

JOB_ID=$(codex_start_review "$REVIEW_PROMPT" "$(pwd)")

if [[ -z "$JOB_ID" ]]; then
    echo "ERROR: Failed to start review job"
    exit 1
fi

echo "Review job started: $JOB_ID"

# Wait for completion
WAIT_RESULT=$(codex_wait_for_job "$JOB_ID" 180)

if [[ "$WAIT_RESULT" == "timeout" ]]; then
    codex_kill_job "$JOB_ID"
    echo "ERROR: Review timed out"
    exit 1
fi

# Get and display output
REVIEW_OUTPUT=$(codex_get_output "$JOB_ID")
echo "$REVIEW_OUTPUT"

# CLEANUP: Kill job to free resources
codex_kill_job "$JOB_ID"

# Parse verdict
if echo "$REVIEW_OUTPUT" | grep -q "VERDICT: PASS"; then
    echo ""
    echo "=========================================="
    echo "REVIEW RESULT: PASS"
    echo "=========================================="
elif echo "$REVIEW_OUTPUT" | grep -q "VERDICT: NEEDS_FIXES"; then
    echo ""
    echo "=========================================="
    echo "REVIEW RESULT: NEEDS_FIXES"
    echo "Issues to address above ^"
    echo "=========================================="
else
    echo ""
    echo "=========================================="
    echo "REVIEW RESULT: UNCLEAR - Manual review needed"
    echo "=========================================="
fi
```

## Output Format

The review loop produces one of these outcomes:

| Outcome | Meaning | Action |
|---------|---------|--------|
| **PASS** | All checks passed, code is ready | Proceed with merge/PR |
| **NEEDS_FIXES** | Issues found, list provided | Claude fixes, re-review |
| **ESCALATE** | Max 3 iterations reached | Request human review |
| **ERROR** | Codex unavailable or timeout | Fallback to Claude review |

## Escalation Protocol

After 3 failed review iterations:

```
┌─────────────────────────────────────────────────────────────────┐
│  ESCALATION: Code Review Loop Exceeded Max Iterations           │
├─────────────────────────────────────────────────────────────────┤
│  Iterations completed: 3                                        │
│  Last issues:                                                   │
│  - [List of unresolved issues from last review]                 │
│                                                                 │
│  Recommended actions:                                           │
│  1. Manual review by human developer                            │
│  2. Break down changes into smaller PRs                         │
│  3. Pair programming session to resolve complex issues          │
└─────────────────────────────────────────────────────────────────┘
```

## Fallback Behavior

If Codex is unavailable:

```
Codex unavailable - using fallback review process:
1. Invoke senior-code-reviewer skill (Claude-based)
2. Continue with standard review workflow
```

## Integration

This skill integrates with:

| Skill | Integration Point |
|-------|-------------------|
| `chunked-plan-executor` | Auto-review after each chunk completes |
| `requesting-code-review` | Default handler for review requests |
| `finishing-a-development-branch` | Pre-merge validation |
| `verification-before-completion` | Quality gate before claiming done |
| `senior-code-reviewer` | Fallback when Codex unavailable |

## Usage Examples

### After Implementation

```
/superpowers-codex:codex-review-loop

(Automatically reviews recent changes)
```

### Manual Invocation

```bash
# In Claude conversation:
"Review my recent changes using Codex"

# Claude will:
# 1. Invoke this skill
# 2. Run review loop
# 3. Fix any NEEDS_FIXES issues
# 4. Re-review until PASS or escalate
```

### In Chunked Execution

The `chunked-plan-executor` automatically invokes this skill after each chunk:

```
chunk-01 complete → codex-review-loop → PASS → chunk-02
                                      → NEEDS_FIXES → fix → re-review
                                      → ESCALATE → pause for human
```

## Cost Analysis

| Review Type | Model | Cost (approx) |
|-------------|-------|---------------|
| Codex Review | gpt-5.2-codex | ~$0.02/review |
| Claude Review | claude-opus-4 | ~$0.15/review |
| **Savings** | | **~85%** |

For a typical feature with 3-5 review iterations:
- Codex: ~$0.10 total
- Claude: ~$0.75 total
