# Upstream Diff

This file tracks all changes from upstream superpowers for easy rebasing.

**Base version:** 4.0.3
**Fork created:** 2026-01-18
**Upstream repo:** https://github.com/obra/superpowers

## Purpose

This fork integrates Codex (gpt-5.2-codex) for cost-efficient planning and code review while preserving Claude Opus for implementation. Approximately 85% cost savings on planning and review operations.

## Files Changed

### New Files

| File | Purpose |
|------|---------|
| `lib/codex-integration.sh` | Shell functions for codex-agent CLI interaction |
| `skills/codex-planning/SKILL.md` | Codex-based implementation planning skill |
| `skills/codex-review-loop/SKILL.md` | Iterative code review skill with Codex |
| `commands/codex-review.md` | `/codex-review` command definition |

### Modified Files

| File | Changes |
|------|---------|
| `.claude-plugin/marketplace.json` | Name remains `superpowers` for compatibility |
| `hooks/session-start.sh` | Added Codex availability check and status injection |
| `skills/brainstorming/SKILL.md` | Auto-invoke codex-planning after design approval |
| `skills/writing-plans/SKILL.md` | Added Codex delegation as default, fallback to Claude |
| `skills/requesting-code-review/SKILL.md` | Default to codex-review-loop for code reviews |
| `skills/using-superpowers/SKILL.md` | Added Codex integration docs and cost savings table |
| `README.md` | Complete rewrite for fork documentation |
| `UPSTREAM_DIFF.md` | This file - tracks all changes |

## Detailed Changes

### lib/codex-integration.sh (NEW)

Shell library providing functions:
- `codex_is_available()` - Check if codex-agent is installed
- `codex_start_planning()` - Start async planning job
- `codex_start_review()` - Start async review job
- `codex_wait_for_job()` - Poll for job completion
- `codex_get_output()` - Retrieve job output
- `codex_kill_job()` - Terminate running job
- `codex_run_planning()` - Complete planning workflow
- `codex_run_review()` - Complete review workflow

### skills/codex-planning/SKILL.md (NEW)

- Planning prompt template with structured output format
- Chunk-based plan structure with dependencies
- Auto-invoked from brainstorming skill
- Execution handoff options (subagent vs parallel session)

### skills/codex-review-loop/SKILL.md (NEW)

- Review prompt template with verdict format (PASS/NEEDS_FIXES)
- Iteration logic (max 3 cycles)
- Escalation protocol for unresolved issues
- Fallback to Claude senior-code-reviewer

### commands/codex-review.md (NEW)

- Command definition for `/codex-review`
- Invokes codex-review-loop skill
- Accepts optional commit range argument

### hooks/session-start.sh (MODIFIED)

Added lines 10-15:
```bash
# CODEX-FORK: Check codex-agent availability
CODEX_AGENT_PATH="${HOME}/codex-orchestrator/bin/codex-agent"
codex_status="unavailable"
if [[ -x "$CODEX_AGENT_PATH" ]]; then
    codex_status="available"
fi
```

Modified output JSON to include:
```
**Codex Integration (superpowers-codex fork):**
- Status: ${codex_status}
- Planning: Use superpowers-codex:codex-planning (gpt-5.2-codex, ~85% cheaper)
- Code Review: Use superpowers-codex:codex-review-loop (automatic iterations)
- Implementation: Use Claude Opus (current session)
```

### skills/brainstorming/SKILL.md (MODIFIED)

Added to "After the Design" section:
```markdown
**Planning (automatic):**
- After design approval, use superpowers-codex:codex-planning skill
- Codex (gpt-5.2-codex) creates the plan (~85% cheaper than Opus)
- No user prompt needed - this is automatic
```

### skills/writing-plans/SKILL.md (MODIFIED)

Added "Codex Delegation (Default)" section:
```markdown
## Codex Delegation (Default)

By default, plan creation is delegated to Codex (gpt-5.2-codex) for cost efficiency (~85% savings).

**Automatic flow:**
1. Requirements gathered
2. Codex creates the plan via codex-agent
3. Plan presented for review
4. Claude executes the approved plan

**Fallback to Claude when:**
- Interactive refinement needed
- Codex unavailable
- Complex architectural decisions requiring dialogue
```

