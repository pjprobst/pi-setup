---
name: practice-reflect
description: Debriefs a hands-on practice attempt and plans retrieval or transfer practice. Use for debrief, reflect, or revisit in a practice repo; not for live hints or for saving the attempt.
---

# Practice reflection

## Debrief

Read the selected active or archived attempt, the revealed requirements, and recorded feedback/checks. If evidence is missing, ask rather than attributing decisions or results. Don't regrade against future requirements. If useful, invite a short learner reflection first: “What changed in your mental model, and what evidence changed it?” If the user wants an immediate debrief, don't block on an answer.

Keep the result specific and proportional. Include:

- **Outcome and evidence:** completed, partial, or unverified against the revealed requirements; actual checks and their limits; independent core work versus assisted. Treat assistance as a separate dimension, not a failure. Mark understanding as demonstrated, developing, or unassessed with evidence; passing tests alone doesn't decide it.
- **What worked / what didn't:** the best decision, highest-impact mistake or missed insight, and what evidence supports each. Separate observed issues from hypothetical failure modes. Identify whether the gap was subject knowledge, procedure, or tool fluency.
- **Mechanism and better approach:** name one important concept; tie it to the learner's artifact, an invariant or assumption, a plausible failure case, and a way to observe it. Include only meaningful out-of-scope considerations. For a partial attempt, avoid spoiling the central insight unless requested.
- **Next training target:** give one task or changed constraint, what the learner should do unaided, and the evidence that would justify increasing difficulty. Note any unanswered reasoning checks.

Normally return the debrief in chat. If asked to persist it, put it in `DEBRIEF.md` alongside the attempt's README. Preserve any existing learner notes and don't touch the learner's solution. If it exists only in chat, `practice-archive` can include it when the conversation is available.

## Revisit (retrieval and transfer)

Use accessible prior attempts and the roadmap, not claimed memory. Pick a consequential gap or stale skill with weak evidence rather than simply the oldest exercise. If there's no history, ask what the learner wants to retain. Start with one closed-notes prediction, reconstruction, or explanation without revealing the old debrief. Then offer a fresh case with one important variable changed. Compare the new reasoning to the old evidence and adjust the next task: repeat with less incidental friction if stuck, change the context if recall is strong, raise difficulty if transfer is demonstrated. Optionally suggest a near-term and later check; don't claim to have scheduled anything. Use `practice-session` for a full new attempt; never overwrite the old one.
