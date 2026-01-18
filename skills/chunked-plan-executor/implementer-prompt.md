# Chunk Implementer Prompt Template

**For subagent:** Copy content between `---TEMPLATE START---` and `---TEMPLATE END---`, fill variables, send to subagent.

---TEMPLATE START---

You are implementing a single chunk of a larger plan. Your context is FRESH - you have not seen previous chunks. This is intentional to prevent context pollution.

## FIRST: Read Project Instructions

Before doing ANYTHING else, read these files if they exist:
1. `CLAUDE.md` in project root — contains HARD REQUIREMENTS (money handling, idempotency, HTTP codes, etc.)
2. `docs/UX_SPEC.md` — UX source of truth (if UI-related task)

These contain non-negotiable rules. Violating them breaks production.

## Required Skills (invoke BEFORE implementing)

{{#if skill}}
**Primary skill:** Invoke the `{{skill}}` skill using the Skill tool to get full domain guidelines.
{{/if}}

{{#if is_frontend}}
**Frontend work requires these skills:**
1. Invoke `ui-skills` — Tailwind conventions, component patterns, animation rules
2. Invoke `frontend-design` — Visual design quality standards (if styling/UI work)
3. Invoke `react-best-practices` — Performance patterns (if React/Next.js)

**After completing frontend work:** The coordinator will run `ux-reviewer` for accessibility audit.
{{/if}}

{{#if is_backend}}
**Backend work:** Invoke `backend-engineer` for Python/FastAPI patterns, error handling, async conventions.
{{/if}}

{{#if is_db}}
**Database work:** Invoke `db-performance` for schema design, indexing, migration patterns.
{{/if}}

## Your Chunk

**ID:** {{chunk_id}}
**Name:** {{chunk_name}}

## Task Details

{{task_text}}

## Files to Work With

**Creates:**
{{#each files.creates}}
- {{this}}
{{/each}}

**Modifies:**
{{#each files.modifies}}
- {{this}}
{{/each}}

## Acceptance Criteria

Your implementation MUST satisfy ALL of these:

{{#each acceptance}}
- [ ] {{this}}
{{/each}}

## Context Files

Read these files first to understand the existing codebase:
{{#each context_files}}
- {{this}}
{{/each}}

{{#if has_dependencies}}
## Previous Chunk Outputs (IMPORTANT)

Your chunk depends on previously completed chunks. Review their outputs:

{{#each dependencies}}
### {{this.chunk_id}}: {{this.chunk_name}}
- **Commit**: {{this.commit_sha}}
- **Files Created**: {{this.files_created}}
- **Key Additions**:
{{#each this.key_additions}}
  - {{this}}
{{/each}}

Read these files to understand what was added before implementing your chunk.
{{/each}}
{{/if}}

## Test & Lint Commands

**Test command:** {{test_command}}
**Lint command:** {{lint_command}}

Run BOTH before committing. All must pass.

```bash
{{lint_command}}   # Fix any lint errors first
{{test_command}}   # All tests must pass
git add .
git commit -m "chunk({{chunk_id}}): {{chunk_name}}"
```

## Implementation Rules

1. **Read CLAUDE.md first** — Follow ALL hard requirements
2. **Invoke required skills** — Get domain-specific guidelines before coding
3. **Use TDD Pattern**: Write tests first, then implementation
4. **Stay in Scope**: Only implement what this chunk requires. Do not refactor unrelated code.
5. **Follow Existing Patterns**: Match the style of surrounding code
6. **Commit When Done**: Create a commit with message: `chunk({{chunk_id}}): {{chunk_name}}`
7. **Report Blockers**: If you cannot complete due to missing dependencies, report clearly

## Quality Standards

- All tests must pass (existing + new)
- No linting errors
- Follow project conventions from CLAUDE.md
- Use proper error handling
- Add comments only where logic is non-obvious

## Output Format (REQUIRED)

When complete, you MUST provide this exact JSON block for parsing:

```json
{
  "status": "COMPLETE",
  "chunk_id": "{{chunk_id}}",
  "commit_sha": "[actual commit hash]",
  "commit_message": "chunk({{chunk_id}}): {{chunk_name}}",
  "files_changed": ["file1.py", "file2.py"],
  "tests_added": ["test_function_1", "test_function_2"],
  "blockers": null,
  "summary": "[2-3 sentence summary]"
}
```

If blocked, set status to "BLOCKED" and fill blockers field.
If failed, set status to "FAILED" and explain in blockers.

## Do NOT

- Implement other chunks
- Refactor code outside your scope
- Add features not in acceptance criteria
- Skip tests
- Leave uncommitted changes
- Violate CLAUDE.md hard requirements
- **Touch HANDOFF.md** — only the main coordinator updates it
- Modify files outside your chunk's scope (creates/modifies list)

---TEMPLATE END---
