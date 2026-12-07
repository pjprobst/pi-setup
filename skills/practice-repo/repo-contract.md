# Practice repo contract

## New repository

```text
README.md           # What this repo is for and how to work through it
ROADMAP.md          # Stages, modes, priorities, evidence of readiness
PROBLEMS.md         # Index of saved attempts, initially empty
PRACTICE.md         # Local workflow and learner settings, not agent installation
# Created as needed:
.practice/active/   # One active attempt (README.md, SESSION.md, and artifacts)
attempts/<slug>/    # Saved README.md, optional DEBRIEF.md, and attempt artifacts
```

- `README.md`: define the goal, link the other files, recommend one first mode and stage, and show explicit requests such as `practice-session: start <mode>`, `practice-session: done`, `practice-reflect: debrief`, `practice-archive: save`. These are conversational examples, not shell commands. Install the companion skills separately; if unavailable, `PRACTICE.md` should still explain the workflow.
- `PRACTICE.md`: record baseline and constraints, allowed/reference help vs. core work, active/archive locations, canonical mode names (or a pointer to them), and routing for `start`, `resume`, `hint`, `explain`, `deeper`, `done`, `debrief`, `revisit`, and `save`. Only the current round is visible. Keep this file safe to commit: omit sensitive personal details.
- `ROADMAP.md`: for each stage include “can do,” representative tasks and advancement evidence. Note prerequisites and optional later depth. Include a mode menu, not future rounds of a live task. One suggested next action is enough to start.
- `PROBLEMS.md`: use exactly `Problem | Mode | Topics | Link`; no placeholder row and no absolute paths or URL prefix for local links. Later rows point to each attempt's `README.md`, relative to the index.
- Active `README.md` holds the original task and revealed rounds, environment or materials, required deliverable and verification. `.practice/active/SESSION.md` is the factual checkpoint: title, canonical mode, stage, current round, status, assistance, verification, and confirmed files belonging to this attempt. It contains no future rounds or solutions. Saved attempts keep the artifact structure; summarize any relevant checkpoint facts in the archive README.
- Git ignore only known generated junk (e.g. relevant build outputs). Don't globally ignore notes, data or unfinished attempts; don't stage them automatically either. Traces or examples must be safe to retain and share. Support compatible existing layouts; use their actual paths, not these defaults.

## Two ways this can look

- **C++ systems:** Start with portable command-line components, then concurrency, Linux I/O, and unfamiliar codebases. A bounded diagnostic log is an implementation task: retain the last N messages and return independent snapshots. Deliver a source file and passing checks; ask the learner to explain what is bounded and what owns the messages. Keep API additions out of the initial prompt.
- **Historical source analysis:** Start by separating direct observations from inferences, then use independent sources, then defend a claim under conflicting evidence. For a first “Source critique” exercise, give a fictional diary excerpt and ask for a short claim supported by two quotes plus an uncertainty. Use a rubric for quotation fidelity, warranted inference, and handling of uncertainty; no compiler, no forced single answer. State that the excerpt is synthetic. Save the annotated excerpt, learner memo, and actual assessment.

Use a changed scenario for transfer: a new bounded resource with a different ownership contract, or a later diary entry with contradictory testimony. Don't expose a reference answer before an independent attempt.
