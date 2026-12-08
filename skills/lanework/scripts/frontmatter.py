#!/usr/bin/env python3
"""frontmatter.py: the one gate on a board file's frontmatter. It accepts the shape the app and the guide write and refuses the rest,
and it reads an accepted file's values as the app's validator does.

usage: frontmatter.py check <file>...   nothing for a file in the written form; one line `<path>:<line>: <rule>: <the written form>`
                                        per refused file. Exit 0 all accepted, 1 one or more refused, 2 usage or a file that cannot be read.
       frontmatter.py spans <file>      each top-level key, `<key>\t<first line>\t<last line>` (file lines, line 1 the opening `---`).
                                        A refused file: its refusal line, exit 1.
       frontmatter.py values <file>     the frontmatter as JSON, read as the validator reads it. A refused file: its refusal line, exit 1.
       frontmatter.py rules             each rule id and its written form, tab-separated.
       frontmatter.py set <file> <key> <json>   the splice: the top-level key set to the JSON value in the compact form (emit_key), every
                                        other line byte for byte; a key the file lacks goes in above `created`/`modified`. A refused
                                        file, before or after: its refusal line, exit 1, nothing written. Not one JSON value: exit 2.
       frontmatter.py drop <file> <key>  the splice: the key's lines dropped, the same way.
       frontmatter.py quote [--plain] <text>...   each text as the one quoting function writes it (quote), one per line; --plain lets
                                        it stay bare where it reads back as itself. A text that is not UTF-8: exit 1.
Exit 2, the usage line on stderr: no command, an unknown command or flag, or the wrong number of files for it. Exit 2 also for a file
that cannot be read (named on stderr), for every command.

Standard library only. Python callers load it by path (importlib) and call gate(bytes), read_values(path), quote(text), emit_key(key,
value), splice(bytes, edits), splice_file(path, edits), replace_file(path, bytes); bash calls the lib.sh wrappers (fm_gate, fm_spans,
fm_json, and the readers and writers built on them).

Writing: quote() is the one quoting function; every string a script writes into frontmatter goes through it (lib.sh yaml_quote,
yaml_scalar, title_str, and heal-board.py's emit_str where lib.sh loads it to write). splice() sets or drops a top-level key by its span,
every other line byte for byte, and the result goes back through the gate before replace_file() renames a staged copy over the file:
refused there, nothing is written.

Accepted, all of it: UTF-8, no byte-order mark; line 1 `---`, a later line `---` closing the frontmatter; from line 1 through that
`---`, every line end LF or every one CRLF (the body is not judged), no raw character YAML refuses (a C0 or C1 control but tab
and U+0085, DEL, U+FFFE, U+FFFF: an escape inside double quotes instead). A top-level line is a bare key at column 0, `:` straight after it, then one or more spaces and a value, or nothing (a block
below it, or null). A value is a plain, double-quoted or single-quoted scalar, or a `{...}` or `[...]` whole on its line. A scalar
may fold onto the lines below it, each indented deeper than its key or dash: the app's older writer wrapped long titles at about 80
columns and single-quoted some (owner ruling, 2026-12-06). A block is two spaces a level: `subkey: value` lines or `- ` items, an item
a value or a map opening on its dash line. Flow or block, at any length: layout is the heal's. No key twice in one mapping. The gate
judges syntax only: a retired spelling in accepted syntax passes.

Refused, one rule id each (RULES below). The line rules come first; then the TRANSCRIBED reader reads each top-level key's span, and
a span it refuses is `unreadable` at the key's line, so an accepted file always reads as the validator reads it.

Everything between the two TRANSCRIBED markers is copied byte for byte from work/scripts/ask-key.py, itself unchanged from the
app's stock validator (`lanework-validate`, version 15); tests/smoke.sh sec_shape holds the two copies equal.
"""

import math
import os
import re
import sys
import unicodedata

# json, shutil and tempfile are imported where they are used: every script start loads this module, and most never write a file or JSON.

# ======== TRANSCRIBED from Schema/1/bin/lanework-validate.py version 15 (app commit a9e0488fc), unchanged ========

# MARK: - What can go wrong while reading a file (Frontmatter.Failure)


class FrontmatterFailure(Exception):
    """One reason a file has no frontmatter to validate: the keyword a FAIL line carries, and why."""

    def __init__(self, keyword, message):
        Exception.__init__(self, message)
        self.keyword = keyword
        self.message = message


class YAMLError(Exception):
    """The reader refused the block. Reported as `unparseable-yaml`, the same keyword Yams' refusal gets."""


class DialectError(YAMLError):
    """A construct the app reads and this script does not: reported as `outside-dialect`."""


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
    return line.rstrip(u"\t\n\x0b\x0c\r\x85\u0020\u00a0\u1680\u2000\u2001\u2002\u2003\u2004\u2005"
                       u"\u2006\u2007\u2008\u2009\u200a\u2028\u2029\u202f\u205f\u3000") == "---"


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


