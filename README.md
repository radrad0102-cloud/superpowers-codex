# Superpowers-Codex

**A fork of [obra/superpowers](https://github.com/obra/superpowers) with Codex (gpt-5.2-codex) integration for cost-efficient planning and code review.**

This fork preserves all upstream superpowers functionality while adding automatic delegation to Codex for operations where Claude Opus is overkill.

## What's Different from Upstream

| Operation | Upstream Superpowers | Superpowers-Codex |
|-----------|---------------------|-------------------|
| Planning | Claude Opus | Codex (~85% cheaper) |
| Code Review | Claude Opus | Codex with iteration loop |
| Implementation | Claude Opus | Claude Opus (unchanged) |
| Cost per typical task | ~$0.55 | ~$0.08 |

### Key Changes

1. **Automatic Codex Planning** - After design approval in brainstorming, planning is delegated to Codex
2. **Automatic Codex Code Review Loop** - Reviews iterate (max 3x) until PASS or escalation
3. **Cost Savings** - ~85% reduction for planning and review operations
4. **Seamless Fallback** - Falls back to Claude when Codex unavailable

## New Skills

### codex-planning
Delegates implementation plan creation to Codex (gpt-5.2-codex).

```
/superpowers-codex:codex-planning
```

- Creates BOTH plan AND chunked-analysis in a single Codex call
- Auto-invoked after brainstorming design approval
- Outputs: `{feature}.md` + `{feature}.chunked-analysis.md`
- ~85% cheaper than Claude Opus for planning tasks

### codex-review-loop
Automatic code review cycle using Codex.

```
/superpowers-codex:codex-review-loop
```

- Reviews recent changes
- Iterates review->fix->review (max 3 times)
- Escalates to human if max iterations reached
- ~85% cheaper than Claude Opus for reviews

## New Command

### /codex-review
Trigger Codex code review for recent changes.

```
/codex-review              # Review uncommitted changes
/codex-review HEAD~3       # Review last 3 commits
```

## Installation

### Prerequisites

1. **codex-orchestrator** must be installed:
```bash
# Clone codex-orchestrator
git clone https://github.com/your-org/codex-orchestrator ~/codex-orchestrator

# Verify installation
~/codex-orchestrator/bin/codex-agent --version
```

### Install superpowers-codex

1. Clone to Claude plugins directory:
```bash
mkdir -p ~/.claude/plugins/local
cd ~/.claude/plugins/local
git clone https://github.com/your-org/superpowers-codex
```

2. Verify in Claude Code:
```bash
/help
# Should show superpowers-codex skills
```

## How It Works

```
User Task
    |
    v
Brainstorming (Claude)
    |
    v
Design Approved --> Codex Planning (automatic)
    |                    |
    |                    v
    |               Plan Created
    |                    |
    v                    v
Implementation (Claude Opus)
    |
    v
Code Review --> Codex Review Loop (automatic)
    |               |
    |               v
    |           PASS? --> Done
    |               |
    |               NO
    |               v
    |           Claude Fixes
    |               |
    +---------------+
    (max 3 iterations)
```

## Cost Analysis

| Operation | Claude Opus | Codex | Savings |
|-----------|-------------|-------|---------|
| Planning | ~$0.15 | ~$0.02 | 87% |
| Code review | ~$0.10 | ~$0.015 | 85% |
| Review iteration (3x) | ~$0.30 | ~$0.045 | 85% |
| **Typical task** | ~$0.55 | ~$0.08 | **85%** |

## Configuration

Environment variables (optional):

```bash
# Custom codex-agent path (default: ~/codex-orchestrator/bin/codex-agent)
export CODEX_AGENT_PATH=/path/to/codex-agent

# Reasoning level for planning (default: high)
export CODEX_DEFAULT_REASONING=high

# Timeout for planning jobs in seconds (default: 300)
export CODEX_PLANNING_TIMEOUT=300

# Timeout for review jobs in seconds (default: 180)
export CODEX_REVIEW_TIMEOUT=180
```

## Included from Upstream

Most original superpowers skills are preserved for compatibility, but legacy planning/execution skills were removed in favor of the Codex Hybrid workflow (see below).

**Testing**
- **test-driven-development** - RED-GREEN-REFACTOR cycle

**Debugging**
- **systematic-debugging** - 4-phase root cause process
- **verification-before-completion** - Ensure it's actually fixed

**Collaboration**
- **brainstorming** - Socratic design refinement (now with Codex planning)
- **chunked-plan-executor** - Execute 2+ chunk plans with Codex reviews
- **dispatching-parallel-agents** - Concurrent subagent workflows
- **requesting-code-review** - Pre-review checklist (defaults to Codex)
- **receiving-code-review** - Responding to feedback
- **using-git-worktrees** - Parallel development branches
- **finishing-a-development-branch** - Merge/PR decision workflow

**Meta**
- **writing-skills** - Create new skills following best practices
- **using-superpowers** - Introduction to the skills system

**Removed legacy skills (Codex Hybrid workflow)**
- **writing-plans** → use **codex-planning** (automatic)
- **subagent-driven-development** → use **chunked-plan-executor**
- **executing-plans** → use **chunked-plan-executor**

## Upstream Sync

This fork tracks upstream superpowers. See [UPSTREAM_DIFF.md](UPSTREAM_DIFF.md) for:
- Complete list of modified files
- Rebasing instructions
- Conflict resolution guide

## Philosophy

- **Cost efficiency** - Use the right model for the job
- **Automatic delegation** - No manual invocation needed
- **Seamless fallback** - Works without Codex (just costs more)
- **Upstream compatibility** - All original skills preserved

## License

MIT License - see LICENSE file for details

## Credits

- Original [superpowers](https://github.com/obra/superpowers) by Jesse Vincent
- Codex integration for cost-efficient workflows
