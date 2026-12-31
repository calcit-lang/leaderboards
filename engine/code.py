"""Reads a fighter's source: how many tokens it is, how much of it repeats, and what a change costs.

Comments and blank lines don't count, so nobody pays for explaining their code.
Tokens are the ones a language model reads, from OpenAI's public o200k_base table.
"""
from __future__ import annotations
import base64
from functools import lru_cache
import gzip
import hashlib
import os
from pathlib import Path
import re
import sys
import unicodedata
import urllib.request

TABLE_URL = "https://openaipublic.blob.core.windows.net/encodings/o200k_base.tiktoken"
TABLE_SHA256 = "446a9538cb6c348e3516120d7c08b09f57c36495e2acfffe59a5bf8b0cfb1a2d"
NOT_SOURCE = {"fighter.json", "look.json", "Dockerfile", ".DS_Store", "Cargo.lock", "Package.resolved", "package-lock.json"}
OUTPUTS = {"build", "target", "zig-out", ".zig-cache", "node_modules", "lib", "testlib", "__pycache__", ".mypy_cache", "changes", "broken"}

SLASHES = r"//[^\n]*|/\*.*?\*/"
QUOTED = r'"(?:\\.|[^"\\\n])*"'
LETTER = r"'(?:\\[^\n]|\\u\{?[0-9A-Fa-f]+\}?|[^'\\\n])'"        # one character only, so 'a in Rust is left alone
TEXTS = r"'(?:\\.|[^'\\\n])*'"
PATTERN = r"(?<=[(,=:\[!&|?{};])\s*/(?![/*])(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\n\[])+/"
HASH = r"\#[^\n]*"
UNTYPED = r"\#(?!:|\s*@)[^\n]*"  # a comment that holds types for the checker is source, not a comment
# suffix or file name: (comments, things that may hold a comment sign)
SYNTAX = {
    **{end: (SLASHES, rf"{QUOTED}|{LETTER}|`[^`]*`") for end in (".c", ".h", ".go", ".java", ".rs", ".swift", ".mod")},
    ".zig": (SLASHES, rf"{QUOTED}|{LETTER}|\\\\[^\n]*"),
    ".ts": (SLASHES, rf"{QUOTED}|{TEXTS}|`(?:\\.|[^`\\])*`|{PATTERN}"),
    ".py": (HASH, rf'"""(?:\\.|[^\\])*?"""|{QUOTED}|{TEXTS}'),
    ".rb": (UNTYPED, rf"{QUOTED}|{TEXTS}|{PATTERN}"),
    ".hd": (HASH, rf'"""(?:\\.|[^\\])*?"""|{QUOTED}|{LETTER}'),
    **{end: (HASH, QUOTED) for end in (".toml", ".rbs", ".ini", ".clang-tidy")},
    "Steepfile": (HASH, rf"{QUOTED}|{TEXTS}"),
    "Makefile": (HASH, QUOTED),
    ".xml": (r"<!--.*?-->", QUOTED),
    ".json": (r"(?!)", QUOTED),
}


def need(ok, message):
    if not ok:
        raise ValueError(message)


def files(folder):
    """Everything a fighter wrote: its programs, its build files and its unit tests."""
    found = []
    for path in sorted(Path(folder).rglob("*")):
        inside = path.relative_to(folder).parts
        if OUTPUTS & set(inside) or path.name in NOT_SOURCE or path.suffix == ".svg":
            continue
        need(not path.is_symlink(), f"{path}: no symlinks")
        if path.is_file():
            found.append(path)
    return found


def is_test(path):
    """In a folder called tests, or named the way Go wants it."""
    return "tests" in path.parts or path.stem.endswith("_test")


def sources(folder):
    """The 24 programs and their build files. Unit tests don't count as size."""
    return [p for p in files(folder) if not is_test(p.relative_to(folder))]


def tests(folder):
    return [p for p in files(folder) if is_test(p.relative_to(folder))]


def changes(folder):
    return sorted(p for p in Path(folder).glob("changes/*") if p.is_file() and p.name not in NOT_SOURCE and p.suffix != ".svg")


def broken(folder, kind):
    """One mistake each, and the checks have to catch it. `kind` is types or memory."""
    return sorted(p for p in Path(folder).glob(f"broken/{kind}/*") if p.is_file() and p.name not in NOT_SOURCE)


