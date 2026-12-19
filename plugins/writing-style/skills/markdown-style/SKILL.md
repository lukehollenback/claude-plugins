---
name: markdown-style
description: How the user wants Markdown written in any file (READMEs, specs, skills, docs, CLAUDE.md): soft-wrapped paragraphs with no hard line breaks, and arrows instead of colons or dashes to connect a thing to its result. Use whenever you write or edit a Markdown file.
---

# Markdown Style

## Soft Wraps

- Write each paragraph and each list item as one line. Let the editor wrap it. Never hard-wrap at a column width.
- Older files of the user's were hard-wrapped at 100 characters. That doesn't work well with modern tooling, so when you touch such a file, collapse its hard wraps into one line per paragraph and list item. Change only the line breaks in that pass, so the diff is easy to review.
- Code blocks, tables, and frontmatter keep their own line structure.

## Arrows

Use `→` and `←` to connect a thing to its result, meaning, or destination. They read better than a colon or a dash, so prefer them there.

- `Missing config → refuse to start.` rather than `Missing config: refuse to start.`
- `` `FILENAME.md` → included in every project.`` rather than `` `FILENAME.md` - included in every project.``
- `Unmodified → safe to overwrite with the latest template version.`
- A flow of steps: `spec → tests → code → commit`.

Keep a colon where grammar needs one (before a list, in a time, after a label like `Note:`) and in code. Use `←` only when the direction really runs backwards, such as `config ← environment`.

The heading rules are in the `heading-case` skill.