def refused_raw(char):
    """A character libYAML's reader refuses unescaped: the C0 controls but tab, LF and CR, DEL, the C1
    controls but U+0085, a surrogate, U+FFFE and U+FFFF (`yaml_parser_update_buffer`). Yams fails the
    whole block on one, so the script does too, naming its line in the file."""
    code = ord(char)
    return (
        (code < 0x20 and code not in (0x09, 0x0A, 0x0D))
        or (0x7F <= code <= 0x9F and code != 0x85)
        or 0xD800 <= code <= 0xDFFF
        or code in (0xFFFE, 0xFFFF)
    )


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
    for number, line in enumerate(yaml_lines, 2):
        refused = next((char for char in line if refused_raw(char)), None)
        if refused is not None:
            raise FrontmatterFailure(
                "unparseable-yaml",
                "the frontmatter does not parse: a raw U+%04X on line %d of the file, which YAML refuses"
                % (ord(refused), number),
            )
    try:
        root = Reader(yaml_lines).read_root()
    except DialectError as error:
        raise FrontmatterFailure("outside-dialect", str(error))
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
    stripped = line.strip(" \t")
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
            raise YAMLError("line %d: unexpected content `%s`" % (trailing + 1, self.lines[trailing].strip(" \t")))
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
            if rest.strip(" \t") == "" or rest.lstrip(" \t").startswith("#"):
                value = self.read_nested_value(indent)
            else:
                value = self.read_inline_value(indent, rest.lstrip(" \t"), indent)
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
            stripped = rest.lstrip(" \t")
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
            raise DialectError("a block scalar (`%s`) is outside the YAML this script reads. The app reads it, but nothing in this file was checked: write the value as one double-quoted line to check it" % first)
        if first in "&*!":
            raise DialectError("an anchor, alias or tag (`%s`) is outside the YAML this script reads. The app reads it, but nothing in this file was checked: write the value as one double-quoted line to check it" % first)
        if first in "%@`":
            raise YAMLError("a value may not begin with `%s`" % first)
        if first == "?":
            raise DialectError("a complex key (`? `) is outside the YAML this script reads. The app reads it, but nothing in this file was checked: write the key as a plain or quoted scalar to check it")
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
            if line.strip(" \t") == "":
                # A blank line inside a plain scalar folds to a newline, but only if a continuation
                # follows; trailing blank lines belong to nobody.
                probe = self.index + 1
                while probe < len(self.lines) and self.lines[probe].strip(" \t") == "":
                    probe += 1
                if probe < len(self.lines) and not is_blank_or_comment(self.lines[probe]) \
                        and indent_of(self.lines[probe]) > owner_indent:
                    pieces.append("\n" * (probe - self.index))
                    self.index = probe
                    continue
                break
            if line.lstrip(" \t").startswith("#"):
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
        stripped = rest.strip(" \t")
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
            key = text[:colon].rstrip(" \t")
            if key == "" or " #" in key:
                return None
            return key, text[colon + 1:]
        position = colon + 1


def split_inline_comment(text):
    """`(text, True)` with its ` #` comment removed, or `(text, False)` when it carries none; a `#`
    glued to text is text. The flag is for `read_plain`: a comment ends a plain scalar."""
    for index in range(len(text)):
        if text[index] == "#" and index > 0 and text[index - 1] in " \t":
            return text[:index].rstrip(" \t"), True
    return text.rstrip(" \t"), False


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
        piece = piece.strip(" \t")
        if pending_space and piece:
            result += " "
        result += piece
        pending_space = True
    return result.strip(" \t\n")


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
                # Exactly `width` ASCII digits: `re.match` with `$` let a line break end them.
                if not re.fullmatch(r"[0-9a-fA-F]{%d}" % width, digits):
                    raise YAMLError("a `\\%s` escape needs %d hexadecimal digits" % (escaped, width))
                code = int(digits, 16)
                if 0xD800 <= code <= 0xDFFF or code > 0x10FFFF:
                    raise YAMLError("found invalid Unicode character escape code `\\%s%s`" % (escaped, digits))
                pieces.append(chr(code))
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
            raise DialectError("a complex key (`? `) is outside the YAML this script reads. The app reads it, but nothing in this file was checked: write the key as a plain or quoted scalar to check it")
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
            raise DialectError("an anchor, alias or tag (`%s`) is outside the YAML this script reads. The app reads it, but nothing in this file was checked: write the value as one double-quoted line to check it" % char)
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
        if raw.strip(" \t\n\r") == "":
            raise YAMLError("expected a plain scalar")
        lines = [line.strip(" \t") for line in raw.split("\n")]
        return fold_plain([line if line else "\n" for line in lines]) if len(lines) > 1 else raw.strip(" \t\n\r")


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
            elif not all(isinstance(item, str) and ask_non_blank(item) for item in target):
                problems.append(("ask-for-invalid", "#/ask/for", "every handle in `for` must be a non-blank string"))
        elif not (isinstance(target, str) and ask_non_blank(target)):
            problems.append(("ask-for-invalid", "#/ask/for", "`for` must be a non-blank string or a list of them"))
    if "options" in ask:
        problems.extend(ask_option_problems(ask["options"], "#/ask/options"))
    if "parts" in ask:
        problems.extend(ask_part_problems(ask["parts"], "options" in ask))
    return problems


