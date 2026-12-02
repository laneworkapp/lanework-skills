#!/usr/bin/env python3
"""ask-key.py: the `ask` frontmatter key of a comment (a question), read and written as the spec says.

usage: ask-key.py check <comment file>
       ask-key.py recap <comment file>
       ask-key.py for <comment file>
       ask-key.py emit [--for <handle>]... [--option "<Label>: <text>"]... [--recap]

The spec is the app's Schema/1/ASK.md. Standard library only. Everything between the two TRANSCRIBED markers below is copied
unchanged from the app's stock validator, Schema/1/bin/lanework-validate.py (`# lanework-validate v6`, app commit 7ffdab57d):
its frontmatter splitter, its Yams scalar resolution, its YAML-subset reader and `ask_problems`. So this script reads a comment
exactly as that validator does; the app's conformance vectors (Schema/1/ask-vectors/) pin the two together.

check: one line per fault, `<reason code>\t<instance locator>\t<message>`, the codes the fixed list of ASK.md § Reason codes.
  Exit 0: the comment carries a well-formed `ask`. Exit 1: it carries a malformed one (faults printed). Exit 3: no `ask` key, an
  ordinary comment (nothing printed). Exit 4: the frontmatter cannot be read: one line `unreadable\t<keyword>\t<why>`. Exit 2: usage.
for: the handles `ask.for` names, one per line (strings of handle characters only); nothing for a missing or unreadable key.
recap: exit 1 when the comment's `ask` has options and the last is not the standing Recap option (a skills-only rule), else 0.
emit: prints the writer form of ASK.md § The form, `ask:` and its lines, nothing else: `for:` on its own line (one handle bare
  when it reads back as itself, else double-quoted; several as a flow list), `options:` as a block list of one flow mapping per
  line, each label bare only when it reads back as the same string, each text always double-quoted with JSON escapes. Default
  `for` is `anyone`. `--option` splits at the first colon: the label is everything before it, as given, and the text is the rest
  with leading spaces and tabs dropped (no colon: a label with no text). `--recap` appends the standing option
  `{label: Recap, text: "Explain this in plain terms first"}` when there are options and the last one given is not already it;
  one option given is still `ask-options-one`. Before printing, the value is checked with `ask_problems` and the printed lines
  are read back with the reader and compared. Any fault: the fault lines on stdout, exit 1, no block. Exit 2: usage.
"""

import json
import math
import os
import re
import sys

# ======== TRANSCRIBED from Schema/1/bin/lanework-validate.py v6 (app commit 7ffdab57d), unchanged ========

# MARK: - What can go wrong while reading a file (Frontmatter.Failure)


class FrontmatterFailure(Exception):
    """One reason a file has no frontmatter to validate: the keyword a FAIL line carries, and why."""

    def __init__(self, keyword, message):
        Exception.__init__(self, message)
        self.keyword = keyword
        self.message = message


class YAMLError(Exception):
    """The reader refused the block. Reported as `unparseable-yaml`, the same keyword Yams' refusal gets."""


# MARK: - The frontmatter splitter (Frontmatter.swift, transcribed from FrontmatterDocument.parse)


def lines_of(text):
    """`FrontmatterDocument.lines(of:)` — every line keeps its own terminator, so joining reproduces the text."""
    parts = text.split("\n")
    lines = [part + "\n" for part in parts[:-1]]
    if parts[-1]:
        lines.append(parts[-1])
    return lines


def is_delimiter(line):
    """`FrontmatterDocument.isDelimiter(_:)`: the line is `---` once trailing whitespace is dropped."""
    return line.rstrip() == "---"


def read_document(path):
    """One index.md, read from disk and projected — `Frontmatter.read(contentsOf:)`.

    UTF-8 without a BOM is checked here rather than in the structural pass, because it is the same
    read: the app's hard rule is "files must be UTF-8, no BOM", and a file that fails it has no
    frontmatter to speak of.
    """
    try:
        with open(path, "rb") as handle:
            data = handle.read()
    except OSError:
        raise FrontmatterFailure("not-utf8", "the file could not be read")
    if data[:3] == b"\xef\xbb\xbf":
        raise FrontmatterFailure("byte-order-mark", "the file opens with a UTF-8 byte-order mark")
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise FrontmatterFailure("not-utf8", "the file is not valid UTF-8")
    return parse_document(text)


