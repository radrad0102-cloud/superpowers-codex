---
name: chunked-plan-executor
description: Execute implementation plans with 2+ chunks. Fresh subagent per chunk, review gates, dependency-aware ordering. Requires .chunked-analysis.md from codex-planning.
version: "4.0"
---

# Chunked Plan Executor

Execute plans without context pollution. Each chunk gets a fresh subagent, reviewed before proceeding.

> **Version 4.0** - Expects pre-analyzed plan from codex-planning. No separate analysis phase - straight to execution.

**Key Principles:**
- **Pre-analyzed by Codex** — expects `.chunked-analysis.md` from codex-planning
- **Sequential execution** — one chunk at a time, dependency-ordered
- **Fresh context per chunk** — prevents pollution, enables focused work
- **Review gates** — spec + quality review after each chunk
- **Recovery-safe** — HANDOFF.md enables resume after context loss

## Prerequisites

**REQUIRED:** This skill expects TWO files from `codex-planning`:
- `docs/plans/YYYY-MM-DD-<feature>.md` — the implementation plan
- `docs/plans/YYYY-MM-DD-<feature>.chunked-analysis.md` — pre-analyzed chunks

If these files don't exist, invoke `codex-planning` first.

## When to Use

- Plan has **2+ chunks** (from codex-planning analysis)
- Tasks have dependencies requiring ordered execution
- Need isolation between implementation phases
- Want automated review gates

## When NOT to Use

- **1 chunk** — execute directly without this skill
- Pure research/exploration tasks
- Plans with no clear task boundaries

---

## Workflow

**Analysis already done by codex-planning. This skill just executes.**

```
┌─────────────────────────────────────────────────────────────┐
│  STEP 1: LOAD ANALYSIS                                      │
│                                                             │
│  1. Read .chunked-analysis.md (from codex-planning)         │
│  2. Verify user has approved (status check)                 │
│  3. Parse chunks, dependencies, execution order             │
└──────────┬──────────────────────────────────────────────────┘
           │
           ▼
┌─────────────────────────────────────────────────────────────┐
│  STEP 2: EXECUTE                                            │
│                                                             │
│  1. Create HANDOFF.md                                       │
│  2. Execute chunks sequentially                             │
│  3. Review after each chunk (Codex review-loop)             │
│  4. Handle failures with retry/escalation                   │
│  5. Final review + finish-branch                            │
└─────────────────────────────────────────────────────────────┘
```

### Expected Analysis File Format

The `.chunked-analysis.md` file from codex-planning should contain:

```markdown
# Chunked Execution Analysis

**Source Plan:** docs/plans/2026-01-18-my-feature.md
**Generated:** 2026-01-18T14:30:00Z
**Status:** PENDING_APPROVAL

---

## Parsed Chunks

### chunk-01: [Name]
**Skill:** backend-engineer
**Complexity:** MODERATE
**Dependencies:** none
**Files:**
- creates: [list]
- modifies: [list]

**Acceptance Criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

---

## Execution Order

| Step | Chunk | Skill | Complexity | Depends On |
|------|-------|-------|------------|------------|
| 1 | chunk-01 | backend-engineer | MODERATE | - |
| 2 | chunk-02 | backend-engineer | SIMPLE | chunk-01 |

---

## Review Strategy

| Chunk | Complexity | Review Type |
|-------|------------|-------------|
| chunk-01 | MODERATE | 2-stage (spec + quality) |
| chunk-02 | SIMPLE | single combined |
```

---

## Architecture