# The most parts a question holds (`ASK.md` ▸ `parts`): more is a document, not a question.
ASK_MAX_PARTS = 4


def ask_part_problems(parts, beside_options):
    """A multi-part question's `parts` (`ASK.md` version 2): the list, each part's title, and each part's
    options by the option rules under their own codes, at the part's own locator."""
    problems = []
    if beside_options:
        problems.append(("ask-parts-with-options", "#/ask/parts", "a question carries `options` or `parts`, never both"))
    if not isinstance(parts, list):
        problems.append(("ask-parts-not-a-list", "#/ask/parts", "`parts` must be a list"))
        return problems
    if not parts:
        problems.append(("ask-parts-empty", "#/ask/parts", "`parts` is an empty list: write one to four parts"))
    if len(parts) > ASK_MAX_PARTS:
        problems.append(("ask-parts-too-many", "#/ask/parts",
                         "a question holds at most %d parts; it has %d" % (ASK_MAX_PARTS, len(parts))))
    seen = {}
    for index, part in enumerate(parts):
        here = "#/ask/parts/%d" % index
        if not isinstance(part, dict):
            problems.append(("ask-part-not-a-mapping", here, "a part must be a mapping `{title, options}`"))
            continue
        if "title" not in part:
            problems.append(("ask-part-title-missing", here + "/title", "a part needs a `title`"))
        else:
            title = part["title"]
            if isinstance(title, str) and ask_is_text(title):
                seen.setdefault(ask_fold_title(title), []).append(index)
            else:
                problems.append(("ask-part-title-invalid", here + "/title", "a part's title is one non-empty line of text"))
        # Unlike a whole question's, a part's options are never absent or empty: it would ask nothing.
        if "options" not in part or part["options"] == []:
            problems.append(("ask-part-options-missing", here + "/options", "a part needs two or more options"))
        else:
            problems.extend(ask_option_problems(part["options"], here + "/options"))
    for key in sorted(seen):
        if len(seen[key]) > 1:
            problems.append(("ask-part-title-duplicate", "#/ask/parts/%d/title" % seen[key][1],
                             "titles %s are the same after trim and case folding" % ", ".join("#%d" % i for i in seen[key])))
    return problems


# The whitespace every ask rule judges by (`for`, a label's last character, `text`, a part's title): the app's
# Swift set (`CharacterSet.whitespacesAndNewlines`), spelled out, since neither `str.isspace` nor `str.strip`
# nor the categories match it. Python's set adds U+001C-U+001F and lacks U+200B, which Swift counts as whitespace.
ASK_BLANKS = frozenset(u"\t\n\x0b\x0c\r\x85\u0020\u00a0\u1680\u2000\u2001\u2002\u2003\u2004\u2005"
                       u"\u2006\u2007\u2008\u2009\u200a\u200b\u2028\u2029\u202f\u205f\u3000")


def ask_non_blank(value):
    """The value holds a character outside the app's whitespace set."""
    return any(character not in ASK_BLANKS for character in value)


def ask_is_text(text):
    """`text`, and a part's title, is one line holding something besides whitespace, by the app's own
    whitespace set (`AskKey.isText`)."""
    if "\r" in text or "\n" in text:
        return False
    return ask_non_blank(text)


def ask_is_label(label):
    """`AskKey.isLabel`: the first character an ASCII letter; a single character passes; otherwise at most 24
    characters, the last neither `:` nor whitespace by the app's set, and no `:`, CR or LF after the first."""
    if not label or not (u"A" <= label[0] <= u"Z" or u"a" <= label[0] <= u"z"):
        return False
    if len(label) == 1:
        return True
    if len(label) > 24:
        return False
    if label[-1] == u":" or label[-1] in ASK_BLANKS:
        return False
    return not any(character in u":\r\n" for character in label[1:])


# The 40 capitals Unicode 14 added, with their lowercase (15.0 added none): Python 3.9 carries Unicode 13
# tables and leaves them as they are. A newer Python has lowered them before this table is read.
ASK_LOWER_14 = {0x2C2F: 0x2C5F}
ASK_LOWER_14.update((code, code + 1) for code in (0xA7C0, 0xA7D0, 0xA7D6, 0xA7D8))
ASK_LOWER_14.update((code, code + 0x27) for first, last in
                    ((0x10570, 0x1057A), (0x1057C, 0x1058A), (0x1058C, 0x10592), (0x10594, 0x10595))
                    for code in range(first, last + 1))


def ask_fold(text):
    """Case folding as the app's Swift does it: lowered one character at a time, so a final sigma folds as
    any other sigma (`str.lower` on the whole string would apply the context rule Swift's `lowercased` does
    not). Then NFC: Swift compares strings by canonical equivalence, so a composed `é` and `e` with a
    combining acute fold to one key. Every letter Unicode 15.0 lowers is lowered, whichever tables Python has."""
    return unicodedata.normalize("NFC", "".join(character.lower().translate(ASK_LOWER_14) for character in text))