def parse_document(text):
    """`FrontmatterDocument.parse`, transcribed: line 1 must be a `---` delimiter, the block ends at the
    next one, and the body is ignored entirely."""
    all_lines = lines_of(text)
    if not all_lines or not is_delimiter(all_lines[0]):
        raise FrontmatterFailure("frontmatter-delimiters", "line 1 is not a `---` delimiter")
    closing = None
    for index in range(1, len(all_lines)):
        if is_delimiter(all_lines[index]):
            closing = index
            break
    if closing is None:
        raise FrontmatterFailure(
            "frontmatter-delimiters", "the frontmatter block is never closed by a second `---`"
        )
    yaml_lines = [line.rstrip("\r\n") for line in all_lines[1:closing]]
    try:
        root = Reader(yaml_lines).read_root()
    except YAMLError as error:
        raise FrontmatterFailure("unparseable-yaml", "the frontmatter does not parse: %s" % error)
    # `FrontmatterDocument.parse`'s own three cases: no node and an explicitly null block both read
    # as an empty mapping; anything else that is not a mapping is refused.
    if root is None:
        return {}
    if not isinstance(root, dict):
        raise FrontmatterFailure("frontmatter-not-a-mapping", "the frontmatter block is not a mapping")
    return root


# MARK: - Scalar resolution (Yams' Resolver.default and its constructors, transcribed)

# `Resolver.Rule.bool` / `.int` / `.float` / `.merge` / `.null` / `.timestamp` / `.value`, in the order
# `Resolver.default` consults them. A plain scalar takes the first tag whose pattern matches; a quoted
# scalar is always a string (libYAML marks it `quoted_implicit`, and Yams reads that as `!!str`).
RESOLVER_RULES = (
    ("bool", re.compile(r"^(?:yes|Yes|YES|no|No|NO|true|True|TRUE|false|False|FALSE|on|On|ON|off|Off|OFF)$")),
    (
        "int",
        re.compile(
            r"^(?:[-+]?0b[0-1_]+"
            r"|[-+]?0o?[0-7_]+"
            r"|[-+]?(?:0|[1-9][0-9_]*)"
            r"|[-+]?0x[0-9a-fA-F_]+"
            r"|[-+]?[1-9][0-9_]*(?::[0-5]?[0-9])+)$"
        ),
    ),
    (
        "float",
        re.compile(
            r"^(?:[-+]?(?:[0-9][0-9_]*)(?:\.[0-9_]*)?(?:[eE][-+]?[0-9]+)?"
            r"|\.[0-9_]+(?:[eE][-+][0-9]+)?"
            r"|[-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+\.[0-9_]*"
            r"|[-+]?\.(?:inf|Inf|INF)"
            r"|\.(?:nan|NaN|NAN))$"
        ),
    ),
    ("merge", re.compile(r"^(?:<<)$")),
    ("null", re.compile(r"^(?:~|null|Null|NULL|)$")),
    (
        "timestamp",
        re.compile(
            r"^(?:[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]"
            r"|[0-9][0-9][0-9][0-9]-[0-9][0-9]?-[0-9][0-9]?"
            r"(?:[Tt]|[ \t]+)[0-9][0-9]?"
            r":[0-9][0-9]:[0-9][0-9](?:\.[0-9]*)?"
            r"(?:[ \t]*(?:Z|[-+][0-9][0-9]?(?::[0-9][0-9])?))?)$"
        ),
    ),
    ("value", re.compile(r"^(?:=)$")),
)


def resolve_tag(text):
    for tag, pattern in RESOLVER_RULES:
        if pattern.search(text):
            return tag
    return "str"


def sexagesimal(text, create):
    """Yams' `String.sexagesimal()`: `1:30` is ninety, each `:`-separated part a base-60 digit."""
    negative = text.startswith("-")
    if negative or text.startswith("+"):
        text = text[1:]
    total = create("0")
    for part in text.split(":"):
        digit = create(part)
        if digit is None:
            return None
        total = total * 60 + digit
    return -total if negative else total


def construct_int(text):
    """`Int.construct(from:)` (Constructor.swift, `private_construct`): underscores dropped, a sign,
    the `0x` / `0b` / `0o` / leading-`0` radix prefixes, sexagesimal on a `:`."""
    scalar_with_sign = text.replace("_", "")
    if scalar_with_sign == "0":
        return 0
    negative = scalar_with_sign.startswith("-")
    has_sign = negative or scalar_with_sign.startswith("+")
    sign = "-" if negative else ""
    scalar = scalar_with_sign[1:] if has_sign else scalar_with_sign
    for prefix, radix in (("0x", 16), ("0b", 2), ("0o", 8), ("0", 8)):
        if scalar.startswith(prefix):
            try:
                return int(sign + scalar[len(prefix):], radix)
            except ValueError:
                return None
    if ":" in scalar:
        return sexagesimal(scalar_with_sign, lambda part: _int_or_none(part))
    return _int_or_none(scalar_with_sign)


def _int_or_none(text):
    if not text or not re.match(r"^[-+]?[0-9]+$", text):
        return None
    return int(text)


def _float_or_none(text):
    if not text or not re.match(r"^[-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?$", text):
        return None
    try:
        return float(text)
    except ValueError:
        return None


