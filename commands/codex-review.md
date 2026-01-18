---
description: "Trigger Codex code review loop for recent changes. Invokes gpt-5.2-codex for iterative review until PASS or escalation."
---

Invoke the superpowers-codex:codex-review-loop skill and follow it exactly as presented to you.

This command:
1. Starts a Codex (gpt-5.2-codex) code review
2. Iterates review->fix->review (max 3 times)
3. Continues until PASS or escalates to human

Usage: `/codex-review` for uncommitted changes, or `/codex-review HEAD~3` for last 3 commits.
