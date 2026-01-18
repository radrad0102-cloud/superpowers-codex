# Superpowers-Codex

> **Supercharge your Claude Code with AI-powered planning and code review — at 85% lower cost.**

A fork of [obra/superpowers](https://github.com/obra/superpowers) that integrates OpenAI's Codex (gpt-5.2-codex) for cost-efficient planning and automated code review loops.

---

## Why Use This?

| Without Superpowers-Codex | With Superpowers-Codex |
|---------------------------|------------------------|
| Claude Opus does everything | Smart delegation to cheaper models |
| ~$0.55 per typical task | ~$0.08 per typical task |
| Manual code review requests | Automatic review loops until PASS |
| Plans created inline | Structured plans with chunked execution |

**Result:** Same quality, 85% cost savings, better workflow structure.

---

## How It Works

```
┌─────────────────────────────────────────────────────────────────┐
│                        YOUR TASK                                 │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  1. BRAINSTORMING                                    [Claude]    │
│     Explore requirements, edge cases, design decisions           │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  2. PLANNING                                         [Codex]     │
│     Create implementation plan + chunked analysis                │
│     Cost: ~$0.02 (vs $0.15 with Claude)                         │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  3. IMPLEMENTATION                                   [Claude]    │
│     Execute chunks with fresh context per task                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  4. CODE REVIEW LOOP                                 [Codex]     │
│     Review → Fix → Re-review (max 3x) → PASS or Escalate        │
│     Cost: ~$0.015/review (vs $0.10 with Claude)                 │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                           ✅ DONE
```

---

## Prerequisites

### 1. Claude Code CLI

You need [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and working.

```bash
# Verify Claude Code is installed
claude --version
```

### 2. Codex Orchestrator

This plugin requires `codex-agent` CLI from codex-orchestrator.

```bash
# Clone codex-orchestrator
git clone https://github.com/anthropics/codex-orchestrator ~/codex-orchestrator

# Install dependencies (requires bun)
cd ~/codex-orchestrator
bun install

# Verify it works
~/codex-orchestrator/bin/codex-agent --version
```

> **Note:** If you don't have [bun](https://bun.sh), install it first:
> ```bash
> curl -fsSL https://bun.sh/install | bash
> ```

### 3. OpenAI API Key

Codex requires an OpenAI API key with access to gpt-5.2-codex.

```bash
# Add to your shell profile (~/.zshrc or ~/.bashrc)
export OPENAI_API_KEY="sk-..."
```

---

## Installation

### Quick Install

```bash
# Create plugins directory if it doesn't exist
mkdir -p ~/.claude/plugins/local

# Clone this repo
cd ~/.claude/plugins/local
git clone https://github.com/anthropics/superpowers-codex

# Restart Claude Code (or start a new session)
```

### Verify Installation

Start Claude Code and type:

```
/help
```

You should see superpowers-codex skills listed. Or check the session start message — it should show:

```
Codex Integration (superpowers-codex fork):
- Status: available
```

If it shows `unavailable`, check the Prerequisites section.

---

## Quick Start

### Example 1: Build a Feature

Just describe what you want. The workflow kicks in automatically.

```
You: I need to add a dark mode toggle to the settings page

Claude: I'll help you with that. Let me first understand your requirements...
        [Brainstorming questions]

You: [Answer questions]

Claude: Great, I have a clear picture. Using codex-planning to create
        the implementation plan...
        [Codex creates plan + chunked analysis]

        Plan ready! 3 chunks detected:
        - chunk-01: Add theme context
        - chunk-02: Create toggle component
        - chunk-03: Apply theme to components

        Approve to proceed?

You: yes

Claude: [Implements chunk-01]
        [Codex reviews → PASS]
        [Implements chunk-02]
        [Codex reviews → NEEDS_FIXES → fixes → PASS]
        [Implements chunk-03]
        [Codex reviews → PASS]

        All chunks complete! Running final tests...
        ✅ Done!
```

### Example 2: Code Review

```
You: /codex-review

Claude: Running Codex code review on recent changes...

        VERDICT: NEEDS_FIXES

        Issues found:
        - src/api.ts:42 - Missing error handling for network failures
        - src/utils.ts:15 - Potential null reference

        Fixing issues...
        [Makes fixes]

        Re-running review...
        VERDICT: PASS

        ✅ Code review complete!
```

---

## Available Skills

### Core Workflow Skills

| Skill | Purpose | Triggered |
|-------|---------|-----------|
| `brainstorming` | Explore requirements before coding | Automatically for new features |
| `codex-planning` | Create structured implementation plans | After brainstorming approval |
| `chunked-plan-executor` | Execute multi-chunk plans | For plans with 2+ chunks |
| `codex-review-loop` | Iterative code review | After implementation |

### Development Skills

| Skill | Purpose |
|-------|---------|
| `test-driven-development` | RED-GREEN-REFACTOR cycle |
| `systematic-debugging` | 4-phase root cause analysis |
| `verification-before-completion` | Ensure claims are verified |

### Collaboration Skills

| Skill | Purpose |
|-------|---------|
| `requesting-code-review` | Pre-review checklist |
| `receiving-code-review` | Respond to review feedback |
| `using-git-worktrees` | Parallel development branches |
| `finishing-a-development-branch` | Merge/PR workflow |
| `dispatching-parallel-agents` | Run multiple agents concurrently |

### Domain Skills

| Skill | Purpose |
|-------|---------|
| `backend-engineer` | Python/FastAPI/async patterns |
| `frontend-dev` | React/Next.js development |
| `frontend-design` | Visual UI creation |
| `react-best-practices` | React performance patterns |
| `db-performance` | Database optimization |

### Meta Skills

| Skill | Purpose |
|-------|---------|
| `using-superpowers` | Introduction to skills system |
| `writing-skills` | Create your own skills |

---

## Commands

| Command | Description |
|---------|-------------|
| `/codex-review` | Run Codex code review on recent changes |
| `/codex-review HEAD~3` | Review last 3 commits |

---

## Cost Comparison

| Operation | Claude Opus | Codex | Savings |
|-----------|-------------|-------|---------|
| Planning | ~$0.15 | ~$0.02 | 87% |
| Code review | ~$0.10 | ~$0.015 | 85% |
| Review iteration (3x) | ~$0.30 | ~$0.045 | 85% |
| **Typical feature** | **~$0.55** | **~$0.08** | **85%** |

*Costs are approximate and depend on task complexity.*

---

## Configuration

All configuration is optional. Defaults work for most setups.

```bash
# Custom codex-agent path (default: ~/codex-orchestrator/bin/codex-agent)
export CODEX_AGENT_PATH=/custom/path/to/codex-agent

# Reasoning level: low, medium, high (default: high)
export CODEX_DEFAULT_REASONING=high

# Planning job timeout in seconds (default: 300)
export CODEX_PLANNING_TIMEOUT=300

# Review job timeout in seconds (default: 180)
export CODEX_REVIEW_TIMEOUT=180
```

---

## Troubleshooting

### "Status: unavailable" on startup

1. **Check codex-agent exists:**
   ```bash
   ls -la ~/codex-orchestrator/bin/codex-agent
   ```

2. **Check it's executable:**
   ```bash
   ~/codex-orchestrator/bin/codex-agent --version
   ```

3. **Check bun is in PATH:**
   ```bash
   which bun
   # Should return path like ~/.bun/bin/bun
   ```

4. **Check health:**
   ```bash
   ~/codex-orchestrator/bin/codex-agent health
   ```

### Planning jobs timeout

Increase the timeout:
```bash
export CODEX_PLANNING_TIMEOUT=600  # 10 minutes
```

### Review loop keeps failing

After 3 failed iterations, the system escalates to human review. Check the error messages — usually it's a genuine issue that needs manual attention.

### Skills not loading

1. Verify plugin location:
   ```bash
   ls ~/.claude/plugins/local/superpowers-codex/skills/
   ```

2. Restart Claude Code session

---

## Fallback Behavior

If Codex is unavailable, the plugin falls back gracefully:

| Operation | Fallback |
|-----------|----------|
| Planning | Claude creates plan inline |
| Code Review | `senior-code-reviewer` skill (Claude-based) |

You still get the workflow benefits, just without the cost savings.

---

## Project Structure

```
superpowers-codex/
├── lib/
│   └── codex-integration.sh    # Shell functions for Codex CLI
├── hooks/
│   ├── hooks.json              # Hook configuration
│   └── session-start.sh        # Session initialization
├── skills/
│   ├── brainstorming/          # Design exploration
│   ├── codex-planning/         # Codex-powered planning
│   ├── codex-review-loop/      # Iterative code review
│   ├── chunked-plan-executor/  # Multi-chunk execution
│   └── ...                     # Other skills
├── commands/
│   └── codex-review.md         # /codex-review command
├── docs/
│   ├── testing.md              # Test scenarios
│   └── plans/                  # Historical plans
├── UPSTREAM_DIFF.md            # Changes from upstream
└── README.md                   # This file
```

---

## Upstream Compatibility

This fork tracks [obra/superpowers](https://github.com/obra/superpowers). Most upstream skills are preserved. See [UPSTREAM_DIFF.md](UPSTREAM_DIFF.md) for:

- Complete list of changes
- Rebasing instructions
- Conflict resolution guide

---

## Contributing

1. Fork this repo
2. Create a feature branch
3. Make your changes
4. Run verification: `bash -n lib/codex-integration.sh`
5. Submit a PR

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

## Credits

- Original [superpowers](https://github.com/obra/superpowers) by Jesse Vincent
- Codex integration by the community

---

## FAQ

**Q: Do I need both Claude and OpenAI API keys?**
A: Yes. Claude Code uses your Anthropic key, Codex uses your OpenAI key.

**Q: Can I use this without Codex?**
A: Yes! The plugin falls back to Claude-only mode. You just won't get the cost savings.

**Q: How much will this actually save me?**
A: Depends on your usage. For typical feature development with multiple review cycles, expect 70-85% savings on planning and review operations.

**Q: Is gpt-5.2-codex the same as GPT-4?**
A: No, it's a specialized model optimized for code understanding and generation. It's particularly good at planning and review tasks.

**Q: Can I add my own skills?**
A: Yes! Use the `writing-skills` skill to create custom skills. Put them in `~/.claude/skills/` for personal use.