def construct_double(text):
    """`Double.construct(from:)` (Constructor.swift): the three non-finite spellings, underscores
    dropped, sexagesimal on a `:`, else the plain decimal reading."""
    lowered = text.lower()
    if lowered in (".inf", "+.inf"):
        return math.inf
    if lowered == "-.inf":
        return -math.inf
    if lowered == ".nan":
        return math.nan
    stripped = text.replace("_", "")
    if ":" in stripped:
        return sexagesimal(stripped, _float_or_none)
    return _float_or_none(stripped)


def construct_bool(text):
    """`Bool.construct(from:)`: the lowercased word, three spellings each way."""
    lowered = text.lower()
    if lowered in ("true", "yes", "on"):
        return True
    if lowered in ("false", "no", "off"):
        return False
    return None


def project_plain_scalar(text):
    """**A scalar, by its resolved tag — and the one rule the whole dialect question turns on**
    (`Frontmatter.project(scalar:tag:)`).

    `YAMLValue` constructs a `Date` for a timestamp-tagged scalar. This projects its SOURCE TEXT
    instead: a bare `2026-08-25` names a calendar day and an instant is a different value, a
    distinction a `Date` round-trip destroys, and the emitted `timestamp` definition is a
    `type: string` with Yams' own pattern on it precisely so this side hands it a string.

    Every other case is the app's, clause for clause: a tag whose value will not construct falls
    back to the scalar's text rather than to a failure.
    """
    tag = resolve_tag(text)
    if tag == "null":
        return None
    if tag == "bool":
        value = construct_bool(text)
        return text if value is None else value
    if tag == "int":
        value = construct_int(text)
        if value is not None:
            return value
        value = construct_double(text)
        return text if value is None else value
    if tag == "float":
        value = construct_double(text)
        if value is None or not math.isfinite(value):
            # JSON has no way to write a non-finite number and the app has no use for one, so the
            # source text is the honest projection rather than a number the instance cannot hold.
            return text
        return value
    # `timestamp` projects as its source text; `str`, `merge` and `value` are text already.
    return text


# MARK: - The YAML-subset reader

# What a plain scalar may not begin with (YAML's indicator characters). A value opening with one of
# these was written as something other than a bare sentence, and the ones this reader does not
# read are refused by name rather than read as text.
PLAIN_FORBIDDEN_START = set('-?:,[]{}#&*!|>\'"%@`')

# Double-quoted escapes, `\x`, `\u` and `\U` handled separately.
DOUBLE_QUOTED_ESCAPES = {
    "0": "\0", "a": "\a", "b": "\b", "t": "\t", "\t": "\t", "n": "\n", "v": "\v", "f": "\f",
    "r": "\r", "e": "\x1b", " ": " ", '"': '"', "/": "/", "\\": "\\", "N": "\u0085",
    "_": "\u00a0", "L": "\u2028", "P": "\u2029",
}


def indent_of(line):
    count = 0
    for char in line:
        if char == " ":
            count += 1
        elif char == "\t":
            raise YAMLError("a tab is not indentation")
        else:
            break
    return count


def is_blank_or_comment(line):
    stripped = line.strip()
    return stripped == "" or stripped.startswith("#")


