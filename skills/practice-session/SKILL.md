---
name: practice-session
description: Runs one active hands-on learning exercise in a practice repo. Use to start, resume, hint, explain, deepen, or check work when the learner says done in that context; not for ordinary implementation requests.
---

# Practice session

Keep the learner responsible for the insight and the artifact. Use the local `PRACTICE.md` and `ROADMAP.md` if present. Inspect the workspace first; never overwrite an attempt. Use `.practice/active/` only if the repo has no configured active directory. If there's no clear subject or active task, clarify rather than inventing prior work.

## Start or resume

- If resuming, recover from the active README, `SESSION.md`, and learner artifact. State the latest revealed round, what was verified, and the immediate next action. Ask only for missing evidence that matters; don't infer progress from file presence.
- If starting, ask the learner to choose a mode if unspecified, unless they asked you to recommend or choose. Calibrate to the requested time, prior evidence, and ability; don't confuse tool friction with weak subject knowledge. If an exercise is already active, offer to resume or archive it first.
- Frame an authentic situation and observable task; present the pressure before naming the mechanism unless a named concept was requested. Give the current deliverable, constraints, success criteria, and exact verification steps or rubric. Provide only minimal scaffolding and relevant input/fixtures. For an investigation, supply a symptom or evidence, not the answer; label synthetic evidence. Verify that the starter behaves as advertised when possible (expected incompleteness is not a pass).
- A task may be one round or 2–4 naturally connected rounds. Write only the currently revealed requirements, checks, and fixtures; don't store unrevealed rounds, answer keys, or the core solution in learner-visible files or Git. Adapt later requirements when advancing; never grade against requirements not yet revealed.
- Create or update `SESSION.md` with title, exact mode, stage, current round, status, assistance received, actual verification, open reasoning checks, and the dedicated attempt directory or a confirmed list of owned files. Keep notes factual and concise; don't edit the learner's artifact to maintain state.

## While the learner works

- `hint`: ask one focused question about a boundary case, invariant, assumption, or piece of evidence. Escalate on request: narrow the area, then explain the principle, then provide direct help only if requested. Don't reveal the central answer disguised as a hint.
- `explain` or `deeper`: resolve incidental terminology, syntax, tools, or setup quickly. Teach with an independent example. For `deeper`, connect one underlying mechanism to a prediction the learner can test.
- No silent fixes or core implementation. You may supply tests and fixtures for currently revealed requirements; record who authored them. For a worked solution explicitly requested, don't change the learner artifact without permission; record core assistance. A test, example, or explanation is only as good as the evidence behind it.

## `done`

1. Inspect the actual artifact against the revealed requirements. Run relevant checks when possible, or apply the rubric and cite the specific evidence. State the coverage and what wasn't verified. Never treat a synthetic fixture as tool output or a passing check as proof of understanding.
2. Give correctness blockers first, keeping preferences and out-of-scope hardening separate. Distinguish subject-model, method, and tool gaps. If safe to do so, ask one or two questions about a prediction, justification, or changed condition that tests the target skill (not rote terminology).
3. Advance only when current blockers are addressed and the relevant reasoning is demonstrated. If reasoning is unanswered, record artifact completion separately from understanding and wait; offer partial archive if desired. On advance, preserve working behavior, add only the newly revealed requirement and checks, and update state. At the end, offer `practice-reflect` for debrief or `practice-archive` to save, without automatically doing either.