def ask_fold_title(title):
    """Two titles compare after trim and case folding: trimmed of the app's whitespace set (`ASK_BLANKS`)
    rather than `str.strip`'s, then folded as a label is (`ask_fold`)."""
    start, end = 0, len(title)
    while start < end and title[start] in ASK_BLANKS:
        start += 1
    while end > start and title[end - 1] in ASK_BLANKS:
        end -= 1
    return ask_fold(title[start:end])


def ask_option_problems(options, base):
    """One list of options, a whole question's or a part's, by the option rules. `[]` asks nothing and is
    the caller's call; labels are unique within this list alone."""
    problems = []
    if options == []:
        return problems
    if not isinstance(options, list):
        problems.append(("ask-options-not-a-list", base, "`options` must be a list"))
        return problems
    if len(options) == 1:
        problems.append(("ask-options-one", base, "one option is not a choice: write none, or two or more"))
    seen = {}
    for index, option in enumerate(options):
        here = "%s/%d" % (base, index)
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
            elif not ask_is_label(label):
                problems.append(("ask-label-invalid", here + "/label",
                                 "a label starts with an ASCII letter, holds no colon or line break, has no padding and is at most 24 characters"))
            else:
                seen.setdefault(ask_fold(label), []).append(index)
        if "text" not in option:
            problems.append(("ask-text-missing", here + "/text", "an option needs a `text`"))
        else:
            text = option["text"]
            if not isinstance(text, str):
                problems.append(("ask-text-not-a-string", here + "/text",
                                 "text is a string; YAML read this one as %s (write it double-quoted)" % json_type(text)))
            elif not ask_is_text(text):
                problems.append(("ask-text-invalid", here + "/text", "text is one non-empty line"))
    for key in sorted(seen):
        if len(seen[key]) > 1:
            problems.append(("ask-label-duplicate", "%s/%d/label" % (base, seen[key][1]),
                             "labels %s differ only in case" % ", ".join("#%d" % i for i in seen[key])))
    return problems

# ======== end TRANSCRIBED ========


# MARK: - The gate: the written form, or a refusal by rule id and file line

# Each rule id and the written form its refusal message shows. tests/fixtures/shape/ holds a refused fixture for each.
RULES = (
    ("not-utf8", "every byte UTF-8"),
    ("byte-order-mark", "the file opens with `---`, no byte-order mark"),
    ("frontmatter-delimiters", "`---` on line 1 and a later `---` line closing the frontmatter"),
    ("mixed-line-ends", "every line ending LF, or every one CRLF"),
    ("raw-character", "a control character, U+FFFE or U+FFFF written as an escape inside double quotes: `\"a\\u001Cb\"`"),
    ("blank-line", "no blank line inside the frontmatter"),
    ("tab-indent", "two spaces a level, no tab"),
    ("indent", "two spaces a level: a block one level below its key, items included"),
    ("comment", "no `#` comment in the frontmatter: a `#` in text goes inside double quotes"),
    ("quoted-key", "the key bare: `key: value`"),
    ("blank-before-colon", "the colon straight after the key: `key: value`"),
    ("no-blank-after-colon", "a space after the colon: `key: value`"),
    ("single-quoted", "double quotes inside `{...}` and `[...]`: `{key: \"text\"}`"),
    ("block-scalar", "one double-quoted line, `\\n` for a line break: `key: \"one\\ntwo\"`"),
    ("anchor-alias-tag", "the value written out, no `&`, `*` or `!`"),
    ("question-key", "a bare key: `key: value`, no `? `"),
    ("repeated-key", "each key once in its mapping"),
    ("continued-value", "close each quote, on its line or a folded line deeper than its key, and each `{...}` or `[...]` on its key's line"),
    ("bad-escape", "YAML escapes only inside double quotes, each naming a character (no surrogate `\\uD800`): `\\\\` for a backslash"),
    ("stray-text", "`key: value` lines, and `- ` items in a block below a key"),
    ("unreadable", "a value the validator reads: text holding `: ` or opening with an indicator goes inside double quotes"),
)
WRITTEN = dict(RULES)


class Refused(Exception):
    """A file outside the written form: the rule id and the file line (line 1 is the opening `---`)."""

    def __init__(self, rule, line):
        Exception.__init__(self, "%d: %s" % (line, rule))
        self.rule = rule
        self.line = line


def is_item(text):
    return text == "-" or text.startswith("- ")


def quoted_end(text, start, quote, line):
    """The index after the closing quote of a quoted scalar whose text runs from `text[start]`, or None when the line ends inside it.
    Escapes are checked as the reader decodes them: `\\` escapes in double quotes (one at the line's end joins the next line), `''` in single."""
    i = start
    while i < len(text):
        char = text[i]
        if char == quote:
            if quote == "'" and i + 1 < len(text) and text[i + 1] == "'":
                i += 2
                continue
            return i + 1
        if char == "\\" and quote == '"':
            if i + 1 >= len(text):
                return None   # an escaped line break
            escaped = text[i + 1]
            if escaped in "xuU":
                width = {"x": 2, "u": 4, "U": 8}[escaped]
                digits = text[i + 2:i + 2 + width]
                if len(digits) != width or not re.match(r"^[0-9a-fA-F]+$", digits):
                    raise Refused("bad-escape", line)
                code = int(digits, 16)
                if 0xD800 <= code <= 0xDFFF or code > 0x10FFFF:
                    raise Refused("bad-escape", line)   # no character: the validator's reader refuses it
                i += 2 + width
                continue
            if escaped not in DOUBLE_QUOTED_ESCAPES:
                raise Refused("bad-escape", line)
            i += 2
            continue
        i += 1
    return None


