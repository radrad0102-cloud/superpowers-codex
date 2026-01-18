---
name: web-design-guidelines
description: Review UI code for Web Interface Guidelines compliance. Use when asked to 'review my UI', 'check accessibility', 'audit design', 'review UX', or 'check my site against best practices'.
---

# Web Design Guidelines

Review UI code for compliance with Vercel's Web Interface Guidelines.

## When to Use

- When reviewing UI/frontend code
- When asked to check accessibility
- When auditing design implementation
- When reviewing UX patterns
- When checking site against best practices

## Process

1. Fetch current guidelines from:
   `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md`

2. Review the specified files or patterns

3. Check compliance against all guidelines

4. Report findings in `file:line` format

## Quick Reference Categories

| Category | Key Rules |
|----------|-----------|
| Accessibility | aria-label on icon buttons, labels on inputs, keyboard handlers |
| Focus States | focus-visible:ring, never outline-none without replacement |
| Forms | autocomplete, correct input types, inline errors |
| Animation | prefers-reduced-motion, transform/opacity only |
| Typography | ellipsis `…`, curly quotes, tabular-nums |
| Performance | virtualize >50 items, lazy loading, preconnect |
| Dark Mode | color-scheme: dark, theme-color meta |
| i18n | Intl.DateTimeFormat, Intl.NumberFormat |

## Usage

When invoked, this skill will:
1. Fetch the latest guidelines via WebFetch
2. Analyze specified files
3. Report violations with file:line references
