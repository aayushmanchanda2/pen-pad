#!/usr/bin/env python3
"""Fetch a page of Apple's Human Interface Guidelines as Markdown.

Usage:
  python3 hig.py <slug>     e.g. apple-pencil-and-scribble, materials, layout
  python3 hig.py --index    list every page slug with its title
  python3 hig.py --changed-since 2026-12-02
                            list pages Apple changed after that date (refresh the digest for those)

Reads Apple's public JSON for the HIG site (the same data the web page renders),
so the text is always current. Standard library only.
"""
import json
import re
import sys
import urllib.error
import urllib.request

BASE = "https://developer.apple.com/tutorials/data/design/human-interface-guidelines"
SITE = "https://developer.apple.com/design/human-interface-guidelines"


def get(slug):
    url = f"{BASE}.json" if not slug else f"{BASE}/{slug}.json"
    req = urllib.request.Request(url, headers={"User-Agent": "hig-skill"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def inline(items, refs):
    out = []
    for i in items or []:
        t = i.get("type")
        if t == "text":
            out.append(i["text"])
        elif t in ("strong", "emphasis"):
            mark = "**" if t == "strong" else "*"
            out.append(mark + inline(i.get("inlineContent"), refs) + mark)
        elif t == "codeVoice":
            out.append("`" + i["code"] + "`")
        elif t == "reference":
            ref = refs.get(i["identifier"], {})
            title = ref.get("title") or i["identifier"]
            url = ref.get("url", i["identifier"])
            if url.startswith("/"):
                url = "https://developer.apple.com" + url
            out.append(f"[{title}]({url})")
        elif t == "image":
            continue
        elif "inlineContent" in i:
            out.append(inline(i["inlineContent"], refs))
    return "".join(out)


def blocks(items, refs, depth=0):
    lines = []
    pad = "  " * depth
    for b in items or []:
        t = b.get("type")
        if t == "heading":
            lines.append("\n" + "#" * b["level"] + " " + b["text"] + "\n")
        elif t == "paragraph":
            text = inline(b.get("inlineContent"), refs).strip()
            if text:
                lines.append(pad + text + "\n")
        elif t in ("unorderedList", "orderedList"):
            for n, item in enumerate(b.get("items", []), 1):
                mark = f"{n}." if t == "orderedList" else "-"
                body = blocks(item.get("content"), refs, depth + 1).strip()
                lines.append(f"{pad}{mark} {body}")
            lines.append("")
        elif t == "aside":
            body = blocks(b.get("content"), refs).strip().replace("\n", "\n> ")
            lines.append(f"> **{b.get('name') or b.get('style', 'Note')}:** {body}\n")
        elif t == "table":
            rows = b.get("rows", [])
            for r, row in enumerate(rows):
                cells = [blocks(c, refs).strip().replace("\n", " ") for c in row]
                lines.append("| " + " | ".join(cells) + " |")
                if r == 0:
                    lines.append("|" + " --- |" * len(cells))
            lines.append("")
        elif t == "row":
            for col in b.get("columns", []):
                lines.append(blocks(col.get("content"), refs, depth))
        elif t == "links":
            for ident in b.get("items", []):
                ref = refs.get(ident, {})
                lines.append(f"{pad}- {ref.get('title', ident)}")
            lines.append("")
        elif "content" in b:
            lines.append(blocks(b["content"], refs, depth))
    return "\n".join(lines)


def index(quiet=False):
    seen = {}
    docs = {}

    def walk(slug):
        d = get(slug)
        docs[slug] = d
        for ident, ref in d.get("references", {}).items():
            url = ref.get("url", "")
            if "/design/human-interface-guidelines/" in url:
                s = url.rsplit("/", 1)[-1]
                if s and "#" not in s and s not in seen:
                    seen[s] = ref.get("title", s)
        return d

    walk("")
    done = set()
    while len(done) < len(seen):  # follow group pages until no new slugs appear
        for s in [x for x in seen if x not in done]:
            done.add(s)
            try:
                walk(s)
            except Exception:
                pass
    if not quiet:
        for s, title in sorted(seen.items(), key=lambda x: x[0]):
            print(f"{s}\t{title}")
    return seen, docs


def changed_since(day):
    import datetime
    since = datetime.date.fromisoformat(day)
    seen, docs = index(quiet=True)
    for slug in sorted(seen):
        d = docs.get(slug)
        if not d:
            continue
        dates = []
        alert = d.get("metadata", {}).get("customMetadata", {}).get("alert-date")
        if alert:
            dates.append(datetime.date.fromisoformat(alert))
        for m in re.finditer(r"[A-Z][a-z]+ \d{1,2}, \d{4}", json.dumps(d.get("primaryContentSections", []))):
            try:
                dates.append(datetime.datetime.strptime(m.group(0), "%B %d, %Y").date())
            except ValueError:
                pass
        newest = max(dates, default=None)
        if newest and newest > since:
            print(f"{slug}\t{newest}")


def page(slug):
    import io, contextlib
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        _page(slug)
    print(re.sub(r"\n{3,}", "\n\n", buf.getvalue()).strip())


def _page(slug):
    d = get(slug)
    refs = d.get("references", {})
    meta = d.get("metadata", {})
    print(f"# {meta.get('title', slug)}\n")
    print(f"Source: {SITE}/{slug}")
    custom = meta.get("customMetadata", {})
    if custom.get("alert-date"):
        print(f"Last change noted by Apple: {custom['alert-date']}: {custom.get('alert-text', '')}")
    print()
    print(inline(d.get("abstract"), refs) + "\n")
    for sec in d.get("primaryContentSections", []):
        print(blocks(sec.get("content"), refs))
    for sec in d.get("topicSections", []):
        print(f"\n## {sec.get('title', 'Topics')}\n")
        for ident in sec.get("identifiers", []):
            ref = refs.get(ident, {})
            print(f"- {ref.get('title', ident)} ({ref.get('url', '').rsplit('/', 1)[-1]})")


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args or (args[0] == "--changed-since" and len(args) != 2):
        sys.exit(__doc__)
    try:
        if args[0] == "--index":
            index()
        elif args[0] == "--changed-since":
            changed_since(args[1])
        else:
            page(args[0])
    except urllib.error.HTTPError as e:
        sys.exit(f"{e.code} for '{sys.argv[1]}'. Run --index to list slugs.")