def double_quoted_end(text, start, line):
    """The index after a double-quoted scalar opening at `text[start]` inside a flow collection, closed on this line."""
    end = quoted_end(text, start + 1, '"', line)
    if end is None:
        raise Refused("continued-value", line)
    return end


def after_value(text, end, line):
    """What may follow a closed quoted scalar or flow collection on its line: blanks only."""
    rest = text[end:]
    if rest.strip() == "":
        return
    if rest[0] in " \t" and rest.lstrip().startswith("#"):
        raise Refused("comment", line)
    raise Refused("stray-text", line)


def scalar_start(char, text, i, line):
    """The indicators a scalar may not open with, outside quotes, each to its rule."""
    if char == "'":
        raise Refused("single-quoted", line)
    if char in "|>":
        raise Refused("block-scalar", line)
    if char in "&*!":
        raise Refused("anchor-alias-tag", line)
    if char == "?":
        raise Refused("question-key", line)
    if char in "%@`":
        raise Refused("stray-text", line)


def flow_end(text, line):
    """The index after the flow collection opening at `text[0]`, closed on this line. Each flow mapping's keys are bare and once."""
    stack = []   # [closer, keys seen (a mapping) or None (a sequence), the scalar read since the last `{`, `,` or `:`]
    i = 0
    while i < len(text):
        char = text[i]
        if char in " \t":
            i += 1
        elif char == "#" and text[i - 1] in " \t":
            raise Refused("comment", line)
        elif char in "[{":
            stack.append(["]" if char == "[" else "}", None if char == "[" else set(), None])
            i += 1
        elif char in "]}":
            if not stack or stack[-1][0] != char:
                raise Refused("stray-text", line)
            stack.pop()
            i += 1
            if not stack:
                return i
        elif char == ",":
            stack[-1][2] = None
            i += 1
        elif char == ":":
            frame = stack[-1]
            if frame[1] is not None and frame[2] is not None:
                if frame[2] in frame[1]:
                    raise Refused("repeated-key", line)
                frame[1].add(frame[2])
            frame[2] = None
            i += 1
        elif char == '"':
            end = double_quoted_end(text, i, line)
            probe = end
            while probe < len(text) and text[probe] in " \t":
                probe += 1
            if stack[-1][1] is not None and probe < len(text) and text[probe] == ":":
                raise Refused("quoted-key", line)
            stack[-1][2] = None
            i = end
        else:
            scalar_start(char, text, i, line)
            j = i
            while j < len(text):
                c = text[j]
                if c in ",[]{}":
                    break
                if c == ":" and (j + 1 == len(text) or text[j + 1] in " \t,[]{}"):
                    break
                if c == "#" and text[j - 1] in " \t":
                    break
                j += 1
            stack[-1][2] = text[i:j].rstrip(" \t")
            i = j
    raise Refused("continued-value", line)


def value(text, line):
    """A value on its key's or its dash's line: a scalar, or a flow collection whole on this line. Returns how it may go on below:
    None (it is whole), "plain" (a plain scalar, which folds onto deeper lines), or the quote of a quoted scalar left open."""
    first = text[0]
    if first == "#":
        raise Refused("comment", line)   # `key: # note`: the validator reads a comment, not a value
    if first in "\"'":
        end = quoted_end(text, 1, first, line)
        if end is None:
            return first
        after_value(text, end, line)
        return None
    if first in "[{":
        after_value(text, flow_end(text, line), line)
        return None
    scalar_start(first, text, 0, line)
    if is_item(text):
        raise Refused("stray-text", line)
    plain_comment(text, line)
    return "plain"


def plain_comment(text, line):
    """A ` #` in plain text opens a comment."""
    for i in range(1, len(text)):
        if text[i] == "#" and text[i - 1] in " \t":
            raise Refused("comment", line)


def key_line(text, keys, line):
    """A `key: value` or `key:` line, the key bare and new to its mapping. Returns (key, True when a block or null follows, how the
    value may go on below: see value)."""
    first = text[0]
    if first in "\"'":
        raise Refused("quoted-key", line)
    if first == "?":
        raise Refused("question-key", line)
    if first in "&*!":
        raise Refused("anchor-alias-tag", line)
    match = re.match(r"[^\s:]+", text)
    if not match or first in "[{":
        raise Refused("stray-text", line)
    key, p = match.group(), match.end()
    if p == len(text):
        raise Refused("stray-text", line)
    if text[p] in " \t":
        rest = text[p:].lstrip(" \t")
        raise Refused("blank-before-colon" if rest.startswith(":") else "stray-text", line)
    rest = text[p + 1:]
    if rest and rest[0] != " ":
        raise Refused("no-blank-after-colon", line)
    if key in keys:
        raise Refused("repeated-key", line)
    keys.add(key)
    rest = rest.lstrip(" ")
    if rest.strip() == "":
        return key, True, None
    if rest[0] == "\t":
        raise Refused("stray-text", line)
    return key, False, value(rest, line)


