---
name: codex-planning
description: Use Codex (gpt-5.2-codex) for cost-efficient implementation planning. Delegates plan creation to codex-agent, ~85% cheaper than Claude Opus.
---

# Codex Planning

## Overview

Delegate implementation plan creation to Codex (gpt-5.2-codex) for cost efficiency. This skill uses the codex-agent CLI to spawn a planning task, wait for completion, and retrieve the structured plan.

**Cost Savings:** ~85% cheaper than Claude Opus for planning tasks.

**Announce at start:** "I'm using the codex-planning skill to delegate plan creation to Codex (gpt-5.2-codex)."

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
│  - Output format            │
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
│  4. RETRIEVE & PRESENT      │
│  codex-agent output <id>    │
│  Present plan to user       │
└─────────────────────────────┘
```

## Planning Prompt Template

Send this prompt to codex-agent:

```
Create a detailed implementation plan for:

## Task
{task_description}

## Requirements
{requirements_from_brainstorming}

## Output Format

### Plan: [Feature Name]

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** [One sentence]
**Architecture:** [2-3 sentences]

### Chunks (in dependency order)

#### chunk-01: [Name]
**Files:**
- Create: `exact/path/file.py`
- Modify: `exact/path/existing.py`

**Changes:**
[What to implement]

**Acceptance Criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

**Dependencies:** none | chunk-XX

#### chunk-02: [Name]
...

### Parallel Groups
- Wave 1: chunk-01, chunk-02 (independent)
- Wave 2: chunk-03 (depends on wave 1)

### Risks
- [Potential issues]
- [Edge cases]
```

## Usage

**Automatic (from brainstorming):**
After design approval in brainstorming, this skill can be invoked automatically.

**Manual:**
```
/superpowers-codex:codex-planning

Then provide the task description when prompted.
```

## Commands

```bash
# Start planning job
JOB_ID=$(codex-agent start "Create implementation plan for: <task>" \
  -r high --map -d $(pwd) | grep "Job started:" | awk '{print $3}')

# Wait for completion (poll every 5 seconds, max 5 minutes)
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
codex-agent output $JOB_ID --strip-ansi
```

## After Planning

1. **Review the plan** - Check chunks, dependencies, acceptance criteria
2. **Save to file** - `docs/plans/YYYY-MM-DD-<feature>.md`
3. **User approval** - Present plan for approval
4. **Execute** - Use `chunked-plan-executor` or `executing-plans`

## Execution Handoff

After saving the plan, offer execution choice:

**"Plan complete and saved to `docs/plans/<filename>.md`. Two execution options:**

**1. Subagent-Driven (this session)** - I dispatch fresh subagent per task, review between tasks, fast iteration

**2. Parallel Session (separate)** - Open new session with executing-plans, batch execution with checkpoints

**Which approach?"**

**If Subagent-Driven chosen:**
- **REQUIRED SUB-SKILL:** Use superpowers:subagent-driven-development
- Stay in this session
- Fresh subagent per task + code review

**If Parallel Session chosen:**
- Guide them to open new session in worktree
- **REQUIRED SUB-SKILL:** New session uses superpowers:executing-plans

## Integration

This skill integrates with:
- `superpowers-codex:brainstorming` - Called after design approval
- `chunked-plan-executor` - For executing the generated plan
- `superpowers-codex:codex-review-loop` - For reviewing implementation