class Reader:
    """Reads the five constructs the app writes — `key: scalar`, flow mappings, flow sequences,
    block mappings, block sequences — plus plain-scalar line folding and quoted scalars.

    The block structure is read line by line by indentation; a flow collection or a quoted scalar
    that runs past its line is read from the joined text of the lines it spans. Duplicate keys are
    refused everywhere except the top level, where the last occurrence wins — the app's own
    tolerance (`FrontmatterDocument.parse`: "Duplicate top-level keys: last one wins"), and only
    there.
    """

    def __init__(self, lines):
        self.lines = lines
        self.index = 0

    # -- Lines

    def next_content(self):
        """The index of the next line that is neither blank nor a comment, or None."""
        index = self.index
        while index < len(self.lines):
            if not is_blank_or_comment(self.lines[index]):
                return index
            index += 1
        return None

    def read_root(self):
        index = self.next_content()
        if index is None:
            return None
        root = self.read_node(0, top_level=True)
        trailing = self.next_content()
        if trailing is not None:
            raise YAMLError("line %d: unexpected content `%s`" % (trailing + 1, self.lines[trailing].strip()))
        return root

    def read_node(self, min_indent, top_level=False):
        """The node starting at the next content line, which must sit at `min_indent` or deeper."""
        index = self.next_content()
        if index is None:
            return None
        line = self.lines[index]
        indent = indent_of(line)
        if indent < min_indent:
            return None
        text = line[indent:]
        if is_sequence_entry(text):
            return self.read_block_sequence(indent)
        if key_span(text) is not None:
            return self.read_block_mapping(indent, top_level)
        self.index = index + 1
        return self.read_inline_value(indent, text, indent - 1)

    # -- Block mappings and sequences

    def read_block_mapping(self, indent, top_level=False):
        ordered = []
        seen = {}
        while True:
            index = self.next_content()
            if index is None:
                break
            line = self.lines[index]
            line_indent = indent_of(line)
            if line_indent < indent:
                break
            if line_indent > indent:
                raise YAMLError("line %d: unexpected indentation" % (index + 1))
            text = line[indent:]
            span = key_span(text)
            if span is None:
                raise YAMLError("line %d: expected a `key:` line, found `%s`" % (index + 1, text))
            key, rest = span
            self.index = index + 1
            if rest.strip() == "" or rest.lstrip().startswith("#"):
                value = self.read_nested_value(indent)
            else:
                value = self.read_inline_value(indent, rest.lstrip(), indent)
            if key in seen:
                if not top_level:
                    raise YAMLError("line %d: duplicate key `%s` inside a nested mapping" % (index + 1, key))
                # **The top-level mapping, last-wins** (`Frontmatter.project(topLevel:)`): one entry per
                # distinct key, carrying the LAST occurrence's value and sitting where that occurrence sits.
                ordered = [pair for pair in ordered if pair[0] != key]
            seen[key] = True
            ordered.append((key, value))
        result = {}
        for key, value in ordered:
            result[key] = value
        return result

    def read_block_sequence(self, indent):
        items = []
        while True:
            index = self.next_content()
            if index is None:
                break
            line = self.lines[index]
            line_indent = indent_of(line)
            if line_indent < indent:
                break
            if line_indent > indent:
                raise YAMLError("line %d: unexpected indentation" % (index + 1))
            text = line[indent:]
            if not is_sequence_entry(text):
                raise YAMLError("line %d: expected a `- ` entry, found `%s`" % (index + 1, text))
            rest = text[1:]
            stripped = rest.lstrip()
            if stripped == "" or stripped.startswith("#"):
                self.index = index + 1
                items.append(self.read_nested_value(indent, same_indent_sequence=False))
                continue
            offset = 1 + (len(rest) - len(stripped))
            column = indent + offset
            if is_sequence_entry(stripped) or key_span(stripped) is not None:
                # `- key: value` opens a block mapping (and `- - x` a sequence) whose indentation is
                # the column the content starts at: the line is re-read as if it began there.
                self.lines[index] = " " * column + stripped
                self.index = index
                items.append(self.read_node(column))
                continue
            self.index = index + 1
            items.append(self.read_inline_value(column, stripped, indent))
        return items

    def read_nested_value(self, owner_indent, same_indent_sequence=True):
        """The value of a `key:` or `-` whose content sits on the following lines, or null."""
        index = self.next_content()
        if index is None:
            return None
        line = self.lines[index]
        line_indent = indent_of(line)
        if line_indent > owner_indent:
            return self.read_node(line_indent)
        # A block sequence may sit at the SAME indentation as the key it is the value of — but a
        # `- ` at a sequence's own indentation is that sequence's next item, never a nested one.
        if same_indent_sequence and line_indent == owner_indent and is_sequence_entry(line[line_indent:]):
            return self.read_block_sequence(line_indent)
        return None

    # -- Inline values: the text after `key: ` or `- `

    def read_inline_value(self, column, text, owner_indent):
        """A value that begins on the current line at `column`; `self.index` is the line after it.

        `owner_indent` is the indentation of the mapping or sequence the value belongs to — a plain
        scalar's continuation lines must be indented deeper than that.
        """
        first = text[0]
        if first in "[{":
            return self.read_flow(text, column)
        if first in "\"'":
            return self.read_quoted(text, column)
        if first in "|>":
            raise YAMLError("a block scalar (`%s`) is outside the dialect this script reads; run scripts/validate-schema.sh" % first)
        if first in "&*!":
            raise YAMLError("an anchor, alias or tag (`%s`) is outside the dialect this script reads; run scripts/validate-schema.sh" % first)
        if first in "%@`":
            raise YAMLError("a value may not begin with `%s`" % first)
        if first == "?":
            raise YAMLError("a complex key (`? `) is outside the dialect this script reads")
        if is_sequence_entry(text):
            raise YAMLError("block sequence entries are not allowed in this context")
        return self.read_plain(text, owner_indent)

    def read_plain(self, text, owner_indent):
        """A plain scalar, folded across the more-indented lines that follow it.

        Line folding is YAML's: each continuation line is joined with one space, and an empty line
        between two of them becomes a newline. A ` #` comment ends the scalar where libYAML ends it:
        the scan stops at the comment, so a more-indented line after one is not a continuation but
        an indentation error, left for the block reader to refuse ("unexpected indentation") — the
        reference's verdict on that shape. A `: ` inside the scalar is libYAML's "mapping values
        are not allowed in this context" — the shape the app rescues at write time and the reference
        validator refuses, so it is refused here too.
        """
        first, commented = split_inline_comment(text)
        pieces = [first]
        while not commented and self.index < len(self.lines):
            line = self.lines[self.index]
            if line.strip() == "":
                # A blank line inside a plain scalar folds to a newline, but only if a continuation
                # follows; trailing blank lines belong to nobody.
                probe = self.index + 1
                while probe < len(self.lines) and self.lines[probe].strip() == "":
                    probe += 1
                if probe < len(self.lines) and not is_blank_or_comment(self.lines[probe]) \
                        and indent_of(self.lines[probe]) > owner_indent:
                    pieces.append("\n" * (probe - self.index))
                    self.index = probe
                    continue
                break
            if line.lstrip().startswith("#"):
                break
            line_indent = indent_of(line)
            if line_indent <= owner_indent:
                break
            # libYAML's plain-scalar scan checks indentation and nothing else at a new line, so a
            # more-indented `- x` or `[x]` is text here, not a collection.
            piece, commented = split_inline_comment(line[line_indent:])
            pieces.append(piece)
            self.index += 1
        folded = fold_plain(pieces)
        if ": " in folded or folded.endswith(":") or "\t:" in folded:
            raise YAMLError("mapping values are not allowed in this context")
        return project_plain_scalar(folded)

    def joined_from(self, first_text, column):
        """The rest of the block from the current line's `column` on, as one string with `\\n`
        between lines — what a flow collection or a quoted scalar that spans lines is read from."""
        return first_text + "".join("\n" + line for line in self.lines[self.index:])

    def consume_lines(self, text, end):
        """Advances past the lines `text[:end]` spans, requiring the rest of the last one to be blank
        or a comment."""
        consumed = text.count("\n", 0, end)
        self.index += consumed
        last_line_end = text.find("\n", end)
        rest = text[end:] if last_line_end < 0 else text[end:last_line_end]
        stripped = rest.strip()
        if stripped and not stripped.startswith("#"):
            raise YAMLError("unexpected content after a value: `%s`" % stripped)

    def read_flow(self, text, column):
        joined = self.joined_from(text, column)
        scanner = FlowScanner(joined)
        value = scanner.read_collection()
        self.consume_lines(joined, scanner.position)
        return value

    def read_quoted(self, text, column):
        joined = self.joined_from(text, column)
        value, end = read_quoted_scalar(joined, 0)
        self.consume_lines(joined, end)
        return value