def recognize(data):
    """[(key, first line, last line)] for each top-level key of a file in the written form; else raises Refused."""
    if data.startswith(b"\xef\xbb\xbf"):
        raise Refused("byte-order-mark", 1)
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError as error:
        raise Refused("not-utf8", data[:error.start].count(b"\n") + 1)
    raw = text.split("\n")
    lines = [part[:-1] if index < len(raw) - 1 and part.endswith("\r") else part for index, part in enumerate(raw)]
    if len(raw) < 2 or lines[0] != "---":
        raise Refused("frontmatter-delimiters", 1)
    close = next((index for index in range(1, len(lines)) if lines[index] == "---"), None)
    if close is None:
        raise Refused("frontmatter-delimiters", 1)
    # line ends are judged from line 1 through the closing `---`, the frontmatter the validator reads: a body is not frontmatter, and the
    # writers' own CR refusal (lib.sh cr_free) stays what keeps a script from mixing them
    crlf = None
    for index, part in enumerate(raw[:min(close + 1, len(raw) - 1)]):
        this = part.endswith("\r")
        if crlf is None:
            crlf = this
        elif this != crlf:
            raise Refused("mixed-line-ends", index + 1)
    frames = [[0, "map", set()]]   # the open blocks: [indent, map or seq, keys seen]
    opener = None                  # the column of a key whose value is a block below it (`key:` and nothing), else None
    going = None                   # a scalar that may fold onto deeper lines: [how (see value), owner column, its first line]
    spans = []
    for index in range(1, close):
        line, number = lines[index], index + 1
        if "\r" in line:
            raise Refused("mixed-line-ends", number)
        if any(refused_raw(char) for char in line):
            raise Refused("raw-character", number)   # the validator's parse_document refuses the whole block on one
        if line.strip() == "":
            raise Refused("blank-line", number)
        body = line.lstrip(" \t")
        indent = len(line) - len(body)
        if "\t" in line[:indent]:
            raise Refused("tab-indent", number)
        if going is not None and indent > going[1]:
            # a scalar folded onto this line, as the app's older writer wrapped long titles
            if going[0] == "plain":
                if body.startswith("#"):
                    raise Refused("comment", number)
                plain_comment(body, number)
            else:
                end = quoted_end(body, 0, going[0], number)
                if end is not None:
                    after_value(body, end, number)
                    going = None
            continue
        if going is not None and going[0] != "plain":
            raise Refused("continued-value", going[2])   # a quote never closed on a deeper line
        going = None
        if body.startswith("#"):
            raise Refused("comment", number)
        if indent % 2:
            raise Refused("indent", number)
        top = frames[-1]
        if opener is not None and indent > opener:
            if indent != opener + 2:
                raise Refused("indent", number)
            frames.append([indent, "seq" if is_item(body) else "map", set()])
        elif indent > top[0]:
            # deeper than its block, under a line whose value is whole: a continuation one level down, else an indent
            raise Refused("continued-value" if index > 1 and indent == top[0] + 2 else "indent", number)
        else:
            if opener is not None and indent == opener and is_item(body):
                raise Refused("indent", number)   # a block sequence level with its key
            while frames[-1][0] > indent:
                frames.pop()
            if frames[-1][0] != indent:
                raise Refused("indent", number)
        opener = None
        frame = frames[-1]
        if frame[1] == "seq":
            if not is_item(body):
                raise Refused("stray-text", number)
            rest = body[2:]
            if rest.strip() == "":
                raise Refused("stray-text", number)   # a bare dash: its block below is not the written form
            if rest[0] in " \t":
                raise Refused("indent", number)
            if key_span(rest) is not None:
                frames.append([indent + 2, "map", set()])   # a map opening on its dash line
                _, block, how = key_line(rest, frames[-1][2], number)
                opener = indent + 2 if block else None
                going = [how, indent + 2, number] if how else None
            else:
                how = value(rest, number)
                going = [how, indent, number] if how else None
        else:
            if is_item(body):
                raise Refused("stray-text", number)
            key, block, how = key_line(body, frame[2], number)
            opener = indent if block else None
            going = [how, indent, number] if how else None
            if indent == 0:
                spans.append([key, number, number])
    if going is not None and going[0] != "plain":
        raise Refused("continued-value", going[2])
    for k, span in enumerate(spans):
        span[2] = (spans[k + 1][1] if k + 1 < len(spans) else close + 1) - 1
    # the backstop: the validator's reader reads each key's span, so an accepted file reads as the validator reads it
    for key, first, last in spans:
        try:
            Reader(lines[first - 1:last]).read_root()
        except Exception:
            raise Refused("unreadable", first)
    return [tuple(span) for span in spans]


def gate(data):
    """(refusal, spans) for a file's bytes: refusal None and the top-level key spans, or (rule id, file line) and None."""
    try:
        return None, recognize(data)
    except Refused as refused:
        return (refused.rule, refused.line), None