```
┌──────────────────────────────────────┐
│  .chunked-analysis.md                │
│  (from codex-planning)               │
└────────────────┬─────────────────────┘
                 │
        ┌────────▼─────────┐
        │  Load & Validate │
        │  - Parse chunks  │
        │  - Check approval│
        └────────┬─────────┘
                 │
        ┌────────▼─────────┐
        │  Create HANDOFF  │
        └────────┬─────────┘
                 │
      Sequential Execution Loop
                 │
      ┌──────────┼──────────┐
      ▼          ▼          ▼
 ┌────────┐ ┌────────┐ ┌────────┐
 │Chunk 1 │►│Chunk 2 │►│Chunk 3 │
 └───┬────┘ └───┬────┘ └───┬────┘
     │          │          │
 ┌───▼────┐ ┌───▼────┐ ┌───▼────┐
 │Review  │ │Review  │ │Review  │
 │(Codex) │ │(Codex) │ │(Codex) │
 └───┬────┘ └───┬────┘ └───┬────┘
     │          │          │
     └──────────┼──────────┘
                │
        ┌───────▼────────┐
        │ Final Review   │
        │+ finish-branch │
        └────────────────┘
```

## Execution Setup

### Load Analysis from Codex

```python
# Read the pre-analyzed plan from codex-planning
analysis = read_file(f"{plan_path.stem}.chunked-analysis.md")

# Parse chunks from analysis
chunks = parse_chunks_from_analysis(analysis)

# Verify structure
if not chunks:
    error("No chunks found in analysis. Re-run codex-planning.")
    return
```

### Model Selection per Role

| Role | Model | Rationale |
|------|-------|-----------|
| **Implementer** | `opus` | Full coding capability |
| **Reviewer** | Codex | Cost-efficient via codex-review-loop |
| **Judge** | `opus` | Critical continuation decisions |

### Create HANDOFF.md

**CRITICAL: HANDOFF.md is the SINGLE SOURCE OF TRUTH for recovery.**

Create at project root:

```markdown
# Chunked Execution Tracking

plan: [Plan Name]
plan_file: [path/to/plan.md]
analysis_file: [path/to/plan.chunked-analysis.md]
started: [ISO 8601]
last_updated: [ISO 8601]
status: IN_PROGRESS | COMPLETE | FAILED | PAUSED

## Execution State

current_step: [N]
total_steps: [M]
next_chunk: [chunk_id] | DONE
chunk_timeout_minutes: 20

## Plan Health

consecutive_failures: 0
total_escalations: 0
plan_drift_triggered: false

## Chunks

| # | ID | Name | Skill | Complexity | Status | Depends On | Commit | Retries |
|---|----|------|-------|------------|--------|------------|--------|---------|
| 1 | chunk-01 | Add normalization | backend-engineer | MODERATE | APPROVED | - | abc1234 | 0 |
| 2 | chunk-02 | Update OCR service | backend-engineer | SIMPLE | IN_PROGRESS | chunk-01 | - | 0 |
| 3 | chunk-03 | Frontend updates | frontend-dev | SIMPLE | PENDING | - | - | 0 |
| 4 | chunk-04 | Integration tests | general-purpose | COMPLEX | BLOCKED | chunk-02,03 | - | 0 |

### Status Legend
PENDING → IN_PROGRESS → REVIEW → APPROVED
                     ↘ FAILED (retry ≤3) → ESCALATED

## Dependency Graph

chunk-01 → chunk-02 → chunk-04
chunk-03 ───────────↗

## Current Chunk Context

**chunk-02** receives from dependencies:
- chunk-01: created `app/utils/normalize.py` with `normalize_invoice_number()`, `normalize_amount()`

## Escalations

[if any, with options: /fix-chunk, /skip-chunk, /retry-chunk]

## Commands

test: [discovered or from CLAUDE.md]
lint: [discovered or from CLAUDE.md]

## Recovery

If context lost or session resumed:
1. Read this file for current state
2. `git log --oneline --grep="chunk("` to verify commits
3. Resume from next_chunk
```

**Update HANDOFF.md IMMEDIATELY after:**
- Dispatching a chunk (status → IN_PROGRESS)
- Chunk completes (status → REVIEW or FAILED)
- Review completes (status → APPROVED or back to IN_PROGRESS)
- Any state change
- **Plan Health updates:** reset `consecutive_failures` on APPROVED, increment on FAILED/ESCALATED

### Execute Chunks Sequentially

For each chunk in execution order:

