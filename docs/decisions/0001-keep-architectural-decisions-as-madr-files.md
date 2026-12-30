---
status: accepted
date: 2026-12-30
---

# Keep Architectural Decisions as MADR Files

## Context and Problem Statement

The user wants agents to formally maintain an architectural decision log next to the specs, following current best practice, and suggested something like `docs/decisions.md`. Until now the only home for a settled decision was a spec's Resolved Decisions appendix, which has no statuses and no record of the options turned down. What form should the log take in every project that uses `spec-driven` (spec §5)?

## Considered Options

- One MADR file per decision in `docs/decisions/`
- A single `docs/decisions.md`
- Keep using the spec's Resolved Decisions appendix

## Decision Outcome

Chosen option: "One MADR file per decision in `docs/decisions/`", because an agent can list the titles and statuses and open only the records it needs, each record carries its own status, and parallel branches add files instead of editing the same one. It is also MADR's default location, and one record per decision is what the AWS and Azure guidance describes.

Rejected "A single `docs/decisions.md`", because it has to be loaded whole, grows without limit, and conflicts whenever two branches add a decision.

Rejected "Keep using the spec's Resolved Decisions appendix", because it mixes why the system is built this way into the document that says what must hold. The appendix stays for product and scope choices.

### Consequences

- Good, because a superseded decision stays readable and says in its own file what replaced it.
- Good, because the format is a published one that people and tools already know.
- Bad, because there are now two places for decisions, so agents must tell an architectural choice from a product one.
- Bad, because two branches can take the same number, and the second to merge has to renumber.

### Confirmation

AC-D1 checks the form of this repo's records, and AC-H6 checks that the core rules point every session at the `decision-log` skill.

## More Information

- [MADR](https://adr.github.io/madr/)
- [AWS: ADR process](https://docs.aws.amazon.com/prescriptive-guidance/latest/architectural-decision-records/adr-process.html)
- [Azure Well-Architected: Maintain an ADR](https://learn.microsoft.com/en-us/azure/well-architected/architect-role/architecture-decision-record)
- [Coding Agents Love Decision Records](https://www.oreilly.com/radar/coding-agents-love-decision-records/), the source of the rule that agents stop and question a record that no longer fits.