def read_values(path):
    """The frontmatter of a file the gate accepts, read by the TRANSCRIBED reader (the validator's). Raises Refused otherwise."""
    with open(path, "rb") as handle:
        data = handle.read()
    refusal, _ = gate(data)
    if refusal:
        raise Refused(*refusal)
    return parse_document(data.decode("utf-8"))


# MARK: - Writing: the one quoting function, the compact layout, the splice

# quote() writes a string bare only when it reads back as itself: a timestamp the resolver reads as one, or (the stamp rule lib.sh
# yaml_scalar had, which lanework-merge.py signer() and heal-descriptors.py scalar() copy) letters, digits and `._-` with at least one
# letter, not null/true/false/yes/no/on/off in any case and not number-shaped, which the validator's resolver also reads as a string.
# Everything else is double-quoted, and every character libyaml will not read back raw is an escape: C0 controls (tab, LF and CR as
# \t \n \r), DEL and the C1 range, U+2028, U+2029, U+FEFF, a surrogate, U+FFFE and U+FFFF, as \uNNNN.
TIMESTAMP_TEXT = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}(?:T[0-9:.]+(?:Z|[+-][0-9:]+)?)?")
BARE_TEXT = re.compile(r"[A-Za-z0-9._-]+")
BARE_WORDS = {"null", "true", "false", "yes", "no", "on", "off"}
BARE_NUMBER = re.compile(r"[-+]?(0[xob][0-9a-f_]+|[0-9._]+(e[-+]?[0-9]+)?|\.?(inf|nan))")
ESCAPED = re.compile("[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f\u2028\u2029\ufeff\ud800-\udfff\ufffe\uffff]")
FLOW_LIMIT = 120
STAMP_KEYS = ("created", "modified")


def quote(text, plain_ok=False):
    """The one quoting function: every string a script writes into frontmatter goes through it."""
    low = text.lower()
    if plain_ok and (
        (TIMESTAMP_TEXT.fullmatch(text) and resolve_tag(text) == "timestamp")
        or (BARE_TEXT.fullmatch(text) and re.search("[A-Za-z]", text) and low not in BARE_WORDS and not BARE_NUMBER.fullmatch(low)
            and resolve_tag(text) == "str")
    ):
        return text
    body = text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t")
    return '"' + ESCAPED.sub(lambda m: "\\u%04x" % ord(m.group()), body) + '"'


KEY_TEXT = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_./-]*")


def key_text(key):
    """A mapping key as the written form has it: bare. The validator reads a key's text whatever the resolver makes of it as a value
    (`on` is the key "on"), so a key is never quoted for that; one that cannot be bare is quoted, and the gate then refuses the write."""
    return key if KEY_TEXT.fullmatch(key) else quote(key)


def emit_scalar(value, plain_ok=False):
    if value is None:
        return "null"
    if value is True:
        return "true"
    if value is False:
        return "false"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, float):
        return str(int(value)) if value.is_integer() else repr(value)
    return quote(str(value), plain_ok)


def flow(value, plain_ok=False):
    if isinstance(value, dict):
        return "{" + ", ".join(key_text(str(k)) + ": " + flow(x, plain_ok) for k, x in value.items()) + "}"
    if isinstance(value, list):
        return "[" + ", ".join(flow(x, plain_ok) for x in value) + "]"
    return emit_scalar(value, plain_ok)


def emit_key(key, value, ind=0):
    """A key's lines in the writer's compact form: one flow line while it fits FLOW_LIMIT, else a block whose entries stay on one line
    where theirs fit (the heal's H17 layout). A stamp key is one flow line, its value at column 10."""
    pad = " " * ind
    if ind == 0 and key in STAMP_KEYS:
        return [key + ":" + " " * max(1, 10 - len(key) - 1) + flow(value, plain_ok=True)]
    one = pad + key_text(key) + ": " + flow(value)
    if not isinstance(value, (dict, list)) or len(one) <= FLOW_LIMIT or not value:
        return [one]
    out = [pad + key_text(key) + ":"]
    if isinstance(value, dict):
        for k, x in value.items():
            out += emit_key(k, x, ind + 2)
    else:
        for x in value:
            out += emit_item(x, ind + 2)
    return out


def emit_item(x, ind):
    pad = " " * ind
    if isinstance(x, dict) and x and len(pad + "- " + flow(x)) > FLOW_LIMIT:
        lines = []
        for n, (k, y) in enumerate(x.items()):
            sub = emit_key(k, y, ind + 2)
            if n == 0:
                sub[0] = pad + "- " + sub[0][ind + 2:]
            lines += sub
        return lines
    if isinstance(x, list) and x and len(pad + "- " + flow(x)) > FLOW_LIMIT:
        return [pad + "-"] + [line for y in x for line in emit_item(y, ind + 2)]
    return [pad + "- " + flow(x)]