```python
for chunk in ordered_chunks:
    # 1. Check dependencies
    if not all_deps_approved(chunk):
        chunk.status = "BLOCKED"
        continue

    # 2. Update HANDOFF.md
    chunk.status = "IN_PROGRESS"
    update_handoff()

    # 3. Dispatch implementer
    result = dispatch_implementer(chunk)

    # 4. Handle result
    if result.status == "COMPLETE":
        chunk.status = "REVIEW"
        update_handoff()

        # Run reviews (strategy based on complexity)
        if chunk.complexity == "SIMPLE":
            # Single combined review for simple chunks
            review_result = dispatch_combined_review(chunk, result)
            if review_result.verdict == "REJECTED":
                handle_rejection(chunk, review_result)
                continue
        else:
            # 2-stage review for MODERATE/COMPLEX chunks
            spec_result = dispatch_spec_review(chunk, result)
            if spec_result.verdict == "REJECTED":
                handle_rejection(chunk, spec_result)
                continue

            quality_result = dispatch_quality_review(chunk, result)
            if quality_result.verdict == "REJECTED":
                handle_rejection(chunk, quality_result)
                continue

        # Review(s) passed
        chunk.status = "APPROVED"
        update_handoff()

    elif result.status == "BLOCKED":
        chunk.status = "BLOCKED"
        update_handoff()
        # Will retry when blocker completes

    elif result.status == "FAILED":
        chunk.retries += 1
        if chunk.retries >= 3:
            escalate(chunk)
        else:
            chunk.status = "PENDING"  # Will retry
        update_handoff()
```

#### Dispatch Implementer

Use Task tool with filled implementer template:

```python
# Detect skill and flags
skill_info = detect_skill_for_chunk(chunk)

# Fill template from implementer-prompt.md
prompt = fill_implementer_template(
    chunk=chunk,
    skill=skill_info["skill"],
    is_frontend=skill_info["is_frontend"],
    is_backend=skill_info["is_backend"],
    is_db=skill_info["is_db"],
    dependencies=get_dependency_context(chunk),
    test_command=discovered_test_command,
    lint_command=discovered_lint_command
)

# Dispatch with optimal model
Task(
    subagent_type="general-purpose",
    model="opus",  # Full capability for implementation
    prompt=prompt
)
```

#### Dispatch Reviews (Conditional Strategy)

Review strategy depends on chunk complexity:

| Complexity | Review Type | Subagent Calls |
|------------|-------------|----------------|
| **SIMPLE** | Single combined review | 1 (haiku) |
| **MODERATE** | 2-stage (spec → quality) | 2 (haiku + sonnet) |
| **COMPLEX** | 2-stage (spec → quality) | 2 (haiku + sonnet) |

---

**For SIMPLE chunks: Combined Review**

```python
Task(
    subagent_type="general-purpose",
    model="haiku",  # Fast, focused validation
    prompt=fill_combined_reviewer_template(chunk, implementer_result)
)
```

Checks (merged spec + quality):
- Acceptance criteria met
- No scope creep
- Basic code quality (no security issues, tests present)
- CLAUDE.md compliance

**Why:** Simple chunks (≤2 files, ≤2 criteria) don't need separate spec/quality reviews. Single pass is sufficient and faster.

---

**For MODERATE/COMPLEX chunks: 2-Stage Review**

**Stage 1: Spec Compliance Review**
```python
Task(
    subagent_type="general-purpose",
    model="haiku",  # Fast validation
    prompt=fill_spec_reviewer_template(chunk, implementer_result)
)
```

Checks:
- All acceptance criteria met
- Implementation matches plan intent
- No scope creep
- CLAUDE.md compliance

**If Stage 1 REJECTED → skip Stage 2, go to fix loop**

**Stage 2: Code Quality Review** (only if Stage 1 passed)
```python
Task(
    subagent_type="general-purpose",
    model="sonnet",  # Balance of speed and depth
    prompt=fill_quality_reviewer_template(chunk, implementer_result)
)
```

Checks:
- Code quality standards
- Test coverage
- Security considerations
- Scope verification (files match expected)

