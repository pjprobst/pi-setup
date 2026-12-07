---
name: review-bugbot
description: Review code changes with the Bugbot subagent when available, or directly when unavailable.
---
# Review Bugbot

Use this skill when the user asks to run `/review-bugbot`.

Check availability before launching anything. In Pi, enable `subagent` if needed, then check `subagent({ action: "list", options: { search: "bugbot" } })`. Only an agent named exactly `bugbot` qualifies; the `review-bugbot` skill is not that agent. On a host with a typed Task tool, check that its `subagent_type` enum includes `bugbot`.

If `bugbot` is available and you are not already carrying out a Bugbot review prompt (one with `Full Repository Path:` and `Diff:`), launch exactly one child. In Pi, use `agent: "bugbot"`, `label: "Bugbot"`, `cwd: <repository root>`, `task: <prompt below>`, and `async: false`. In a typed Task tool, use `subagent_type: "bugbot"`, `description: "Bugbot"`, and `run_in_background: false`. Change the background flag only when explicitly asked. For Pi's native read-only `bugbot`, prepare the diff and pass it under `Diff Artifact:` in the task: the child has no shell, GitHub, or write tools. The typed Task tool's Bugbot computes its own diff; do not prepare an artifact for that host.

For Pi, after verifying the checkout, use `git diff --no-ext-diff --no-textconv <merge-base> --` for branch changes or `git diff --no-ext-diff --no-textconv HEAD --` for uncommitted changes. Select the PR's known base ref when provided; otherwise prefer the configured remote's default branch over a stale local copy. Include paths from `git ls-files --others --exclude-standard` as untracked additions for the child to read in the repository. Pass a small patch inline or use a private temporary file outside the repository for a large patch. Omit secrets and explain any omitted material. Remove any temporary file after the child and any allowed retry finish; for a background run keep it until completion.

If no tool offers `bugbot`, or you are already carrying out the review prompt, don't launch a child. Review the diff directly using the same target and scope below. For branch changes compare the merge base with the current working tree, including staged and unstaged changes; for uncommitted changes compare the working tree with HEAD. Include relevant untracked files. Report the results in chat and label an in-place review as a direct review, not as Bugbot output. Neither path posts findings externally unless explicitly requested.

By default, the review subagent infers the repository's actual base branch, such as `main`, when computing `branch changes`. In most cases, do not provide `Base Branch`. Only provide it if you know the current branch or PR should be compared against a specific branch other than the repository's default base branch, such as when you created the current branch from another branch.

Special case: if the user explicitly asks to review a specific PR or branch, make sure that target is checked out before launching the subagent:
- Examples include `github.com/... /review`, `review {link}`, or `review {branch-name}`.
- Resolve the provided PR link, PR number, or branch name to the PR head branch or named branch.
- Check whether the target branch is already the currently checked out local branch. If it is, continue.
- If a different branch is currently checked out, try to switch to the target branch.
- If Git refuses to switch because local files would be overwritten, conflicts need resolution, or another checkout blocker occurs, explain the blocker and ask whether the user wants to stash local changes before retrying.
- Only stash after the user confirms. If the stash succeeds, retry switching to the target branch.
- Review the target only after its branch is checked out locally, whether you launch a child or review directly.

Use this exact prompt shape:

```text
Full Repository Path: <absolute repository path>
Diff: <one of: "branch changes", "uncommitted changes", "natural language">
Base Branch: <only include this line when reviewing branch changes against a known specific base branch>
Diff Artifact: <Pi patch reviews only: inline unified diff or absolute private patch-file path; include any relevant untracked paths>
Change Description: <required only when Diff is "natural language"; list each changed file and what changed in it>
Custom Instructions: <only include this line when the user gave specific review instructions>
```

Default to `branch changes`, which reviews branch changes against the merge-base with the default/base branch, including committed, staged, and unstaged changes. If the user asks to review only uncommitted, local working tree, dirty, or not-yet-committed changes, use `uncommitted changes`.

If the review subagent fails before producing findings, inspect the failure text.

- If the failure is caused by calling the subagent incorrectly, such as a missing `Full Repository Path`, missing `Diff`, wrong prompt shape, or wrong subagent type, correct the invocation and retry it once immediately.
- If the subagent reports it could not compute the diff (for example an empty diff, missing diff metadata, or that it could not compute the diff), retry once with `Diff: natural language`, omitting `Base Branch` and providing a `Change Description`. The subagent will read those files directly. Only use this as a last resort, after the regular diff-based review has failed because the diff could not be computed.

  Write the `Change Description` as one block per changed file: a `<path> (added|modified|deleted|renamed)` header followed by bullet points of what changed. Mention line numbers or ranges inline where they help and you know them (for example `(L40-58)` or `around L120`); they are optional, not required on every bullet. Example:

  ```text
  src/auth/login.ts (modified):
  - rewrote validateSession (L40-58) to check token expiry before the DB lookup
  - removed the fallback that accepted empty tokens

  src/auth/legacy.ts (deleted)

  src/auth/mfa.ts (added):
  - new verifyMfaCode() (L1-30) that calls the TOTP service and rate-limits attempts
  ```
- For any other subagent failure, retry once with the same prompt shape.
- If the same failure persists after the retry, stop. Briefly tell the user that the review subagent could not complete and include the short error or blocker. Do not keep retrying.

After the review finishes, summarize the result:

- If it reports that no diff was found or the diff is empty, tell the user in one sentence that there was no diff to review.
- If it found no issues, say "Bugbot found no bugs" for a subagent review or "Direct review found no issues" for an in-place review.
- If it found issues, print a compact markdown table with one row per finding, sorted by severity (highest first), using exactly these columns: Severity, Location (file:line), Finding. Put the file and line in the location column as `file:line`.

Do not fix findings or rerun review unless the user explicitly asks for that next step.