def is_sequence_entry(text):
    return text == "-" or text.startswith("- ")


def key_span(text):
    """The `(key, rest)` of a `key: rest` line, or None when the line does not open with a key.

    A key is a plain scalar or a quoted one, followed by `:` and a space or the end of the line.
    """
    if text[0] in "\"'":
        try:
            key, end = read_quoted_scalar(text, 0)
        except YAMLError:
            return None
        if end < len(text) and text[end] == ":" and (end + 1 == len(text) or text[end + 1] in " \t"):
            return key, text[end + 1:]
        return None
    if text[0] in PLAIN_FORBIDDEN_START and not (text[0] == "-" and not is_sequence_entry(text)):
        return None
    position = 0
    while True:
        colon = text.find(":", position)
        if colon < 0:
            return None
        if colon + 1 == len(text) or text[colon + 1] in " \t":
            key = text[:colon].rstrip()
            if key == "" or " #" in key:
                return None
            return key, text[colon + 1:]
        position = colon + 1


def split_inline_comment(text):
    """`(text, True)` with its ` #` comment removed, or `(text, False)` when it carries none; a `#`
    glued to text is text. The flag is for `read_plain`: a comment ends a plain scalar."""
    for index in range(len(text)):
        if text[index] == "#" and index > 0 and text[index - 1] in " \t":
            return text[:index].rstrip(), True
    return text.rstrip(), False


def fold_plain(pieces):
    """Joins the lines of a multi-line plain scalar the way YAML folds them: one space between two
    lines, and a run of n blank lines between them becoming n newlines and no space."""
    result = ""
    pending_space = False
    for piece in pieces:
        if piece.startswith("\n"):
            result += piece
            pending_space = False
            continue
        piece = piece.strip()
        if pending_space and piece:
            result += " "
        result += piece
        pending_space = True
    return result.strip()