#### Review Loop

**SIMPLE chunks (single review):**
```
Implementer completes
        │
        ▼
Combined Review (haiku)
        │
   ┌────┴────┐
   │         │
 PASS      FAIL
   │         │
   ▼         ▼
 DONE    Fix & Retry
           (max 3)
             │
             └──► Escalate if stuck
```

**MODERATE/COMPLEX chunks (2-stage):**
```
Implementer completes
        │
        ▼
   Spec Review (haiku)
        │
   ┌────┴────┐
   │         │
 PASS      FAIL
   │         │
   ▼         ▼
Quality   Fix & Retry
Review    (max 3)
(sonnet)     │
   │         │
┌──┴──┐      │
│     │      │
PASS FAIL    │
│     │      │
▼     ▼      │
DONE  Fix ───┘
      │
      └──► Escalate if stuck
```

**Max iterations:** 3 per chunk. After 3 failures (or 2 + Judge escalation), escalate to human.

### Handle Failures

#### Retry Logic with Judge Agent

After 2 failed attempts, invoke Judge Agent to decide next action:

```python
def handle_rejection(chunk, review_result):
    chunk.retries += 1
    chunk.retry_history.append({
        "attempt": chunk.retries,
        "result": review_result.verdict,
        "rejection_reason": review_result.summary,
        "required_fixes": review_result.required_fixes
    })

    if chunk.retries == 2:
        # Invoke Judge Agent for objective assessment
        judge_result = dispatch_judge(chunk)

        if judge_result.recommendation == "FRESH_START":
            # Reset with new approach
            chunk.status = "PENDING"
            chunk.approach = judge_result.alternative_approach
            chunk.retries = 0  # Fresh start = reset counter
            update_handoff()
            return

        elif judge_result.recommendation == "ESCALATE":
            escalate(chunk, judge_result)
            return

        # else: CONTINUE - proceed with normal retry

    elif chunk.retries >= 3:
        escalate(chunk, review_result)
        return

    # Re-dispatch implementer with fix instructions
    chunk.status = "IN_PROGRESS"
    chunk.fix_instructions = review_result.required_fixes
    update_handoff()
```

#### Dispatch Judge Agent

```python
Task(
    subagent_type="general-purpose",
    model="opus",  # Critical decision needs best reasoning
    prompt=fill_judge_template(
        chunk=chunk,
        retry_history=chunk.retry_history
    )
)
```

**Judge recommendations:**
- `CONTINUE` — One more retry with current approach
- `FRESH_START` — Reset chunk with alternative approach (retries = 0)
- `ESCALATE` — Human intervention needed

#### Escalation

When chunk exceeds 3 retries OR Judge recommends ESCALATE:

```markdown
## ESCALATION REQUIRED

**Chunk:** chunk-05 - Broken feature
**Reason:** Code quality review failed 3 times
**Retry History:**
  - Attempt 1: Missing acceptance criterion 2
  - Attempt 2: Wrong function signature
  - Attempt 3: Security vulnerability

**Impact:**
  - Dependent chunks blocked: chunk-06, chunk-07

**Human Options:**
  1. `/fix-chunk chunk-05` - Manually fix and mark complete
  2. `/skip-chunk chunk-05` - Skip chunk (blocks dependents)
  3. `/retry-chunk chunk-05` - Give 3 more attempts
  4. `/abort-plan` - Stop execution, keep completed work

Awaiting human decision...
```

#### Plan-Level Drift Detection

**Problem:** Individual chunk failures are handled, but systemic plan issues may go undetected. If the overall plan direction is wrong (not just individual chunks), the executor keeps retrying without surfacing the root cause.

**Solution:** Track consecutive failures and escalations at the plan level. Trigger plan re-evaluation when thresholds exceeded.

**Triggers for Plan Re-evaluation:**
- **3+ consecutive chunk failures** (regardless of which chunks)
- **2 ESCALATE recommendations** from Judge (across entire plan)

**Tracking in HANDOFF.md:**
```markdown
## Plan Health

consecutive_failures: 0
total_escalations: 0
plan_drift_triggered: false
```

