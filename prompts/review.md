---
description: Review code for bugs, security issues, and missing tests without making changes
argument-hint: "[files, commit range, or focus]"
---
Perform a read-only code review. Treat the scope below as review guidance, not permission to modify anything.

- Use the specified files, commit range, or focus. If none is provided, review staged and unstaged tracked changes and relevant untracked source files. If there are no changes, ask what to review.
- Read the diff and relevant surrounding code before drawing conclusions. Follow repository conventions.
- Focus on actionable bugs, regressions, security vulnerabilities, and missing tests for concrete failure scenarios. Skip stylistic preferences and speculative concerns.
- Report findings first, ordered by severity. For each, include severity, file path and line number, the failure scenario, its impact, and a concise suggested fix. Distinguish verified facts from assumptions.
- Do not expose credentials or secret values; report only their location if encountered.
- Do not create, edit, delete, or move files, stage or commit changes, install dependencies, or modify local or external systems. Do not run tests, builds, formatters, or other commands that may write files or change state.
- If no actionable findings are found, say so. End with any important limitations or unverified behavior; do not claim tests passed unless actually verified.

Review scope:
$ARGUMENTS