def read_quoted_scalar(text, start):
    """A single- or double-quoted scalar beginning at `text[start]`, folded across lines the way
    YAML folds a quoted scalar: line breaks become one space, an empty line a newline, and in a
    double-quoted scalar an escaped line break joins with nothing. Returns `(value, end)`."""
    quote = text[start]
    position = start + 1
    pieces = []
    while True:
        if position >= len(text):
            raise YAMLError("found unexpected end of stream inside a quoted scalar")
        char = text[position]
        if char == quote:
            if quote == "'" and position + 1 < len(text) and text[position + 1] == "'":
                pieces.append("'")
                position += 2
                continue
            return "".join(pieces), position + 1
        if char == "\\" and quote == '"':
            position += 1
            if position >= len(text):
                raise YAMLError("found unexpected end of stream inside a quoted scalar")
            escaped = text[position]
            if escaped == "\n":
                # An escaped line break: the break and the next line's leading blanks vanish.
                position += 1
                while position < len(text) and text[position] in " \t":
                    position += 1
                continue
            if escaped in "xuU":
                width = {"x": 2, "u": 4, "U": 8}[escaped]
                digits = text[position + 1:position + 1 + width]
                if len(digits) != width or not re.match(r"^[0-9a-fA-F]+$", digits):
                    raise YAMLError("a `\\%s` escape needs %d hexadecimal digits" % (escaped, width))
                pieces.append(chr(int(digits, 16)))
                position += 1 + width
                continue
            if escaped not in DOUBLE_QUOTED_ESCAPES:
                raise YAMLError("found unknown escape character `\\%s`" % escaped)
            pieces.append(DOUBLE_QUOTED_ESCAPES[escaped])
            position += 1
            continue
        if char == "\n":
            # Folding: trailing blanks on this line and leading blanks on the next are dropped; one
            # break is a space, each further empty line a newline.
            while pieces and pieces[-1] in (" ", "\t"):
                pieces.pop()
            breaks = 0
            while position < len(text) and text[position] in "\n \t":
                if text[position] == "\n":
                    breaks += 1
                position += 1
            pieces.append(" " if breaks == 1 else "\n" * (breaks - 1))
            continue
        pieces.append(char)
        position += 1


class FlowScanner:
    """A flow mapping or sequence, read from one string — the joined lines it spans."""

    FLOW_INDICATORS = ",[]{}"

    def __init__(self, text):
        self.text = text
        self.position = 0

    def skip_space(self):
        while self.position < len(self.text):
            char = self.text[self.position]
            if char in " \t\n\r":
                self.position += 1
            elif char == "#" and (self.position == 0 or self.text[self.position - 1] in " \t\n\r"):
                end = self.text.find("\n", self.position)
                self.position = len(self.text) if end < 0 else end
            else:
                break

    def read_collection(self):
        self.skip_space()
        opener = self.text[self.position]
        if opener == "{":
            return self.read_mapping()
        if opener == "[":
            return self.read_sequence()
        raise YAMLError("expected a flow collection")

    def read_mapping(self):
        self.position += 1
        result = {}
        while True:
            self.skip_space()
            if self.position >= len(self.text):
                raise YAMLError("did not find expected `}`")
            if self.text[self.position] == "}":
                self.position += 1
                return result
            key, explicit = self.read_key()
            self.skip_space()
            if explicit:
                if self.position < len(self.text) and self.text[self.position] in ",}":
                    value = None
                else:
                    value = self.read_value()
            else:
                value = None
            if key in result:
                raise YAMLError("duplicate key `%s` inside a flow mapping" % key)
            result[key] = value
            self.skip_space()
            if self.position < len(self.text) and self.text[self.position] == ",":
                self.position += 1
            elif self.position < len(self.text) and self.text[self.position] == "}":
                continue
            else:
                raise YAMLError("did not find expected `,` or `}`")

    def read_sequence(self):
        self.position += 1
        items = []
        while True:
            self.skip_space()
            if self.position >= len(self.text):
                raise YAMLError("did not find expected `,` or `]`")
            if self.text[self.position] == "]":
                self.position += 1
                return items
            items.append(self.read_value())
            self.skip_space()
            if self.position < len(self.text) and self.text[self.position] == ",":
                self.position += 1
            elif self.position < len(self.text) and self.text[self.position] == "]":
                continue
            else:
                raise YAMLError("did not find expected `,` or `]`")

    def read_key(self):
        """A flow mapping key and whether a `:` followed it. Returns the key's text — a scalar key
        reads as its text whatever it would resolve to, `Node.string`'s own reading."""
        char = self.text[self.position]
        if char == "?":
            raise YAMLError("a complex key (`? `) is outside the dialect this script reads")
        if char in "\"'":
            key, end = read_quoted_scalar(self.text, self.position)
            self.position = end
        elif char in "[{":
            raise YAMLError("a collection is not a key this script reads")
        else:
            key = self.read_plain_text()
        self.skip_space()
        if self.position < len(self.text) and self.text[self.position] == ":":
            self.position += 1
            return key, True
        return key, False

    def read_value(self):
        self.skip_space()
        if self.position >= len(self.text):
            raise YAMLError("found unexpected end of stream inside a flow collection")
        char = self.text[self.position]
        if char in "[{":
            return self.read_collection()
        if char in "\"'":
            value, end = read_quoted_scalar(self.text, self.position)
            self.position = end
            return value
        if char in "|>":
            raise YAMLError("a block scalar is not allowed inside a flow collection")
        if char in "&*!":
            raise YAMLError("an anchor, alias or tag (`%s`) is outside the dialect this script reads; run scripts/validate-schema.sh" % char)
        if char in "%@`?":
            raise YAMLError("a value may not begin with `%s`" % char)
        if char in "]}":
            raise YAMLError("expected a value before `%s`" % char)
        text = self.read_plain_text()
        return project_plain_scalar(text)

    def read_plain_text(self):
        """A plain scalar in flow context: it ends at a flow indicator, at a `:` followed by a blank
        or an indicator, or at a ` #` comment; line breaks inside it fold to one space."""
        start = self.position
        while self.position < len(self.text):
            char = self.text[self.position]
            if char in self.FLOW_INDICATORS:
                break
            if char == ":" and (
                self.position + 1 == len(self.text) or self.text[self.position + 1] in " \t\n\r,[]{}"
            ):
                break
            if char == "#" and self.position > start and self.text[self.position - 1] in " \t\n\r":
                break
            self.position += 1
        raw = self.text[start:self.position]
        if raw.strip() == "":
            raise YAMLError("expected a plain scalar")
        lines = [line.strip() for line in raw.split("\n")]
        return fold_plain([line if line else "\n" for line in lines]) if len(lines) > 1 else raw.strip()