**Detection Logic:**
```python
def check_plan_drift(handoff):
    if handoff.consecutive_failures >= 3:
        return trigger_plan_reevaluation("3+ consecutive failures")

    if handoff.total_escalations >= 2:
        return trigger_plan_reevaluation("2+ escalations")

    return None

def on_chunk_complete(chunk, status):
    if status == "APPROVED":
        handoff.consecutive_failures = 0  # Reset on success
    elif status in ["FAILED", "ESCALATED"]:
        handoff.consecutive_failures += 1
        if status == "ESCALATED":
            handoff.total_escalations += 1

    drift = check_plan_drift(handoff)
    if drift:
        pause_execution_and_report(drift)
```

**Plan Re-evaluation Prompt:**
```markdown
## ⚠️ PLAN DRIFT DETECTED

**Trigger:** [3+ consecutive failures | 2+ escalations]
**Failed chunks:** chunk-03, chunk-04, chunk-05

This pattern suggests a systemic issue with the plan, not just individual chunk problems.

**Possible causes:**
- Plan assumptions don't match codebase reality
- Missing prerequisite work not captured in plan
- Dependencies between chunks incorrectly identified
- Scope too ambitious for current state

**Options:**
1. `/analyze-drift` - Let me investigate common failure patterns
2. `/revise-plan` - Pause and revise the plan with new understanding
3. `/continue-anyway` - Override and continue (reset drift counters)
4. `/abort-plan` - Stop execution, keep completed work

Awaiting decision...
```

**Why this matters:** The Judge Agent evaluates individual chunks but lacks visibility into plan-wide patterns. Plan-level drift detection catches systemic issues early, before wasting more subagent calls on a fundamentally flawed approach.

### Final Review & Completion

After all chunks complete:

1. Update HANDOFF.md with final status
2. Run full test suite
3. Create summary of all changes
4. Invoke `finishing-a-development-branch` skill for merge/PR
5. Delete HANDOFF.md on success

---

## Commands

### /fix-chunk \<chunk-id\>

Manually fix an escalated chunk.

```
/fix-chunk chunk-05

→ Opens chunk-05 context
→ You implement the fix manually
→ Commit with: git commit -m "chunk(chunk-05): [description] (manual fix)"
→ Mark chunk as APPROVED in HANDOFF.md
→ Unblock dependent chunks
```

### /skip-chunk \<chunk-id\>

Skip a chunk entirely. Dependent chunks become BLOCKED_BY_SKIP.

```
/skip-chunk chunk-05

→ Mark chunk-05 as SKIPPED in HANDOFF.md
→ Dependent chunks blocked (not auto-unblocked)
→ Continue with independent chunks
```

### /retry-chunk \<chunk-id\>

Give an escalated chunk 3 more retry attempts.

```
/retry-chunk chunk-05

→ Reset retry counter to 0
→ Change status from ESCALATED → PENDING
→ Will be picked up in next iteration
```

### /abort-plan

Stop execution entirely. Completed work is preserved.

```
/abort-plan

→ Mark plan status as ABORTED
→ All PENDING/IN_PROGRESS chunks → ABORTED
→ Completed chunks and commits preserved
```

### /analyze-drift

Investigate common failure patterns when plan drift detected.

```
/analyze-drift

→ Review retry_history of all failed chunks
→ Identify common patterns (same files, same errors, same criteria)
→ Check if plan assumptions match codebase reality
→ Report findings and suggest plan revisions
```

### /revise-plan

Pause execution and revise the plan based on learnings.

```
/revise-plan

→ Mark plan status as PAUSED
→ Keep all completed work
→ Open plan file for editing
→ After revision: re-run planner analysis
→ User approves revised chunks
→ Resume from first affected chunk
```

### /continue-anyway

Override drift detection and continue execution.

```
/continue-anyway

→ Reset consecutive_failures to 0
→ Reset plan_drift_triggered to false
→ Continue from next pending chunk
→ (Use sparingly - drift usually signals real problems)
```

