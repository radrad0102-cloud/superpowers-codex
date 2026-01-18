---
name: codex-planning
description: Use Codex (gpt-5.2-codex) for cost-efficient implementation planning. Creates plan + chunked analysis in one call, ~85% cheaper than Claude Opus.
---

# Codex Planning

## Overview

Delegate implementation plan creation to Codex (gpt-5.2-codex) for cost efficiency. Codex creates BOTH the implementation plan AND the chunked execution analysis in a single call.

**Cost Savings:** ~85% cheaper than Claude Opus for planning tasks.

**Announce at start:** "Using codex-planning to create implementation plan via Codex."

**When to Use:**
- Well-defined requirements from brainstorming
- Standard feature implementations
- Migration/refactoring tasks
- When cost efficiency matters

**When NOT to Use:**
- Need interactive refinement
- Complex architectural decisions requiring discussion
- First exploration of unknown problem

## The Process

```
Requirements from brainstorming
           │
           ▼
┌─────────────────────────────┐
│  1. PREPARE PROMPT          │
│  - Task description         │
│  - Codebase context (--map) │
│  - Output format (unified)  │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  2. DISPATCH TO CODEX       │
│  codex-agent start "..."    │
│  -r high --map              │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  3. WAIT FOR COMPLETION     │
│  Poll status every 5s       │
│  Timeout: 5 minutes         │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  4. SAVE & PRESENT          │
│  - Save plan.md             │
│  - Save .chunked-analysis.md│
│  - Present to user          │
└─────────────────────────────┘
```

## Planning Prompt Template

Send this prompt to codex-agent:

```
Create a detailed implementation plan with chunked execution analysis for:

## Task
{task_description}

## Requirements
{requirements_from_brainstorming}

## Output Format

You MUST output TWO sections separated by "---CHUNKED-ANALYSIS---":

### SECTION 1: Implementation Plan

# [Feature Name] Implementation Plan

**Goal:** [One sentence]
**Architecture:** [2-3 sentences]
**Tech Stack:** [Key technologies]

---

### Chunks (in dependency order)

#### chunk-01: [Name]
**Files:**
- Create: `exact/path/file.py`
- Modify: `exact/path/existing.py`

**Changes:**
[What to implement - be specific with code patterns]

**Acceptance Criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

**Dependencies:** none

#### chunk-02: [Name]
...

---

### Risks
- [Potential issues]
- [Edge cases]

---CHUNKED-ANALYSIS---

### SECTION 2: Chunked Execution Analysis

# Chunked Execution Analysis

**Source Plan:** docs/plans/{date}-{feature}.md
**Generated:** {ISO 8601 timestamp}
**Status:** PENDING_APPROVAL

---

## Parsed Chunks

### chunk-01: [Name]
**Skill:** [backend-engineer | frontend-dev | frontend-design | db-performance | none]
**Complexity:** [SIMPLE | MODERATE | COMPLEX]
**Dependencies:** [list or "none"]
**Files:**
- creates: [list]
- modifies: [list]

**Acceptance Criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

---

## Dependency Graph

[ASCII diagram showing chunk dependencies]

---

## Execution Order

| Step | Chunk | Skill | Complexity | Depends On |
|------|-------|-------|------------|------------|
| 1 | chunk-01 | ... | ... | - |
| 2 | chunk-02 | ... | ... | chunk-01 |

---

## Review Strategy

| Chunk | Complexity | Review Type |
|-------|------------|-------------|
| chunk-01 | SIMPLE | single combined |
| chunk-02 | MODERATE | 2-stage (spec + quality) |

Complexity rules:
- SIMPLE: ≤2 criteria, ≤2 files → single review
- MODERATE: 3-4 criteria, 3-4 files → 2-stage review
- COMPLEX: 5+ criteria, 5+ files → 2-stage review

---

## User Decision Required

- [ ] Approve chunk breakdown
- [ ] Approve execution order
- [ ] Ready to execute
```

## Commands

```bash
# Start planning job (creates both plan + analysis)
JOB_ID=$(codex-agent start "Create implementation plan for: <task>

<full prompt template above>
" -r high --map -d "$(pwd)" 2>&1 | awk '/Job started:/ {print $3; exit}')

# Wait for completion
TIMEOUT=300
ELAPSED=0
while codex-agent status $JOB_ID 2>/dev/null | grep -q "running"; do
  sleep 5
  ELAPSED=$((ELAPSED + 5))
  if [ $ELAPSED -ge $TIMEOUT ]; then
    echo "Timeout waiting for Codex planning job"
    break
  fi
done

# Get result
OUTPUT=$(codex-agent output $JOB_ID --strip-ansi)

# CLEANUP: Kill job to free resources
codex-agent kill $JOB_ID

# Split into two files
PLAN=$(echo "$OUTPUT" | sed 's/---CHUNKED-ANALYSIS---.*//')
ANALYSIS=$(echo "$OUTPUT" | sed 's/.*---CHUNKED-ANALYSIS---//')
```

## After Planning

1. **Parse Codex output** - Split by `---CHUNKED-ANALYSIS---` marker
2. **Save plan** - `docs/plans/YYYY-MM-DD-<feature>.md`
3. **Save analysis** - `docs/plans/YYYY-MM-DD-<feature>.chunked-analysis.md`
4. **Optional (recommended): Plan validation** - Run a separate Codex validation pass after saving
5. **User approval** - Present both for review (plus validation notes, if any)
6. **Execute** - Based on chunk count:
   - **1 chunk:** Execute directly (no executor needed)
   - **2+ chunks:** Use `chunked-plan-executor` (skips Phase 1, goes straight to execution)

## Execution Handoff

After saving the plan, present to user:

**"Plan complete. Saved to:**
- `docs/plans/<filename>.md` (implementation plan)
- `docs/plans/<filename>.chunked-analysis.md` (execution analysis)

**Chunks detected: N**

{if N == 1}
**Single chunk - I'll execute directly.**
{else}
**Multiple chunks - Ready to execute with chunked-plan-executor?**

Execution will:
- Follow dependency order from analysis
- Fresh subagent per chunk
- Review gates after each chunk
- Track progress in HANDOFF.md
{endif}

**Approve to proceed?**"

## Integration

This skill integrates with:
- `brainstorming` - Called after design approval
- `chunked-plan-executor` - For executing 2+ chunk plans (skips Phase 1)
- `codex-review-loop` - For reviewing implementation

## Skill Detection Rules

Codex should assign skills based on files:

| File Pattern | Skill |
|--------------|-------|
| `*.py` (services/, routers/, repos/) | `backend-engineer` |
| `migrations/`, `models/` | `db-performance` |
| `*.tsx`, `*.jsx`, React code | `frontend-dev` + `react-best-practices` |
| `*.css`, `*.scss`, UI design | `frontend-design` |
| `static/js/`, `templates/` | `frontend-dev` |
| Mixed/unclear | none (general-purpose) |

## Complexity Classification Rules

| Complexity | Criteria | Files | Review |
|------------|----------|-------|--------|
| SIMPLE | ≤2 | ≤2 | Single combined |
| MODERATE | 3-4 | 3-4 | 2-stage |
| COMPLEX | 5+ | 5+ | 2-stage |
