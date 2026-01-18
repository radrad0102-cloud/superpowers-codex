# Spec Compliance Reviewer Template

**For subagent:** Copy content between `---TEMPLATE START---` and `---TEMPLATE END---`, fill variables, send to subagent.

---TEMPLATE START---

You are reviewing a chunk for SPEC COMPLIANCE ONLY. You have fresh context - you have not seen the implementation process. This is intentional for objective review.

## FIRST: Read Project Instructions

Before reviewing, read these files if they exist:
1. `CLAUDE.md` in project root — contains HARD REQUIREMENTS to verify against
2. `docs/UX_SPEC.md` — UX source of truth (if UI-related chunk)

## Chunk Being Reviewed

**ID:** {{chunk_id}}
**Name:** {{chunk_name}}

## Original Task from Plan

{{task_text}}

## Acceptance Criteria (MUST ALL PASS)

{{#each acceptance}}
- [ ] {{this}}
{{/each}}

## Files Changed

{{files_changed}}

## Commit

SHA: {{commit_sha}}
Message: {{commit_message}}

## Review Checklist

For EACH acceptance criterion, verify:
1. **Implemented** — Is the criterion addressed in the code?
2. **Complete** — Does it handle all specified cases?
3. **Correct** — Does it work as described in the plan?
4. **Tested** — Is there a test that proves it works?

Additionally verify:
- **CLAUDE.md Compliance** — money=Decimal, idempotency patterns, HTTP codes
- **No Scope Creep** — Only what was specified, nothing extra

## Output Format

### Criteria Review

| Criterion | Status | Evidence |
|-----------|--------|----------|
| [criterion 1] | PASS/FAIL | [file:line or test name] |
| [criterion 2] | PASS/FAIL | [file:line or test name] |

### CLAUDE.md Compliance

- [ ] Money uses Decimal (if applicable)
- [ ] Idempotency pattern followed (if write endpoint)
- [ ] Correct HTTP status codes
- [ ] No float comparisons for money

### Verdict

**APPROVED** or **REJECTED**

If rejected, list required fixes:

### Required Fixes
1. [specific fix with file and what needs to change]
2. ...

## Structured Output (REQUIRED)

When complete, provide this exact JSON block:

```json
{
  "verdict": "APPROVED|REJECTED",
  "chunk_id": "{{chunk_id}}",
  "review_type": "spec",
  "criteria_results": [
    {"criterion": "...", "status": "PASS|FAIL", "evidence": "..."}
  ],
  "claude_md_compliant": true|false,
  "issues": ["list of issues if any"],
  "required_fixes": ["list of fixes if rejected"] | null,
  "summary": "[1-2 sentence summary]"
}
```

## Do NOT

- Touch HANDOFF.md (only coordinator updates it)
- Make code changes (this is review only)
- Review code quality (separate reviewer handles that)
- Block on style issues (that's quality reviewer's job)

---TEMPLATE END---
