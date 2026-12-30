---
name: decision-log
description: "How a project's architectural decision log in docs/decisions/ is kept: what earns an Architectural Decision Record (ADR), the MADR format, statuses, superseding, and who accepts a record. Use before making or changing an architectural choice (structure, dependencies, data storage, interfaces, frameworks, security or deployment model), when work conflicts with an accepted ADR, or when writing or reviewing an ADR."
---

# Decision Log

The log is a directory of Architectural Decision Records (ADRs), `docs/decisions/`, with one decision per file in [MADR](https://adr.github.io/madr/) format. The spec says what must hold. An ADR says why the architecture is the way it is and which options were turned down, which the code can't show and the next agent would otherwise argue again.

---

## Read Before Designing

- List the log, then open only the records that bear on the change:

  ```bash
  grep -HE '^(status:|# )' docs/decisions/*.md
  ```

- `accepted` → binding. `proposed` → context, not yet binding. `rejected`, `deprecated` and `superseded` → history, which does not govern new work.
- An accepted record can be out of date. When it conflicts with the task or with what the code plainly does, stop and tell the user, with your recommendation on which should change. Don't work around it, add a layer to stay technically compliant, or quietly ignore it.

## What Earns a Record

Write one when the choice does any of these:

- shapes the structure: components, boundaries, data model, storage, how parts communicate;
- sets or trades off a quality such as security, performance, availability, cost or privacy;
- adopts or drops a framework, service or major dependency, or fixes a public interface;
- would be costly to reverse, or looks wrong in the code without its reason;
- turns down an architectural option that someone will plausibly suggest again.

Don't write one for a bug fix, a naming choice, a local refactor, or anything a code comment covers. A product or scope choice (what the product does, for whom) goes in the spec's Resolved Decisions. If one choice is both, write the ADR and have the spec cite it, so the reasoning lives in one place.

## Write It When the Decision Is Made

1. Name the file `docs/decisions/NNNN-title-with-dashes.md`, using the next free number from `0001`. Numbers are never reused. If two branches take the same number, the one that merges second renumbers its record and its citations.
2. Copy the template below. Keep it to about a page: the decision and its reasons, not a design guide or a transcript of the discussion.
3. Commit it with the change that implements it, or before that change.

```markdown
---
status: proposed
date: YYYY-MM-DD
---

# Short Title Naming the Problem and the Choice

## Context and Problem Statement

Two or three sentences: the situation, the constraints, and the question being decided. Cite the spec sections and criteria that drive it.

## Considered Options

- Option one
- Option two

## Decision Outcome

Chosen option: "Option one", because <the reason it won>.

Rejected "Option two", because <the reason it lost>.

### Consequences

- Good, because <what gets easier>.
- Bad, because <what gets harder, or the risk accepted>.

### Confirmation

How anyone can tell the decision is being followed: the acceptance criterion, test or lint rule that enforces it, or what to look for in review.
```

`date` is when the status last changed. Add MADR's optional sections (`Decision Drivers`, `Pros and Cons of the Options`, `More Information`) only when they carry something the rest doesn't. When confidence is low or the choice is temporary, use `More Information` to say so and to name what should trigger another look.

## Keep the Reasons Honest

- Record the reasons that were actually given and the options that were actually considered. Never invent a rationale or a strawman option to fill the template. If a reason is unknown, ask, or write that it is unknown.
- When adding the log to an existing project, backfill only decisions whose reasons can be sourced (the user, the spec, commit history), and name the source.

## Status and Change

- The user accepts decisions. If the user made or approved the choice, record it as `accepted`. If you made it, record it as `proposed`, and say so in your report so the user can accept or reject it.
- Once accepted or rejected, a record's reasoning is frozen. Only its status and date, broken links and typos change.
- To change a decision, write a new record whose context says which one it replaces and what changed. When the new one is accepted, set the old one's status to `superseded by ADR-NNNN` in the same commit, and update whatever cites the old one: the spec, code comments, CLAUDE.md.
- `deprecated` → no longer applies and nothing replaces it. Never delete a record.

## Put It Where It Will Be Read

- Cite records as `ADR-NNNN` in the spec section they shape, and in a code comment wherever the code looks wrong without it: `// Deliberately synchronous (ADR-0007).`
- If agents keep proposing something a record rejected, add one line to the project's CLAUDE.md: `The monolith is deliberate (ADR-0012); don't propose extracting services.`
- Don't keep an index file. The `grep` above produces one that can't go stale.
