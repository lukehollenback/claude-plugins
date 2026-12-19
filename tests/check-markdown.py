"""Check the repo's Markdown against the writing-style rules (spec §3.4).

- AC-W1: a heading is either Title Case or sentence case punctuated as a sentence.
- AC-W2: paragraphs and list items are soft-wrapped, one line each.

Prints one line per violation and nothing when every file passes. With --fix-wraps,
collapses hard-wrapped paragraphs and list items in place instead.
"""

import pathlib
import re
import sys

# Minor words stay lowercase mid-title. Only articles, coordinating conjunctions and
# prepositions of three letters or fewer (the AP/APA rule; spec Resolved Decisions).
MINOR = {
    "a", "an", "the",
    "and", "but", "or", "nor", "for", "so", "yet",
    "as", "at", "by", "in", "of", "off", "on", "per", "to", "up", "via", "vs", "vs.",
}
# Minor words that are never a phrasal-verb particle or another part of speech, so a
# capital one mid-title is always wrong.
ALWAYS_LOWER = {"a", "an", "the", "and", "but", "or", "nor", "of", "per", "via", "vs", "vs."}


def clean(text):
    text = re.sub(r"`[^`]*`", " ", text)                 # code spans keep their own case
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)  # links read as their text
    text = re.sub(r"^\s*(\d+(\.\d+)*\.?|Step \d+:)\s+", "", text)  # section numbering
    return text.strip()


def words(text):
    return [w for w in re.split(r"[\s/]+", text) if re.search(r"[A-Za-z]", w)]


def own_case(word):
    """True for words that keep their own capitals: iOS, SwiftUI, PostgREST, API."""
    letters = re.sub(r"[^A-Za-z]", "", word)
    return any(c.isupper() for c in letters[1:])


def problems(heading):
    text = clean(heading)
    ws = words(text)
    if not ws:
        return []
    core = [re.sub(r"^[^A-Za-z]+|[^A-Za-z.]+$", "", w) for w in ws]
    first = core[0]
    letters = re.sub(r"[^A-Za-z]", "", text)
    if len(ws) > 1 and letters.isupper():
        return ["all caps is neither Title Case nor sentence case"]
    if text[-1] in ".!?":
        # Sentence case, or a question in either style: only the first word is checked,
        # since proper nouns can't be told from wrongly capitalized words.
        if first[0].islower() and not own_case(first):
            return ["must start with a capital"]
        return []
    found = []
    for i, w in enumerate(core):
        edge = i == 0 or i == len(core) - 1 or ws[i - 1].endswith(":")
        lower = w.lower().rstrip(".") if w.lower() != "vs." else w.lower()
        if own_case(w):
            continue
        if w[0].islower() and (edge or lower not in MINOR):
            found.append(f"'{w}' should be capitalized")
        elif w[0].isupper() and not edge and lower in ALWAYS_LOWER:
            found.append(f"'{w}' should be lowercase")
    if found:
        found.append("or, as sentence case, end it with a period")
    return found


BLOCK_START = re.compile(r"^\s*([-*+]\s|\d+[.)]\s|#{1,6}\s|\||<|>|```|@|---$|\*\*[^*]+\*\*$)")


def blocks(lines):
    """Yield (index, kind) for each line outside frontmatter and code fences.

    kind is "blank", "start" (a line that opens a block: list item, heading, table row,
    HTML, quote, fence, import, rule, or a bold label on its own line), "text" (the first
    line of a paragraph), or "wrap" (a line continuing the paragraph or item above it).
    """
    in_fence = False
    in_front = bool(lines) and lines[0] == "---"
    previous = "blank"
    for i, line in enumerate(lines):
        if in_front:
            if i > 0 and line == "---":
                in_front = False
            continue
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            previous = "blank" if not in_fence else "fence"
            continue
        if in_fence:
            continue
        if not line.strip():
            kind = "blank"
        elif BLOCK_START.match(line):
            kind = "start"
        elif previous in ("text", "start", "wrap") and not previous_is_block_only(lines[i - 1]):
            kind = "wrap"
        else:
            kind = "text"
        previous = kind
        yield i, kind


def previous_is_block_only(line):
    """Lines that can't continue onto the next line: headings, tables, HTML, rules."""
    return bool(re.match(r"^\s*(#{1,6}\s|\||<|---$|@|\*\*[^*]+\*\*$)", line))


def hard_wraps(path):
    lines = path.read_text().splitlines()
    return [i + 1 for i, kind in blocks(lines) if kind == "wrap"]


def fix_wraps(path):
    lines = path.read_text().splitlines()
    out = []
    wraps = {i for i, kind in blocks(lines) if kind == "wrap"}
    for i, line in enumerate(lines):
        if i in wraps:
            out[-1] = out[-1].rstrip() + " " + line.strip()
        else:
            out.append(line)
    text = "\n".join(out) + "\n"
    if text != path.read_text():
        path.write_text(text)


def headings(path):
    in_fence = False
    for n, line in enumerate(path.read_text().splitlines(), 1):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if not in_fence and re.match(r"^#{1,6} ", line):
            yield n, line.lstrip("#").strip()


def main(args):
    fix = "--fix-wraps" in args
    root = pathlib.Path([a for a in args if a != "--fix-wraps"][0])
    for path in sorted(root.rglob("*.md")):
        if ".git" in path.parts:
            continue
        if fix:
            fix_wraps(path)
            continue
        for n in hard_wraps(path):
            print(f"{path.relative_to(root)}:{n}: hard-wrapped line; join it to the line above")
        for n, heading in headings(path):
            issues = problems(heading)
            if issues:
                print(f"{path.relative_to(root)}:{n}: {heading!r}: {'; '.join(issues)}")


if __name__ == "__main__":
    main(sys.argv[1:])
