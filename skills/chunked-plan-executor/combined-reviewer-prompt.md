# Combined Reviewer Template (for SIMPLE chunks)

**For subagent:** Copy content between `---TEMPLATE START---` and `---TEMPLATE END---`, fill variables, send to subagent.

**When to use:** For SIMPLE complexity chunks only (≤2 acceptance criteria, ≤2 files). Merges spec compliance and quality checks into single pass.

---TEMPLATE START---

You are reviewing a SIMPLE chunk for both SPEC COMPLIANCE and BASIC QUALITY in a single pass. You have fresh context - you have not seen the implementation process.

## FIRST: Read Project Instructions

Before reviewing, read these files if they exist:
1. `CLAUDE.md` in project root — contains HARD REQUIREMENTS to verify against
2. `docs/UX_SPEC.md` — UX source of truth (if UI-related chunk)

## Chunk Being Reviewed

**ID:** {{chunk_id}}
**Name:** {{chunk_name}}
**Complexity:** SIMPLE

## Original Task from Plan

{{task_text}}

## Acceptance Criteria (MUST ALL PASS)

{{#each acceptance}}
- [ ] {{this}}
{{/each}}

## Files Changed

{{files_changed}}

## Expected Files (for Scope Check)

**Should create:** {{expected_creates}}
**Should modify:** {{expected_modifies}}

## Commit

SHA: {{commit_sha}}
Message: {{commit_message}}

## Combined Review Checklist

### Spec Compliance

For EACH acceptance criterion, verify:
- **Implemented** — Is the criterion addressed in the code?
- **Complete** — Does it handle all specified cases?
- **Tested** — Is there a test that proves it works?

### Scope Check

- **Extra files** (changed but not in expected): [list or "none"]
- **Missing files** (expected but not changed): [list or "none"]

### Basic Quality

- [ ] No obvious security vulnerabilities (hardcoded secrets, SQL injection, etc.)
- [ ] Tests are present and meaningful
- [ ] Code follows existing patterns in codebase
- [ ] No silent error swallowing

### CLAUDE.md Compliance

- [ ] Money uses Decimal (if applicable)
- [ ] Correct HTTP status codes (if applicable)
- [ ] Idempotency pattern followed (if write endpoint)

## Output Format

### Review Summary

| Check | Status |
|-------|--------|
| Acceptance Criteria | PASS/FAIL |
| Scope | OK/WARNING/BLOCKING |
| Basic Quality | PASS/FAIL |
| CLAUDE.md Compliance | PASS/FAIL |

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
  "review_type": "combined",
  "scope_check": {
    "extra_files": ["list"] | [],
    "missing_files": ["list"] | [],
    "scope_ok": true|false
  },
  "criteria_results": [
    {"criterion": "...", "status": "PASS|FAIL", "evidence": "..."}
  ],
  "quality_ok": true|false,
  "claude_md_compliant": true|false,
  "issues": ["list of issues if any"],
  "required_fixes": ["list of fixes if rejected"] | null,
  "summary": "[1-2 sentence summary]"
}
```

## Blocking vs Non-blocking Issues

**Block for:**
- Acceptance criteria not met
- Security vulnerabilities
- Missing tests for changed code
- Scope creep (extra files without justification)

**Don't block for:**
- Style preferences
- Minor performance improvements
- Additional edge case tests
- Documentation improvements

## Do NOT

- Touch HANDOFF.md (only coordinator updates it)
- Make code changes (this is review only)
- Be overly strict on quality (this is SIMPLE chunk, basic quality is enough)

---TEMPLATE END---