def json_type(value):
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "boolean"
    if isinstance(value, int):
        return "integer"
    if isinstance(value, float):
        return "number"
    if isinstance(value, str):
        return "string"
    if isinstance(value, list):
        return "array"
    return "object"



# MARK: - The `ask` key (Schema/1/ASK.md)

# The label grammar and the text grammar, spelled once; the schema's `ask` definition carries the same two
# patterns (`$` is the end of the string only, see `pattern_matches`).
ASK_LABEL_PATTERN = re.compile(r"^[A-Za-z](?:[^:\r\n]{0,22}[^:\s])?\Z")
ASK_TEXT_PATTERN = re.compile(r"^[^\r\n]*\S[^\r\n]*\Z")


def ask_problems(ask):
    """A comment's `ask` value against the rules `ASK.md` states, as `(reason code, instance locator,
    message)` triples, one per distinct fault. The codes are the fixed list in `ASK.md`; the conformance
    vectors under `Schema/1/ask-vectors/` expect them by name. The schema (`common.json#/$defs/ask`) says what
    its keywords can; this says everything, so a code never depends on which keyword happened to fire."""
    problems = []
    if not isinstance(ask, dict):
        return [("ask-not-a-mapping", "#/ask", "`ask` is %s, not a mapping" % json_type(ask))]
    if "for" not in ask:
        problems.append(("ask-for-missing", "#/ask/for", "`ask` names nobody: it has no `for`"))
    else:
        target = ask["for"]
        if isinstance(target, list):
            if not target:
                problems.append(("ask-for-empty", "#/ask/for", "`for` is an empty list"))
            elif not all(isinstance(item, str) and item.strip() for item in target):
                problems.append(("ask-for-invalid", "#/ask/for", "every handle in `for` must be a non-blank string"))
        elif not (isinstance(target, str) and target.strip()):
            problems.append(("ask-for-invalid", "#/ask/for", "`for` must be a non-blank string or a list of them"))
    options = ask.get("options")
    if "options" not in ask or options == []:
        return problems
    if not isinstance(options, list):
        problems.append(("ask-options-not-a-list", "#/ask/options", "`options` must be a list"))
        return problems
    if len(options) == 1:
        problems.append(("ask-options-one", "#/ask/options", "one option is not a choice: write none, or two or more"))
    seen = {}
    for index, option in enumerate(options):
        here = "#/ask/options/%d" % index
        if not isinstance(option, dict):
            problems.append(("ask-option-not-a-mapping", here, "an option must be a mapping `{label, text}`"))
            continue
        if "label" not in option:
            problems.append(("ask-label-missing", here + "/label", "an option needs a `label`"))
        else:
            label = option["label"]
            if not isinstance(label, str):
                problems.append(("ask-label-not-a-string", here + "/label",
                                 "a label is a string; YAML read this one as %s (write it quoted)" % json_type(label)))
            elif ASK_LABEL_PATTERN.search(label) is None:
                problems.append(("ask-label-invalid", here + "/label",
                                 "a label starts with an ASCII letter, holds no colon or line break, has no padding and is at most 24 characters"))
            else:
                seen.setdefault(label.lower(), []).append(index)
        if "text" not in option:
            problems.append(("ask-text-missing", here + "/text", "an option needs a `text`"))
        else:
            text = option["text"]
            if not isinstance(text, str):
                problems.append(("ask-text-not-a-string", here + "/text",
                                 "text is a string; YAML read this one as %s (write it double-quoted)" % json_type(text)))
            elif ASK_TEXT_PATTERN.search(text) is None:
                problems.append(("ask-text-invalid", here + "/text", "text is one non-empty line"))
    for key in sorted(seen):
        if len(seen[key]) > 1:
            problems.append(("ask-label-duplicate", "#/ask/options/%d/label" % seen[key][1],
                             "labels %s differ only in case" % ", ".join("#%d" % i for i in seen[key])))
    return problems

