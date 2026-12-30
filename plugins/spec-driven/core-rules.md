# Development Rules

These are the user's rules, from the spec-driven plugin. They apply to every project the user works on. A project's own CLAUDE.md adds to them; where it contradicts them, ask the user which one holds.

## Spec, Then Tests, Then Code, Then Commit

- Spec-driven development is required unless the user has explicitly said a project can skip it.
- The spec in `docs/specs/` is the single source of truth: what the user does (stories and flows) and what must hold (acceptance criteria). Every change assesses it first, bug fixes included: new behavior adds or amends acceptance criteria before the code changes, and a bug fix records whether the spec was wrong, silent, or simply unimplemented. The format is in the `spec-standards` skill.
- Tests verify the spec, not the implementation. Every acceptance criterion has at least one test, and the test's name or a comment carries the criterion's id.
- All tests pass before a commit. Commit after each logical change, one change per commit, so rolling back is easy and a pull request reads as a clear log. The message says why.

## Architectural Decisions

- `docs/decisions/` holds the architectural decision log, one record (ADR) per file. Before designing a change, read the records that bear on it. An accepted record is binding; if it no longer fits, stop and raise it with the user instead of working around it.
- A choice that shapes the architecture or would be costly to reverse gets a record, committed with the change. The user accepts it. The format, and what earns a record, are in the `decision-log` skill.

## Tests Are Sacred

- A failing test is never skipped, marked `.only`, commented out, weakened or deleted to get a green run.
- A failing test means the code, the test, or the spec is wrong. Decide which one explicitly and say so.
- Tests are deterministic, independent and fast: clocks, randomness and I/O are injected. Prefer real implementations, then fakes, then stubs; mocks are a last resort.

## Engineering

- Fail fast. A missing dependency, missing config or unexpected API shape is a clear error, never a silent fallback. Don't code around something that's required, and don't add a fallback for functionality that just has to work.
- Search the codebase before creating a helper or pattern, and extend what exists.
- Modules talk through documented, contractual interfaces. When an interface changes, the spec and tests change first.
- No dead code, commented-out code or compatibility shims. Validate at boundaries and trust internals.
- `.gitignore` is kept current before each commit, including when dependencies are added or removed: build output, dependencies, `.env*`, IDE and OS files. A committed secret or binary is hard to remove completely.
- When the Context7 MCP server is available, use it for library and API documentation, code generation, and setup or configuration steps, instead of relying on memory.

## Documentation

- Code, specs and docs are written for AI coding agents first and humans second: explicit, greppable, and cross-referenced by spec section and criterion id.
- Documentation is part of every change. Don't duplicate it; reference what exists.
- Sentences end with periods, in code comments and commit messages too.

## Verification

- Each project keeps `.claude/skills/verify/SKILL.md`: how to build, test and runtime-verify a change in this project. Read it before verifying, and update it whenever a step is learned the hard way. If it is missing, create it.

## Learning

- The `learning-loop` skill says what to remember, where, and when to propose a change to these rules.
