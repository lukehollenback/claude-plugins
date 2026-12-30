---
name: learning-loop
description: Where a lesson from this session belongs (cross-project memory, project memory, the project's verify skill, or a proposed change to the user's plugins) and when to offer it. Use when the user corrects how you work, states a preference, when a non-obvious fix or research finding took real effort, or at the end of a substantial task.
---

# Learning Loop

The user wants their tools to improve from working with them. A lesson only helps if it lands in the right place and stays correct, so offer saves; don't make them silently. The user's yes is the review step.

## Where a Lesson Goes

| What you learned | Where it goes |
|---|---|
| A preference the user stated, or a correction to how you work, that applies beyond this project | Cross-project memory |
| A fact or gotcha that only matters in this project | This project's memory |
| A build, test or verification step learned the hard way | This project's `.claude/skills/verify/SKILL.md` |
| An architectural decision and the reason for it | The project's `docs/decisions/` (the `decision-log` skill) |
| A rule or standard that belongs in one of the user's plugins (see below) | A proposed plugin change |
| Something only this conversation needs | Nowhere |

## When a Lesson Is a Plugin Change

Propose a change to the user's plugins (the `lukehollenback/claude-plugins` repo) when:

- the same correction has come up in two or more projects, or a memory note already records it from another project;
- a core rule was broken in a way the rule's wording allowed;
- a standards skill is wrong, stale, or silent on something that kept costing time.

One incident is not a rule. Prefer a memory note until the pattern repeats.

## How to Offer It

- At a natural pause (end of a task, after a correction), say in one or two lines what you would save and where, and ask. Batch several into one ask.
- For a plugin change, don't edit the plugin from another project. Offer one of:
  - a memory note whose first line starts `plugin-candidate:`, naming the plugin and skill it would change and the exact wording you'd propose, which the `review-learnings` skill in the plugins repo picks up later;
  - if the plugins repo is attached to this session, a branch with the change, for the user to review.
- Write each memory note as one fact, with where it came from (project, date) and why it matters.

## When Memory and the Plugins Disagree

Say so and ask which one holds. Don't quietly follow either. The answer is usually a plugin change or a memory note to correct.