# ======== end TRANSCRIBED ========

RECAP = ("Recap", "Explain this in plain terms first")
HANDLE_PATTERN = re.compile(r"[A-Za-z0-9_-]+\Z")
BARE_LABEL_PATTERN = re.compile(r"[A-Za-z][A-Za-z0-9_ -]*\Z")


def out(line):
    sys.stdout.buffer.write((line + "\n").encode("utf-8", "surrogateescape"))


def quote(text):
    """A double-quoted YAML string: JSON escaping, plus \\u for the characters YAML will not take raw."""
    dumped = json.dumps(text, ensure_ascii=False)
    return re.sub("[\x7f-\x9f  ﻿￾￿]", lambda m: "\\u%04x" % ord(m.group()), dumped)


def reads_back(text):
    """True when `text` written bare reads back as the same string."""
    try:
        return project_plain_scalar(text) == text
    except Exception:
        return False


def scalar(text, pattern):
    return text if pattern.match(text) and reads_back(text) else quote(text)


def emit_lines(value):
    target = value["for"]
    if isinstance(target, list):
        lines = ["ask:", "  for: [" + ", ".join(scalar(h, HANDLE_PATTERN) for h in target) + "]"]
    else:
        lines = ["ask:", "  for: " + scalar(target, HANDLE_PATTERN)]
    if value.get("options"):
        lines.append("  options:")
        for option in value["options"]:
            lines.append("    - {label: %s, text: %s}" % (scalar(option["label"], BARE_LABEL_PATTERN), quote(option["text"])))
    return lines


def emit(argv):
    handles, options, recap = [], [], False
    i = 0
    while i < len(argv):
        flag = argv[i]
        if flag == "--recap":
            recap = True
            i += 1
            continue
        if flag not in ("--for", "--option") or i + 1 >= len(argv):
            sys.stderr.write("ask-key.py emit: unknown argument or missing value: %s\n" % flag)
            return 2
        if flag == "--for":
            handles.append(argv[i + 1])
        else:
            raw = argv[i + 1]
            if ":" in raw:
                label, text = raw.split(":", 1)
                options.append({"label": label, "text": text.lstrip(" \t")})
            else:
                options.append({"label": raw})
        i += 2
    value = {"for": handles[0] if len(handles) == 1 else (handles or "anyone")}
    if options:
        if recap and len(options) >= 2 and (options[-1].get("label"), options[-1].get("text")) != RECAP:
            options.append({"label": RECAP[0], "text": RECAP[1]})
        value["options"] = options
    problems = ask_problems(value)
    if problems:
        for code, instance, message in problems:
            out("%s\t%s\t%s" % (code, instance, message))
        return 1
    lines = emit_lines(value)
    try:
        back = parse_document("---\n" + "\n".join(lines) + "\n---\n").get("ask")
    except FrontmatterFailure as failure:
        back = failure
    if back != value:
        out("emit-roundtrip\t#/ask\tthe written key does not read back as the value given")
        return 1
    for line in lines:
        out(line)
    return 0


def check(path):
    try:
        document = read_document(path)
    except FrontmatterFailure as failure:
        out("unreadable\t%s\t%s" % (failure.keyword, failure.message))
        return 4
    if "ask" not in document:
        return 3
    problems = ask_problems(document["ask"])
    for code, instance, message in problems:
        out("%s\t%s\t%s" % (code, instance, message))
    return 1 if problems else 0


def recap_last(path):
    try:
        ask = read_document(path).get("ask")
    except FrontmatterFailure:
        return 0
    options = ask.get("options") if isinstance(ask, dict) else None
    if not isinstance(options, list) or not options:
        return 0
    last = options[-1]
    return 0 if isinstance(last, dict) and (last.get("label"), last.get("text")) == RECAP else 1


def for_handles(path):
    try:
        ask = read_document(path).get("ask")
    except FrontmatterFailure:
        return 0
    target = ask.get("for") if isinstance(ask, dict) else None
    for handle in (target if isinstance(target, list) else [target]):
        if isinstance(handle, str) and re.match(r"[A-Za-z0-9_-]+\Z", handle.strip()):
            out(handle.strip())
    return 0


def main(argv):
    if len(argv) == 3 and argv[1] == "recap" and os.path.isfile(argv[2]):
        return recap_last(argv[2])
    if len(argv) == 3 and argv[1] == "for" and os.path.isfile(argv[2]):
        return for_handles(argv[2])
    if len(argv) >= 2 and argv[1] == "emit":
        return emit(argv[2:])
    if len(argv) == 3 and argv[1] == "check":
        if not os.path.isfile(argv[2]):
            sys.stderr.write("ask-key.py: no such file: %s\n" % argv[2])
            return 2
        return check(argv[2])
    sys.stderr.write("usage: ask-key.py check <comment file> | ask-key.py emit [--for <handle>]... [--option \"<Label>: <text>\"]... [--recap]\n")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