---

## Timeout

`chunk_timeout_minutes: 20` — if chunk exceeds this, mark as TIMEOUT and treat as FAILED.

```python
chunk_start = now()
result = dispatch_implementer(chunk)

if (now() - chunk_start) > 20 * 60:
    chunk.status = "TIMEOUT"
    chunk.retries += 1
    # Treat as FAILED, will retry or escalate
```

---

## Structured Output Format

All subagents MUST output results in JSON for parsing.

**Implementer Output:**
```json
{
  "status": "COMPLETE" | "BLOCKED" | "FAILED",
  "chunk_id": "chunk-01",
  "commit_sha": "abc1234",
  "commit_message": "chunk(chunk-01): Add normalization functions",
  "files_changed": ["app/utils/normalize.py", "tests/unit/test_normalize.py"],
  "tests_added": ["test_normalize_invoice_number"],
  "blockers": null | "Description of blocker",
  "summary": "Implemented normalization functions with test coverage"
}
```

**Reviewer Output:**
```json
{
  "verdict": "APPROVED" | "REJECTED",
  "chunk_id": "chunk-01",
  "review_type": "spec" | "quality",
  "issues": [],
  "required_fixes": ["Fix X", "Add Y"] | null,
  "summary": "All acceptance criteria met"
}
```

**JSON Extraction Rules:**

1. Search for the **LAST** JSON code block in subagent output
2. Use regex: ` ```json\s*(\{[\s\S]*?\})\s*``` ` and take last match
3. Required keys for implementer: `status`, `chunk_id`
4. Required keys for reviewer: `verdict`, `chunk_id`
5. If multiple JSON blocks exist, only the last valid one is authoritative

**Fallback if no valid JSON:**
```bash
# Get commit info from git
commit_sha=$(git log -1 --format="%H" --grep="chunk({{chunk_id}})")
files_changed=$(git diff ${commit_sha}~1 ${commit_sha} --name-only)

# Construct minimal result
{
  "status": "COMPLETE",  # Assume complete if commit exists
  "chunk_id": "{{chunk_id}}",
  "commit_sha": "$commit_sha",
  "files_changed": ["$files_changed"],
  "summary": "Extracted from git (no JSON output)"
}
```

If no commit found AND no valid JSON → mark chunk as FAILED

---

## Recovery (Context Loss)

**Problem:** The coordinator may:
- Fill context mid-execution
- Be interrupted
- Get compacted context

**Solution:** HANDOFF.md is the SINGLE SOURCE OF TRUTH.

```
┌─────────────────────────────────────────────────────────────┐
│  COORDINATOR MUST BE STATELESS                              │
│                                                             │
│  • NEVER rely on memory for execution state                 │
│  • ALWAYS read HANDOFF.md before any action                 │
│  • ALWAYS update HANDOFF.md after any state change          │
│  • Treat each turn as if you just resumed                   │
└─────────────────────────────────────────────────────────────┘
```

### Recovery Procedure

1. **Read HANDOFF.md** — complete execution state
2. **Verify git state** — `git log --oneline --grep="chunk("` for completed chunks
3. **Reconcile** — if git shows commit but HANDOFF.md doesn't, update HANDOFF.md
4. **Resume** — continue from `next_chunk`

---

## Test/Lint Command Discovery

**Step 1: Check CLAUDE.md**
```bash
grep -E "(pytest|npm test|uv run)" CLAUDE.md
```

**Step 2: Check package files**
- Python: `pyproject.toml`, `setup.py` → `uv run pytest tests/ -v`
- Node: `package.json` scripts → `npm test`, `npm run lint`
- Makefile: `make test`, `make lint`

**Step 3: Defaults**
```yaml
Python: "uv run pytest tests/ -v", "uv run ruff check ."
Node: "npm test", "npm run lint"
```

---

## Plan Validation

Before execution, validate plan structure:

**Plan Validation Checklist:**
```
[ ] Plan has clear chunks/tasks (not just prose)
[ ] Each chunk has identifiable acceptance criteria
[ ] File paths are specific (not "some file in X")
[ ] No circular dependencies
[ ] No impossible requirements
```

**If plan is invalid:**

| Issue | Action |
|-------|--------|
| Missing chunks | STOP, ask user to restructure plan |
| Missing acceptance criteria | STOP, ask user to add "Done when:" for each chunk |
| Vague file references | ASK for clarification OR use codebase search |
| Circular dependencies | STOP, report circular dependency |
| Conflicting requirements | STOP, report conflict |

**Do NOT:**
- Guess missing information
- Proceed with partial plan
- Assume user intent

---

## Handling Plan Changes Mid-Execution

If user wants to modify the plan during execution:

**Option 1: Pause and Update (Recommended)**
1. Complete current chunk
2. Update HANDOFF.md with `status: PAUSED`
3. User modifies plan
4. Re-parse remaining chunks
5. Update execution order
6. Resume execution

**Option 2: Abort and Restart**
1. Complete current chunk
2. Mark plan as ABORTED in HANDOFF.md
3. Keep completed chunk commits
4. User creates new plan
5. Start fresh execution

**What NOT to do:**
- Interrupt running chunk
- Modify plan without syncing HANDOFF.md
- Lose track of completed work

---

## Rollback Mechanism

If execution fails catastrophically:

**Full rollback (entire plan):**
1. Find last stable commit from HANDOFF.md or `git log`
2. `git reset --hard <last_stable_commit>`
3. Update HANDOFF.md to mark all chunks as PENDING
4. Restart execution

**Partial rollback (single chunk):**
1. `git revert <chunk_commit>` to undo specific chunk
2. Mark chunk as PENDING in HANDOFF.md
3. Re-run chunk implementer
4. Continue reviews

---

## Chunk Size Guidance

**Goal:** Each chunk completable without filling subagent context.

```
CHUNK TOO BIG if ANY of these:
• >5 acceptance criteria
• >5 files to modify
• >500 words task description
• Multiple unrelated features
• Estimated >200 lines of code

→ SPLIT into sub-chunks
```

```
CHUNK TOO SMALL if ANY of these:
• <2 acceptance criteria
• Single-line change
• Only renaming/reformatting
• Would create >15 chunks for plan

→ MERGE with related chunk
```

---

## Prompt Templates

This skill uses these prompt templates (in same directory):
- `planner-prompt.md` — Template for Planner Agent (fresh context plan analysis)
- `implementer-prompt.md` — Template for implementer subagent
- `combined-reviewer-prompt.md` — Template for SIMPLE chunks (single combined review)
- `spec-reviewer-prompt.md` — Template for spec compliance review (MODERATE/COMPLEX)
- `code-quality-reviewer-prompt.md` — Template for code quality review (MODERATE/COMPLEX)
- `judge-prompt.md` — Template for Judge Agent (stuck chunk evaluation)

### Template Usage

**Filling templates is the coordinator's job.** Templates use `{{variable}}` syntax.

#### Variable Reference

| Variable | Source | Example |
|----------|--------|---------|
| `{{chunk_id}}` | Chunk definition | "chunk-02" |
| `{{chunk_name}}` | Chunk definition | "Add normalization" |
| `{{complexity}}` | Chunk complexity | "SIMPLE" / "MODERATE" / "COMPLEX" |
| `{{task_text}}` | Full task from plan | "Create normalize..." |
| `{{files.creates}}` | Chunk definition | ["app/utils/normalize.py"] |
| `{{files.modifies}}` | Chunk definition | ["app/services/ocr.py"] |
| `{{acceptance}}` | Chunk acceptance criteria | ["Function exists", "Tests pass"] |
| `{{context_files}}` | Related files to read | ["app/services/ocr.py"] |
| `{{test_command}}` | Discovered command | "uv run pytest tests/ -v" |
| `{{lint_command}}` | Discovered command | "uv run ruff check ." |
| `{{skill}}` | Detected skill name | "backend-engineer" |
| `{{is_frontend}}` | Boolean flag | true/false |
| `{{is_backend}}` | Boolean flag | true/false |
| `{{is_db}}` | Boolean flag | true/false |
| `{{has_dependencies}}` | Boolean | true if depends_on not empty |
| `{{dependencies}}` | Dependency info | [{chunk_id, commit_sha, files_created, key_additions}] |
| `{{files_changed}}` | From implementer JSON | ["file1.py", "file2.py"] |
| `{{commit_sha}}` | From implementer JSON | "abc1234" |
| `{{expected_creates}}` | From chunk definition | ["app/utils/normalize.py"] |
| `{{expected_modifies}}` | From chunk definition | ["app/services/ocr.py"] |
| `{{retry_count}}` | Chunk retry counter | 2 |
| `{{retry_history}}` | Array of past attempts | [{attempt, result, rejection_reason, required_fixes}] |

