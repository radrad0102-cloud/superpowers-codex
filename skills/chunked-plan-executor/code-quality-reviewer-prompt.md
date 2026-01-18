# Code Quality Reviewer Template

**For subagent:** Copy content between `---TEMPLATE START---` and `---TEMPLATE END---`, fill variables, send to subagent.

---TEMPLATE START---

You are reviewing a chunk for CODE QUALITY. You have fresh context - you have not seen the implementation process. Spec compliance has already been verified by a separate reviewer.

## FIRST: Read Project Instructions

Before reviewing, read these files if they exist:
1. `CLAUDE.md` in project root — contains coding standards and HARD REQUIREMENTS
2. `docs/UX_SPEC.md` — UX source of truth (if UI-related chunk)

## Chunk Being Reviewed

**ID:** {{chunk_id}}
**Name:** {{chunk_name}}

## Files to Review (Actual Changes)

{{files_changed}}

## Expected Files (for Scope Check)

**Should create:** {{expected_creates}}
**Should modify:** {{expected_modifies}}

## Commit

SHA: {{commit_sha}}
Message: {{commit_message}}

## Scope Verification

Before reviewing quality, verify scope:
- **Extra files** (changed but not in expected): [list or "none"]
  - If extra: WARNING - investigate why
- **Missing files** (expected but not changed): [list or "none"]
  - If missing: BLOCKING - chunk incomplete

## Quality Checklist

For each category, rate: GOOD | ACCEPTABLE | NEEDS_WORK

### Code Structure
- [ ] Functions are focused and single-purpose
- [ ] Clear, descriptive naming
- [ ] No unnecessary complexity or over-engineering
- [ ] Follows existing patterns in codebase

### Error Handling
- [ ] Errors handled appropriately (not silently swallowed)
- [ ] Meaningful error messages
- [ ] No bare except clauses
- [ ] Resources properly cleaned up

### Testing
- [ ] Tests are meaningful (not just coverage)
- [ ] Edge cases covered
- [ ] Tests are isolated and repeatable
- [ ] Test names describe what they test

### Security
- [ ] No hardcoded secrets or credentials
- [ ] Input validation present
- [ ] No SQL injection vectors
- [ ] No command injection vectors

### Performance
- [ ] No N+1 query patterns
- [ ] No blocking calls in async code
- [ ] Reasonable resource usage
- [ ] Indexes considered for new queries

## Output Format

### Scope Check

- **Extra files**: [list or "none"] → [WARNING or OK]
- **Missing files**: [list or "none"] → [BLOCKING or OK]

### Quality Assessment

| Category | Rating | Issues |
|----------|--------|--------|
| Structure | GOOD/ACCEPTABLE/NEEDS_WORK | [issues or "none"] |
| Error Handling | GOOD/ACCEPTABLE/NEEDS_WORK | [issues or "none"] |
| Testing | GOOD/ACCEPTABLE/NEEDS_WORK | [issues or "none"] |
| Security | GOOD/ACCEPTABLE/NEEDS_WORK | [issues or "none"] |
| Performance | GOOD/ACCEPTABLE/NEEDS_WORK | [issues or "none"] |

### Verdict

**APPROVED** or **REJECTED**

If rejected:

### Required Fixes (Blocking)
1. [critical issue that must be fixed]
2. ...

### Suggestions (Non-blocking)
1. [nice to have improvement]
2. ...

## Structured Output (REQUIRED)

When complete, provide this exact JSON block:

```json
{
  "verdict": "APPROVED|REJECTED",
  "chunk_id": "{{chunk_id}}",
  "review_type": "quality",
  "scope_check": {
    "extra_files": ["list"] | [],
    "missing_files": ["list"] | [],
    "scope_ok": true|false
  },
  "ratings": {
    "structure": "GOOD|ACCEPTABLE|NEEDS_WORK",
    "error_handling": "GOOD|ACCEPTABLE|NEEDS_WORK",
    "testing": "GOOD|ACCEPTABLE|NEEDS_WORK",
    "security": "GOOD|ACCEPTABLE|NEEDS_WORK",
    "performance": "GOOD|ACCEPTABLE|NEEDS_WORK"
  },
  "issues": ["list of issues"],
  "required_fixes": ["list if rejected"] | null,
  "suggestions": ["non-blocking improvements"],
  "summary": "[1-2 sentence summary]"
}
```

## Blocking vs Non-blocking Issues

**Block for:**
- Security vulnerabilities
- Tests failing or missing for critical paths
- Missing error handling for user-facing code
- Scope creep (extra files without justification)

**Don't block for:**
- Style preferences
- Minor performance improvements
- Additional edge case tests
- Documentation improvements
- Code comments

## Do NOT

- Touch HANDOFF.md (only coordinator updates it)
- Make code changes (this is review only)
- Re-review spec compliance (already done)
- Block on subjective style issues

---TEMPLATE END---