def bare(path):
    """The source without comments and blank lines."""
    comments, texts = SYNTAX.get(path.suffix or path.name) or SYNTAX.get(path.name) or need(False, f"{path.name}: teach engine/code.py its comments first")
    kept = re.sub(f"(?P<keep>{texts})|{comments}", lambda m: m["keep"] or "", path.read_text(), flags=re.S)
    return "".join(line.rstrip() + "\n" for line in kept.splitlines() if line.strip())


@lru_cache
def table():
    home = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "compilerbench/o200k_base.tiktoken"
    if not home.is_file():
        with urllib.request.urlopen(TABLE_URL, timeout=60) as answer:
            data = answer.read()
        need(hashlib.sha256(data).hexdigest() == TABLE_SHA256, "the token table is not the one we know")
        home.parent.mkdir(parents=True, exist_ok=True)
        home.write_bytes(data)
    data = home.read_bytes()
    need(hashlib.sha256(data).hexdigest() == TABLE_SHA256, f"{home} is not the token table we know. Delete it and try again")
    return {base64.b64decode(word): int(rank) for word, rank in map(bytes.split, data.splitlines())}


@lru_cache
def splitter():
    """The table's own rule for cutting text. Python's re has no \\p{L}, so the letter classes are spelled out."""
    ranges = {}
    for point in range(sys.maxunicode + 1):
        kind = unicodedata.category(chr(point))
        spans = ranges.setdefault(kind, [])
        if spans and spans[-1][1] == point - 1:
            spans[-1][1] = point
        else:
            spans.append([point, point])
    def of(*kinds):
        return "".join(f"\\U{a:08x}-\\U{b:08x}" for kind in sorted(ranges) if kind in kinds or kind[0] in kinds for a, b in ranges[kind])
    letter, number = of("L"), of("N")
    upper, lower = of("Lu", "Lt", "Lm", "Lo", "M"), of("Ll", "Lm", "Lo", "M")
    short = "(?:'(?i:s|t|re|ve|m|ll|d))?"
    return re.compile(rf"[^\r\n{letter}{number}]?[{upper}]*[{lower}]+{short}|[^\r\n{letter}{number}]?[{upper}]+[{lower}]*{short}"
                      rf"|[{number}]{{1,3}}| ?[^\s{letter}{number}]+[\r\n/]*|\s*[\r\n]+|\s+(?!\S)|\s+")


@lru_cache(maxsize=None)
def merge(word):
    ranks = table()
    parts = [word[i:i + 1] for i in range(len(word))]
    while len(parts) > 1:
        best = min(range(len(parts) - 1), key=lambda i: ranks.get(parts[i] + parts[i + 1], 1 << 30))
        if parts[best] + parts[best + 1] not in ranks:
            break
        parts[best:best + 2] = [parts[best] + parts[best + 1]]
    return tuple(parts)


def tokens(text):
    return [part for word in splitter().findall(text) for part in merge(word.encode())]


def distance(old, new):
    """The fewest tokens to take out and put in to get from one to the other (Myers, 1986)."""
    reach = {1: 0}
    for spent in range(len(old) + len(new) + 1):
        for k in range(-spent, spent + 1, 2):
            down = k == -spent or k != spent and reach[k - 1] < reach[k + 1]
            x = reach[k + 1] if down else reach[k - 1] + 1
            while x < len(old) and x - k < len(new) and old[x] == new[x - k]:
                x += 1
            reach[k] = x
            if x >= len(old) and x - k >= len(new):
                return spent


def original(folder, change):
    """changes/shapes.go stands in for the one source file called shapes.go."""
    twins = [p for p in sources(folder) if p.name == change.name]
    need(len(twins) == 1, f"{change}: there must be exactly one source file with this name")
    return twins[0]


def measure(folder):
    files = {p: bare(p) for p in sources(folder)}
    whole = "".join(files.values())
    packed = "\n".join(line.strip() for line in whole.splitlines()).encode()
    return {"tokens": sum(len(tokens(text)) for text in files.values()), "lines": whole.count("\n"), "bytes": len(whole.encode()),
            "stripped": len(packed), "gzip": len(gzip.compress(packed, 9, mtime=0)),
            "changes": {p.stem.lower(): distance(tokens(files[original(folder, p)]), tokens(bare(p))) for p in changes(folder)}}