**Loop expansion:**
```
{{#each acceptance}}
- [ ] {{this}}
{{/each}}
```
Becomes:
```
- [ ] Function exists
- [ ] Tests pass
```

**Conditional blocks:**
```
{{#if has_dependencies}}
[content shown only if true]
{{/if}}
```

---

## Coordinator Reference

For sequential execution, the coordinator:

1. **Reads HANDOFF.md** at start of each turn (stateless operation)
2. **Dispatches one chunk** at a time
3. **Waits for completion** (synchronous)
4. **Runs reviews** sequentially (spec → quality)
5. **Updates HANDOFF.md** after each state change
6. **Handles failures** with retry/escalation logic
7. **Resumes from HANDOFF.md** if context lost

---

## Error Handling

| Scenario | Action |
|----------|--------|
| Implementer fails to complete | Log error, mark FAILED, retry up to 3x |
| Implementer returns BLOCKED | Record blocker, skip to next ready chunk |
| Review fails 3x | Escalate to human, pause dependent chunks |
| Test suite fails | Identify failing chunk, retry or escalate |
| Chunk timeout (20min) | Mark TIMEOUT, treat as FAILED |
| Coordinator crash | Use HANDOFF.md recovery procedure |

---

## Integration with Other Skills

| Step | Invokes |
|------|---------|
| Chunk implementation | `backend-engineer`, `frontend-dev`, `frontend-design`, `db-performance` via Skill tool |
| Frontend chunks | `ui-skills`, `react-best-practices` via Skill tool |
| Post-frontend | `ux-reviewer` for accessibility audit |
| Chunk review | `codex-review-loop` for cost-efficient review |
| Stuck chunk evaluation | Judge Agent (internal) |
| Completion | `finishing-a-development-branch` |

---

## When to Use This Skill

**Use `chunked-plan-executor` when:**
- Plan has **2+ chunks** (from codex-planning)
- Tasks have dependencies requiring ordered execution
- Need fresh context per chunk to avoid pollution
- Want automated review gates with Codex

**Execute directly (no executor) when:**
- Plan has **1 chunk** — just implement it
- Simple single-file changes

---

## Example Execution

Given a plan with chunks from codex-planning:
- chunk-01: "Create data models" (no deps)
- chunk-02: "Add API endpoints" (depends: chunk-01)
- chunk-03: "Frontend components" (no deps)
- chunk-04: "Integration tests" (depends: chunk-02, chunk-03)

Execution order:
1. chunk-01 (no deps) → implement → Codex review → APPROVED
2. chunk-03 (no deps) → implement → Codex review → APPROVED
3. chunk-02 (chunk-01 done) → implement → Codex review → APPROVED
4. chunk-04 (chunk-02, chunk-03 done) → implement → Codex review → APPROVED
5. Final: Full test suite, finish-branch

---

## Usage

```
Human: Execute the plan at docs/plans/my-feature-plan.md

Claude: [Reads .chunked-analysis.md from codex-planning]
        [Verifies chunks and execution order]
        [Creates HANDOFF.md]
        [Dispatches chunk-01 implementer...]
        [Codex reviews chunk-01...]
        [Continues with chunk-02...]
```