def splice(data, edits):
    """A file's bytes with top-level keys set or dropped: `edits` maps a key to its new lines (no line ends) or None to drop it. Every other
    line is kept byte for byte and the new lines take the file's line end. A key the file lacks goes in above `created`/`modified`, else
    last. Raises Refused for a file outside the written form, before or after: the result goes back through the gate."""
    refusal, spans = gate(data)
    if refusal:
        raise Refused(*refusal)
    lines = lines_of(data.decode("utf-8"))
    nl = "\r\n" if lines[0].endswith("\r\n") else "\n"
    close = spans[-1][2] if spans else 1   # the closing `---`, 0-based
    segments = [[None, lines[:1]]] + [[key, lines[first - 1:last]] for key, first, last in spans]
    for key, new in edits.items():
        here = next((s for s in segments if s[0] == key), None)
        if here is not None:
            if new is None:
                segments.remove(here)
            else:
                here[1] = [line + nl for line in new]
        elif new is not None:
            at = next((n for n, s in enumerate(segments) if s[0] in STAMP_KEYS), len(segments))
            segments.insert(at, [key, [line + nl for line in new]])
    text = "".join(line for _, part in segments for line in part) + "".join(lines[close:])
    try:
        out = text.encode("utf-8")
    except UnicodeEncodeError as error:
        raise Refused("not-utf8", text[:error.start].count("\n") + 1)
    refusal, _ = gate(out)
    if refusal:
        raise Refused(*refusal)
    return out


def replace_file(path, data):
    """Writes the bytes over the file through a staged copy beside it and a rename, after the gate: refused, nothing is written."""
    refusal, _ = gate(data)
    if refusal:
        raise Refused(*refusal)
    path = os.path.realpath(path)   # a symlinked index.md: the target takes the bytes, the link stays a link
    folder, name = os.path.split(path)
    import shutil, tempfile
    handle, staged = tempfile.mkstemp(prefix="." + name + ".", dir=folder)
    try:
        with os.fdopen(handle, "wb") as out:
            out.write(data)
        try:
            shutil.copymode(path, staged)
        except OSError:
            pass
        os.replace(staged, path)
    except BaseException:
        if os.path.exists(staged):
            os.unlink(staged)
        raise


def splice_file(path, edits):
    """splice() on a file, written back by replace_file() when anything changed. Returns whether it wrote."""
    with open(path, "rb") as handle:
        data = handle.read()
    out = splice(data, edits)
    if out == data:
        return False
    replace_file(path, out)
    return True


# MARK: - The command line


def emit(line, stream=None):
    (stream or sys.stdout).buffer.write((line + "\n").encode("utf-8", "surrogateescape"))


def refusal_line(path, refusal):
    return "%s:%d: %s: %s" % (path, refusal[1], refusal[0], WRITTEN[refusal[0]])


def file_bytes(path):
    try:
        with open(path, "rb") as handle:
            return handle.read()
    except OSError as error:
        emit("frontmatter.py: cannot read %s: %s" % (path, error.strerror), sys.stderr)
        return None


USAGE = "usage: frontmatter.py check <file>... | spans <file> | values <file> | rules | set <file> <key> <json> | drop <file> <key> | quote [--plain] <text>..."


def main(argv):
    import json
    command, paths = (argv[1], argv[2:]) if len(argv) >= 2 else (None, [])
    if command == "quote" and paths:
        plain = paths[0] == "--plain"
        texts = paths[1:] if plain else paths
        if texts:
            try:
                texts = [os.fsencode(text).decode("utf-8") for text in texts]
            except UnicodeDecodeError:
                emit("frontmatter.py: quote: not-utf8: %s" % WRITTEN["not-utf8"], sys.stderr)
                return 1
            for text in texts:
                emit(quote(text, plain))
            return 0
    if (command == "set" and len(paths) == 3) or (command == "drop" and len(paths) == 2):
        try:
            new = None if command == "drop" else emit_key(paths[1], json.loads(paths[2]))
        except ValueError:
            emit("frontmatter.py: set: not one JSON value: %s" % paths[2], sys.stderr)
            return 2
        if file_bytes(paths[0]) is None:
            return 2
        try:
            splice_file(paths[0], {paths[1]: new})
        except Refused as refused:
            emit(refusal_line(paths[0], (refused.rule, refused.line)))
            return 1
        return 0
    if command == "rules" and not paths:
        for rule, written in RULES:
            emit("%s\t%s" % (rule, written))
        return 0
    if command == "check" and paths:
        status = 0
        for path in paths:
            data = file_bytes(path)
            if data is None:
                status = 2
                continue
            refusal, _ = gate(data)
            if refusal:
                emit(refusal_line(path, refusal))
                status = max(status, 1)
        return status
    if command in ("spans", "values") and len(paths) == 1:
        data = file_bytes(paths[0])
        if data is None:
            return 2
        refusal, spans = gate(data)
        if refusal:
            emit(refusal_line(paths[0], refusal))
            return 1
        if command == "spans":
            for key, first, last in spans:
                emit("%s\t%d\t%d" % (key, first, last))
        else:
            values = parse_document(data.decode("utf-8"))
            text = json.dumps(values, ensure_ascii=False)
            try:
                text.encode("utf-8")
            except UnicodeEncodeError:   # a lone surrogate an escape decoded: JSON's own \u escape for it
                text = json.dumps(values, ensure_ascii=True)
            emit(text)
        return 0
    emit(USAGE, sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