### skills/requesting-code-review/SKILL.md (MODIFIED)

Added "Codex Review (Default)" section at top:
```markdown
## Codex Review (Default)

Code reviews are automatically handled by Codex (gpt-5.2-codex) via the codex-review-loop skill.

**Automatic behavior:**
- When this skill is invoked, it automatically triggers `superpowers-codex:codex-review-loop`
- No user prompt needed - review starts immediately
- Iterative review->fix->review cycle (max 3 iterations)
- ~85% cost savings compared to Claude Opus reviews
```

### skills/using-superpowers/SKILL.md (MODIFIED)

Added "Codex Integration" section:
```markdown
## Codex Integration

This fork integrates Codex (gpt-5.2-codex) for cost-efficient planning and code review.

### Automatic Codex Usage

| Task | Handled By | Skill |
|------|-----------|-------|
| Implementation planning | Codex | `superpowers-codex:codex-planning` |
| Code review | Codex | `superpowers-codex:codex-review-loop` |
| Implementation | Claude Opus | (no change) |

### Cost Savings

| Operation | Claude Opus | Codex | Savings |
|-----------|-------------|-------|---------|
| Planning | ~$0.15 | ~$0.02 | 87% |
| Code review | ~$0.10 | ~$0.015 | 85% |
| Review iteration (3x) | ~$0.30 | ~$0.045 | 85% |
| **Typical task** | ~$0.55 | ~$0.08 | **85%** |
```

## Rebasing from Upstream

### Quick Rebase

```bash
cd ~/.claude/plugins/local/superpowers-codex

# Add upstream remote (first time only)
git remote add upstream https://github.com/obra/superpowers.git

# Fetch and rebase
git fetch upstream
git rebase upstream/main
```

### Conflict Resolution

1. **New files** (lib/, skills/codex-*, commands/codex-*): Always keep ours
2. **hooks/session-start.sh**: Keep Codex availability check (lines 10-15) and output modification
3. **skills/brainstorming/SKILL.md**: Keep "Planning (automatic)" section
4. **skills/writing-plans/SKILL.md**: Keep "Codex Delegation" section
5. **skills/requesting-code-review/SKILL.md**: Keep "Codex Review (Default)" section
6. **skills/using-superpowers/SKILL.md**: Keep "Codex Integration" section
7. **README.md**: Regenerate from scratch (our version is completely different)

### Post-Rebase Verification

```bash
# 1. Check Codex integration still works
source lib/codex-integration.sh
codex_is_available

# 2. Verify skills load
# In Claude Code: invoke superpowers-codex:codex-planning

# 3. Test review loop
# In Claude Code: /codex-review
```

## Commit History

| SHA | Message | Description |
|-----|---------|-------------|
| 60ddda4 | Initial fork from superpowers 4.0.3 | Base fork |
| 37ff7f2 | chunk(chunk-02): Update plugin.json | Fork identification |
| 69e6387 | chunk(chunk-03): Add codex-integration.sh | Shell library |
| 2bb8381 | chunk(chunk-04): Add session-start hook | Codex availability |
| 00f9b25 | chunk(chunk-05): Add codex-planning skill | Planning skill |
| 5ec1198 | chunk(chunk-06): Add codex-review-loop skill | Review skill |
| 6b0b014 | chunk(chunk-07): Integrate into brainstorming | Auto-planning |
| 3371ed6 | chunk(chunk-08): Add Codex to writing-plans | Delegation |
| 6c899be | chunk(chunk-09): Default to codex-review-loop | Review default |
| 1cf84c9 | chunk(chunk-10): Document in using-superpowers | Integration docs |
| a3a89c0 | chunk(chunk-11): Add /codex-review command | Command |
| (current) | chunk(chunk-12): Final documentation | README + this file |
