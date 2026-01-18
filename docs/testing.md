# Testing Superpowers-Codex Skills

> **Note:** Legacy tests for `subagent-driven-development` and `writing-plans` were removed.
> These skills have been replaced by the Codex Hybrid workflow.

## Active Workflow Components

The Codex Hybrid workflow consists of:
- `codex-planning` - Delegated planning via Codex
- `chunked-plan-executor` - Multi-chunk execution with review gates
- `codex-review-loop` - Iterative code review via Codex

---

## Test Scenarios

### 1. codex-integration.sh

**Bash syntax validation:**
```bash
bash -n lib/codex-integration.sh
# Expected: No errors
```

**Function availability:**
```bash
source lib/codex-integration.sh
type codex_is_available
type codex_start_planning
type codex_start_review
type codex_start_plan_validation
type codex_wait_for_job
type codex_get_output
type codex_kill_job
type codex_run_planning
type codex_run_review
type codex_run_plan_validation
# Expected: All functions defined
```

**Trap setup/restore:**
```bash
source lib/codex-integration.sh
# Verify trap storage variables exist
[[ -v CODEX__PREV_EXIT_TRAP ]] && echo "OK"
[[ -v CODEX__PREV_INT_TRAP ]] && echo "OK"
[[ -v CODEX__PREV_TERM_TRAP ]] && echo "OK"
```

### 2. Codex Planning Output Parsing

**Test: Plan + analysis separator:**
```
Given: Codex output with "---CHUNKED-ANALYSIS---" separator
When: Parsing output
Then: Plan and analysis are correctly split into two files
```

**Test: Missing separator handling:**
```
Given: Codex output without separator
When: Parsing output
Then: Error reported, no files created
```

### 3. Plan Validation

**Test: Validation pass:**
```
Given: Valid plan with all required sections
When: codex_run_plan_validation is called
Then: Returns validation output, job is killed
```

**Test: Validation timeout:**
```
Given: Codex job that doesn't complete
When: Timeout exceeded
Then: Returns "timeout", job is killed, error message shown
```

### 4. Review Loop Iteration

**Test: PASS on first iteration:**
```
Given: Clean code changes
When: codex-review-loop runs
Then: Returns "PASS", no fix iterations
```

**Test: NEEDS_FIXES iteration:**
```
Given: Code with issues
When: Review returns NEEDS_FIXES
Then: Issues parsed, fixes applied, re-review triggered
```

**Test: Max iterations escalation:**
```
Given: Code that fails review 3 times
When: Third iteration fails
Then: Escalation message shown, human review requested
```

### 5. Chunked Plan Executor

**Test: Missing chunked-analysis.md:**
```
Given: Plan file exists but .chunked-analysis.md missing
When: chunked-plan-executor invoked
Then: Error shown, user prompted to run codex-planning
```

**Test: Dependency ordering:**
```
Given: Plan with chunks A→B→C (B depends on A, C depends on B)
When: Executing
Then: Chunks run in order A, B, C
```

**Test: HANDOFF.md recovery:**
```
Given: HANDOFF.md shows chunk-02 IN_PROGRESS
When: Executor resumes after context loss
Then: Chunk-02 is retried or marked for review
```

### 6. Session Start Hook

**Test: Codex available:**
```bash
# With codex-agent installed and healthy
./hooks/session-start.sh
# Expected: JSON with "Status: available"
```

**Test: Codex binary missing:**
```bash
# With codex-agent not installed
CODEX_AGENT_PATH=/nonexistent ./hooks/session-start.sh
# Expected: JSON with "Status: unavailable (binary not found..."
```

**Test: Codex health check fails:**
```bash
# With codex-agent installed but unhealthy
# Expected: JSON with "Status: unavailable (health check failed..."
```

---

## Running Tests

### Manual Integration Test

```bash
# 1. Verify bash syntax
bash -n lib/codex-integration.sh

# 2. Source and check functions
source lib/codex-integration.sh
codex_is_available

# 3. Test hook output
./hooks/session-start.sh | jq .

# 4. In Claude Code, invoke skills and verify behavior:
#    - /superpowers-codex:codex-planning
#    - /superpowers-codex:codex-review-loop
```

### File Filter Verification

Verify review includes all expected file types:
```bash
# In codex-integration.sh codex_start_review function:
# Should include: *.py *.js *.jsx *.ts *.tsx *.html *.css
grep -n '\.tsx' lib/codex-integration.sh
# Expected: Line with -f "*.tsx" filter
```

---

## Coverage Checklist

| Component | Tested |
|-----------|--------|
| codex-integration.sh syntax | ☐ |
| codex_is_available | ☐ |
| codex_start_planning | ☐ |
| codex_start_review | ☐ |
| codex_start_plan_validation | ☐ |
| codex_wait_for_job (timeout) | ☐ |
| codex_wait_for_job (completed) | ☐ |
| codex_wait_for_job (failed) | ☐ |
| codex_get_output | ☐ |
| codex_kill_job | ☐ |
| Trap setup/restore | ☐ |
| session-start.sh output | ☐ |
| Plan+analysis parsing | ☐ |
| Review loop PASS | ☐ |
| Review loop NEEDS_FIXES | ☐ |
| Review loop escalation | ☐ |
| Chunked executor recovery | ☐ |
