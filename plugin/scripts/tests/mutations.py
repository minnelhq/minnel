"""Finds the small changes mutate.py's --added sweep makes inside a line, beside deleting it.

edits(text, awk) reads a whole shell or awk script, since where a pattern or a statement starts
depends on the quotes, here-documents and case blocks opened above it, and returns one Edit for
each change:

    a case arm's alternative   dropped, where the arm has others; loosened at the front and at the
                               back (an added "*", or the literal beside a "*" it has removed);
                               each [...] in it opened to "*"
    a regular expression       each top-level alternative without its "^", without its "$" or a
                               [...] it ends with, with [:space:] narrowed to a space, and with a
                               "+" dropped
    a statement                put out of action, where its line holds another one of its language,
                               or the start or end of something that takes several lines, or where
                               an awk "else" follows it

Regular expressions are those between slashes in awk, and in the quoted patterns and scripts given
to grep and sed. One built in a variable, or in an awk string, isn't read. Nor is a condition: a
changed comparison or a moved test is still a mutant to choose by hand.

It reads the shell these scripts are written in, not all of bash. Unreadable raises ScanError with
the line, so the caller can say what it left out.
"""

import re
from collections import Counter
from dataclasses import dataclass


class ScanError(Exception):
    pass


@dataclass(frozen=True)
class Edit:
    start: int  # offsets in the text; text[start:end] becomes new
    end: int
    new: str
    label: str
    at: int | None = None  # where the text it is about starts, when that isn't start


@dataclass(frozen=True)
class Statement:
    start: int
    end: int
    noop: str  # what stands in for it


# An awk "{}" is a syntax error before "; else", and macOS's awk stops at a bare constant.
SHELL_NOOP, AWK_NOOP = ":", "length()"


META = " \t\n;&|()<>"
BRACKET = re.compile(r"\[[!^]?\]?(?:\[:[a-z]+:\]|[^\]\n])*\]")
ASSIGNMENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*\+?=")
AWK_CONTROL = re.compile(r"(?:else|do)\b|(?:if|while|for)\s*(?=\()")
AWK_WORD = re.compile(r"[A-Za-z0-9_.$]+")


def brackets(s: str) -> list[tuple[int, int]]:
    """Where each [...] of a pattern sits, an escaped "[" left out."""
    spans, i = [], 0
    while i < len(s):
        if s[i] == "\\":
            i += 2
        elif s[i] == "[" and (m := BRACKET.match(s, i)):
            spans.append(m.span())
            i = m.end()
        else:
            i += 1
    return spans


# --- Changes to one pattern ---

def literal_at(s: str, i: int) -> bool:
    return 0 <= i < len(s) and (s[i].isalnum() or s[i] in "_-./~,:@%+=")


def looser_globs(glob: str) -> list[str]:
    """GLOB loosened at the front, at the back and at each [...]."""
    if not glob.strip("*"):
        return []
    if glob in ('""', "''"):
        return ["*"]
    front = "*" + glob if glob[0] != "*" else "*" + glob[2:] if literal_at(glob, 1) else None
    back = glob + "*" if glob[-1] != "*" else (
        glob[:-2] + "*" if literal_at(glob, len(glob) - 2) and glob[-3:-2] != "\\" else None)
    opened = [glob[:a] + "*" + glob[b:] for a, b in brackets(glob)]
    return [g for g in (front, back, *opened) if g is not None]


def alternatives(regex: str) -> list[tuple[int, int]]:
    """The spans of REGEX's top-level alternatives."""
    inside = brackets(regex)
    spans, depth, start, i = [], 0, 0, 0
    while i < len(regex):
        if span := next((s for s in inside if s[0] == i), None):
            i = span[1]
            continue
        c = regex[i]
        if c == "\\":
            i += 1
        elif c in "()":
            depth += 1 if c == "(" else -1
        elif c == "|" and not depth:
            spans.append((start, i))
            start = i + 1
        i += 1
    return [*spans, (start, len(regex))]


def changed_regexes(regex: str, extended: bool) -> list[str]:
    """REGEX with one anchor, trailing class, [:space:] or "+" changed. In a basic regular
    expression (EXTENDED false) "+" and "|" are plain characters."""
    out = []
    for a, b in alternatives(regex) if extended else [(0, len(regex))]:
        alt = regex[a:b]
        inside = brackets(alt)
        changes = []
        if alt[:1] == "^":
            changes.append(alt[1:])
        if alt[-1:] == "$" and alt[-2:-1] != "\\":
            changes.append(alt[:-1])
        elif inside and alt[inside[-1][1]:] in ("", "+"):
            changes.append(alt[:inside[-1][0]])
        for m in re.finditer(r"\[:space:\]", alt):
            changes.append(alt[:m.start()] + " " + alt[m.end():])
        if extended:
            for m in re.finditer(r"\+", alt):
                i = m.start()
                if i and alt[i - 1] != "\\" and not any(s <= i < e for s, e in inside):
                    changes.append(alt[:i] + alt[i + 1:])
        # An empty alternative matches everything, or is an error, as the regex's other parts go.
        out += [regex[:a] + c + regex[b:] for c in changes if c.strip("^$")]
    return out


def sed_regexes(script: str) -> list[tuple[int, int]]:
    """The spans of the regular expressions in a sed script: its addresses and s commands."""
    def closing(i: int, delimiter: str, regex: bool = True) -> int:
        while i < len(script) and script[i] != delimiter:
            m = BRACKET.match(script, i) if regex and script[i] == "[" else None
            i = m.end() if m else i + (2 if script[i] == "\\" else 1)
        return i

    spans, i = [], 0
    while i < len(script):
        c = script[i]
        if c == "/" or c == "\\":  # an address: /re/, or \cre with any character for c
            start = i + (1 if c == "/" else 2)
            end = closing(start, script[start - 1:start])
            spans.append((start, end))
        elif c in "sy" and i + 1 < len(script):
            start, delimiter = i + 2, script[i + 1]
            end = closing(start, delimiter, c == "s")
            if c == "s":
                spans.append((start, end))
            end = closing(end + 1, delimiter, False)
            while script[end + 1:end + 2].isalnum():  # its flags
                end += 1
        elif c in ":btT":  # a label, which GNU's sed ends at a ";" too
            end = next((k for k in range(i, len(script)) if script[k] in ";}\n"), len(script))
        elif c in "aicrRwW":  # text or a file name
            end = closing(i, "\n", False)
        else:
            end = i
        i = end + 1
    return [s for s in spans if s[1] < len(script)]  # one with no end was misread


# --- Reading a script ---

class Scanner:
    """Walks one script from start to end, collecting its edits and statements."""

    def __init__(self, text: str) -> None:
        self.text = text
        self.i = 0
        self.edits: list[Edit] = []
        self.statements: list[Statement] = []
        self.awk_statements: list[Statement] = []  # kept apart: one doesn't make the shell
        # statement around its program a container
        self.edges: list[int] = []  # where what takes several lines starts and ends
        self.awk_edges: list[int] = []
        self.awk_programs: list[tuple[int, int]] = []  # where each program given to awk sits
        self.heredocs: list[tuple[str, bool]] = []  # delimiter, tabs stripped
        self.last = self.after = 0  # where the last blanks() that moved began, and where it ended
        self.quiet = 0  # above 0 inside a condition or $(...), whose commands aren't deleted

    def error(self, what: str) -> ScanError:
        return ScanError(f"line {self.text.count(chr(10), 0, self.i) + 1}: {what}")

    def at(self, s: str) -> bool:
        return self.text.startswith(s, self.i)

    def replace(self, start: int, end: int, new: str) -> None:
        self.edits.append(Edit(start, end, new, f"{self.text[start:end]} -> {new}"))

    def regex(self, start: int, end: int, extended: bool, shown: tuple[int, int]) -> None:
        """The changes to the regex at START, labelled with the text SHOWN around it."""
        before, after = self.text[shown[0]:start], self.text[end:shown[1]]
        old = self.text[start:end]
        for new in changed_regexes(old, extended):
            self.edits.append(Edit(start, end, new,
                                   f"{before}{old}{after} -> {before}{new}{after}"))

    # Shell

    def blanks(self, newlines: bool = False) -> None:
        """Past spaces, continued lines and comments; past newlines too when asked."""
        if self.i != self.after:
            self.last = self.i
        while self.i < len(self.text):
            if self.text[self.i] in " \t":
                self.i += 1
            elif self.at("\\\n"):
                self.i += 2
            elif self.at("#"):
                end = self.text.find("\n", self.i)
                self.i = len(self.text) if end < 0 else end
            elif newlines and self.at("\n"):
                self.newline()
            else:
                break
        self.after = self.i

    def newline(self) -> None:
        """Past a newline, and the bodies of the here-documents its line opened."""
        self.i += 1
        for delimiter, tabs in self.heredocs:
            while True:
                if self.i >= len(self.text):
                    raise self.error(f"no end for the here-document {delimiter}")
                end = self.text.find("\n", self.i)
                end = len(self.text) if end < 0 else end
                line = self.text[self.i:end]
                self.i = min(end + 1, len(self.text))
                if (line.lstrip("\t") if tabs else line) == delimiter:
                    break
        self.heredocs = []

    def closing(self, start: int, close: str) -> None:
        """Past a run that ends at an unescaped CLOSE, with quotes and expansions inside it."""
        while self.i < len(self.text):
            c = self.text[self.i]
            if c == close:
                self.i += 1
                return
            if c == "\\":
                self.i += 2
            elif close != "'" and (c == "$" or c == "`" and close != "`"):
                self.expansion()
            elif c == '"' and close not in "\"'":
                self.i += 1
                self.closing(self.i, '"')
            elif c == "'" and close == "}":
                self.single()
            else:
                self.i += 1
        self.i = start
        raise self.error(f"no closing {close}")

    def single(self) -> None:
        end = self.text.find("'", self.i + 1)
        if end < 0:
            raise self.error("no closing '")
        self.i = end + 1

    def expansion(self) -> None:
        """Past a $... or a `...`."""
        start = self.i
        if self.at("$(("):
            self.i += 3
            depth = 2
            while depth and self.i < len(self.text):
                depth += {"(": 1, ")": -1}.get(self.text[self.i], 0)
                self.i += 1
            if depth:
                self.i = start
                raise self.error("no closing ))")
        elif self.at("$("):
            self.i += 2
            self.quiet += 1
            self.commands((")",))
            self.quiet -= 1
            self.i += 1
        elif self.at("${"):
            self.i += 2
            self.closing(start, "}")
        elif self.at("`"):
            self.i += 1
            self.closing(start, "`")
        else:
            self.i += 1

    def word(self) -> tuple[int, int]:
        """Past one word; its span."""
        start = self.i
        while self.i < len(self.text) and self.text[self.i] not in META:
            c = self.text[self.i]
            if c == "\\":
                self.i += 2
            elif c == "'":
                self.single()
            elif self.at("$'"):
                self.i += 2
                self.closing(start, "'")
            elif c == '"':
                self.i += 1
                self.closing(start, '"')
            elif c in "$`":
                self.expansion()
            else:
                self.i += 1
        return start, self.i

    def redirect(self) -> None:
        """Past a redirection's operator and its target."""
        if self.at("<<") and not self.at("<<<"):
            self.i += 2
            tabs = self.at("-")
            self.i += tabs
            self.blanks()
            a, b = self.word()
            self.heredocs.append((re.sub(r"[\\'\"]", "", self.text[a:b]), tabs))
            return
        while self.i < len(self.text) and self.text[self.i] in "<>&|":
            self.i += 1
        if self.at("("):  # <(...)
            self.i += 1
            self.quiet += 1
            self.commands((")",))
            self.quiet -= 1
            self.i += 1
            return
        self.blanks()
        self.word()

    def commands(self, stops: tuple[str, ...]) -> str | None:
        """Past a list of commands, up to one of STOPS: a reserved word, ")", "}" or ";;"."""
        while True:
            self.blanks(newlines=True)
            while self.at(";") and not self.at(";;") or self.at("&") or self.at("|"):
                self.i += 1
                self.blanks(newlines=True)
            if self.i >= len(self.text):
                if stops:
                    raise self.error(f"the file ends where {' or '.join(stops)} was due")
                return None
            if stop := self.stop(stops):
                return stop
            start = self.i
            before = len(self.statements)
            self.and_or(stops)
            if self.i == start:
                raise self.error(f"can't read {self.text[start:start + 10]!r}")
            end = self.last if self.i == self.after else self.i  # without a comment after it
            self.span(start, end)
            if not self.quiet and len(self.statements) == before:  # one that holds no other
                self.statements.append(Statement(start, end, SHELL_NOOP))

    def span(self, start: int, end: int) -> None:
        if "\n" in self.text[start:end]:
            self.edges += [start, end]

    def stop(self, stops: tuple[str, ...]) -> str | None:
        for s in stops:
            if self.at(s) and (not s.isalpha() and s != "}" or
                               self.text[self.i + len(s):self.i + len(s) + 1] in ("", *META)):
                return s
        return None

    def and_or(self, stops: tuple[str, ...]) -> None:
        """Past one statement: commands joined by &&, || and |."""
        while True:
            self.command()
            self.blanks()
            if self.at("&&") or self.at("||"):
                self.i += 2
            elif self.at("|"):
                self.i += 1
            else:
                return
            self.blanks(newlines=True)

    def condition(self, stop: str) -> None:
        self.quiet += 1
        self.commands((stop,))
        self.quiet -= 1
        self.i += len(stop)

    def command(self) -> None:
        """Past one command, simple or compound."""
        while self.at("!") and self.text[self.i + 1:self.i + 2] in (" ", "\t"):
            self.i += 1
            self.blanks()
        if self.at("(("):
            self.i = self.found("))") + 2
        elif self.at("("):
            self.i += 1
            self.commands((")",))
            self.i += 1
        elif self.at("[["):
            self.i = self.found("]]") + 2
        else:
            name = re.compile(r"[a-z]+(?=[\s;(]|$)|\{(?=\s)").match(self.text, self.i)
            kind = name[0] if name else ""
            if kind == "{":
                self.i += 1
                self.commands(("}",))
                self.i += 1
            elif kind == "if":
                self.i += 2
                self.condition("then")
                while (stop := self.commands(("elif", "else", "fi"))) != "fi":
                    self.i += 4
                    if stop == "elif":
                        self.condition("then")
                self.i += 2
            elif kind in ("while", "until"):
                self.i += 5
                self.condition("do")
                self.body()
            elif kind == "for":
                self.i += 3
                while not self.stop(("do",)):
                    self.blanks(newlines=True)
                    if self.at(";"):
                        self.i += 1
                    elif not self.stop(("do",)):
                        a, b = self.word()
                        if a == b:
                            raise self.error("can't read this for")
                self.i += 2
                self.body()
            elif kind == "case":
                self.i += 4
                self.case()
            else:
                self.simple()
                return
        self.redirects()

    def found(self, s: str) -> int:
        end = self.text.find(s, self.i)
        if end < 0:
            raise self.error(f"no closing {s}")
        return end

    def body(self) -> None:
        self.commands(("done",))
        self.i += 4

    def redirects(self) -> None:
        while True:
            self.blanks()
            if m := re.compile(r"\d*(?=[<>])").match(self.text, self.i):
                self.i = m.end()
                self.redirect()
            else:
                return

    def case(self) -> None:
        self.blanks()
        self.word()
        self.blanks(newlines=True)
        if not self.stop(("in",)):
            raise self.error("a case with no in")
        self.i += 2
        while True:
            self.blanks(newlines=True)
            if self.stop(("esac",)):
                self.i += 4
                return
            start = self.i
            self.arm()
            stop = self.commands((";;", "esac"))
            self.span(start, self.i)
            if stop == ";;":
                self.i += 2

    def arm(self) -> None:
        """Past an arm's patterns and their ")", with an edit for each change to one."""
        if self.at("("):
            self.i += 1
        spans = []
        while True:
            self.blanks(newlines=True)
            spans.append(self.word())
            if spans[-1][0] == spans[-1][1]:
                raise self.error("can't read this case pattern")
            self.blanks(newlines=True)
            if self.at(")"):
                self.i += 1
                break
            if not self.at("|"):
                raise self.error("can't read this case pattern")
            self.i += 1
        for k, (a, b) in enumerate(spans):
            glob = self.text[a:b]
            if len(spans) > 1:
                cut = (a, spans[k + 1][0]) if k + 1 < len(spans) else (spans[k - 1][1], b)
                self.edits.append(Edit(*cut, "", f"{glob} dropped from its case arm", a))
            for new in looser_globs(glob):
                self.replace(a, b, new)

    def simple(self) -> None:
        """Past a simple command, reading an awk program or a grep or sed pattern in it."""
        words: list[tuple[int, int]] = []
        while True:
            self.blanks()
            if self.i >= len(self.text) or self.text[self.i] in "\n;)" or self.at("|"):
                break
            if self.at("&") and not self.at("&>"):
                break
            if self.text[self.i] in "<>&":
                self.redirect()
            elif self.at("(") and words and self.text[self.i - 1] == "=":  # name=(...), an array
                self.i += 1
                while not self.at(")"):
                    a, b = self.word()
                    self.blanks(newlines=True)
                    if a == b == self.i:
                        raise self.error("can't read this array")
                self.i += 1
            elif self.at("("):  # name() ..., a function
                if len(words) != 1 or not self.at("()"):
                    raise self.error("can't read this (")
                self.i += 2
                self.blanks(newlines=True)
                self.command()
                return
            else:
                words.append(self.word())
        texts = [self.text[a:b] for a, b in words]
        first = next((k for k, t in enumerate(texts) if not ASSIGNMENT.match(t)), len(texts))
        name = texts[first].rpartition("/")[2] if first < len(texts) else ""
        args = list(zip(words, texts))[first + 1:]
        if name == "awk":
            self.awk_argument(args)
        elif name in ("grep", "egrep", "sed"):
            self.pattern_argument(name, args)

    def awk_argument(self, args: list[tuple[tuple[int, int], str]]) -> None:
        """The program of an awk command: its first single-quoted word that no option takes."""
        previous = ""
        for (a, _), text in args:
            if text[0] == "'" and previous not in ("-F", "-v", "-f"):
                inner = AwkScanner(self.text, a + 1, self.text.index("'", a + 1))
                inner.program()
                self.edits += inner.edits
                self.awk_statements += inner.statements
                self.awk_edges += inner.edges
                self.awk_programs.append((a + 1, inner.stop_at))
                return
            previous = text

    def pattern_argument(self, name: str, args: list[tuple[tuple[int, int], str]]) -> None:
        """The patterns of a grep or sed command: each -e's word, else the first word that is no
        option's value. One is read where a single pair of quotes holds it."""
        options = "".join(t[1:] for _, t in args if re.fullmatch(r"-[A-Za-z]+", t))
        extended = name == "egrep" or "E" in options or name == "sed" and "r" in options
        if name == "grep" and "F" in options:
            return
        takes_value = re.compile(r"-[A-Za-z]*f" if name == "sed" else
                                 r"-[A-Za-z]*[ABCDdfm]|--(?:include|exclude|exclude-dir)")
        previous = ["", *(t for _, t in args)]
        quoted = [(span, before) for (span, t), before in zip(args, previous)
                  if t[0] in "'\"" and t.find(t[0], 1) == len(t) - 1 > 1]
        given = [span for span, before in quoted if re.fullmatch(r"-[A-Za-z]*e", before)]
        first = [span for span, before in quoted if not takes_value.fullmatch(before)][:1]
        for a, b in given or first:
            inside = self.text[a + 1:b - 1]
            for start, end in sed_regexes(inside) if name == "sed" else [(0, len(inside))]:
                self.regex(a + 1 + start, a + 1 + end, extended, (a, b))


class AwkScanner(Scanner):
    """The same for an awk program, text[start:stop]."""

    def __init__(self, text: str, start: int, stop: int) -> None:
        super().__init__(text)
        self.i = start
        self.stop_at = stop

    def program(self) -> None:
        opened: list[int] = []  # where each "{" still open sits
        parens = 0
        operand = True  # a "/" here starts a regular expression, not a division
        begun = None  # where the statement being read starts, inside braces
        used = 0  # the statements found inside the one being read
        text = self.text

        def close(end: int) -> None:
            nonlocal begun
            if begun is not None and len(self.statements) == used:
                stripped = text[begun:end].rstrip()
                if stripped:
                    self.statements.append(Statement(begun, begun + len(stripped), AWK_NOOP))
                self.span(begun, begun + len(stripped))
            begun = None

        while self.i < self.stop_at:
            c = text[self.i]
            if c in " \t\r" or self.at("\\\n"):
                self.i += 2 if c == "\\" else 1
                continue
            if c == "#":
                close(self.i)
                end = text.find("\n", self.i, self.stop_at)
                self.i = self.stop_at if end < 0 else end
                continue
            if c in ";\n{}" and not parens:
                goes_on = c == "\n" and re.search(r"(?:&&|\|\||,)\s*$", text[:self.i][-20:])
                if not goes_on:
                    close(self.i)
                if c == "{":
                    opened.append(self.i)
                elif c == "}":
                    if not opened:
                        raise self.error("an awk } with no {")
                    self.span(opened.pop(), self.i)
                operand = True
                self.i += 1
                continue
            if begun is None and opened and not parens:
                if m := AWK_CONTROL.match(text, self.i, self.stop_at):
                    if m[0] == "else" and self.statements:
                        # Its line can't be deleted alone: the else would lose its if.
                        last = self.statements[-1]
                        if "}" not in text[last.end:self.i]:
                            self.edges.append(last.start)
                    self.i = m.end()
                    if self.at("(") and m[0][0] != "e":
                        self.parenthesis()
                    operand = True
                    continue
                begun, used = self.i, len(self.statements)
            if c == '"':
                self.string()
                operand = False
            elif c == "/" and operand:
                self.slashes()
                operand = False
            elif m := AWK_WORD.match(text, self.i, self.stop_at):
                self.i = m.end()
                operand = m[0] in ("return", "print", "in", "printf", "getline")
            else:
                parens += {"(": 1, ")": -1}.get(c, 0)
                operand = c not in ")]" and not (c in "+-" and text[self.i - 1] == c)
                self.i += 1
        close(self.stop_at)
        if opened or parens:
            raise self.error("an awk program with an unclosed { or (")

    def parenthesis(self) -> None:
        """Past the (...) of an if, a while or a for, reading the regular expressions in it."""
        depth, operand = 0, True
        while self.i < self.stop_at:
            c = self.text[self.i]
            if c == '"':
                self.string()
                operand = False
            elif c == "/" and operand:
                self.slashes()
                operand = False
            else:
                depth += {"(": 1, ")": -1}.get(c, 0)
                self.i += 1
                if not depth:
                    return
                if c not in " \t\n":
                    operand = not (c.isalnum() or c in "_$.)]")
        raise self.error("an awk ( with no )")

    def string(self) -> None:
        m = re.compile(r'"(?:\\.|[^"\\\n])*"', re.S).match(self.text, self.i, self.stop_at)
        if not m:
            raise self.error('an awk string with no closing "')
        self.i = m.end()

    def slashes(self) -> None:
        m = re.compile(r"/((?:\\.|\[[!^]?\]?(?:\[:[a-z]+:\]|[^\]\n])*\]|[^/\\\n\[])*)/").match(
            self.text, self.i, self.stop_at)
        if not m:
            raise self.error("an awk regular expression with no closing /")
        self.regex(*m.span(1), True, m.span())
        self.i = m.end()


def scan(text: str, awk: bool) -> Scanner:
    if awk:
        inner = AwkScanner(text, 0, len(text))
        inner.program()
        return inner
    scanner = Scanner(text)
    scanner.commands(())
    return scanner


def awk_programs(text: str) -> list[tuple[int, int]]:
    """Where each quoted program that TEXT, a shell script, gives to awk starts and ends."""
    return scan(text, awk=False).awk_programs


def edits(text: str, awk: bool = False) -> list[Edit]:
    """Every change to TEXT, a shell script or an awk one, in the order of the text."""
    scanner = scan(text, awk)

    def line(i: int) -> int:
        return text.count("\n", 0, i)

    def gone(statements: list[Statement], edges: list[int]) -> list[Edit]:
        # A statement alone on its line goes with the line, which the sweep deletes already.
        on_line = Counter([*(line(s.start) for s in statements), *map(line, edges)])
        return [Edit(s.start, s.end, s.noop, f"{text[s.start:s.end]} deleted")
                for s in statements
                if on_line[line(s.start)] > 1 and "\n" not in text[s.start:s.end]]

    # Counted apart, since the shell command around a one-line awk program is alone on its line.
    deletions = [*gone(scanner.statements, scanner.edges),
                 *gone(scanner.awk_statements, scanner.awk_edges)]
    different = {(e.start, e.end, e.new): e for e in [*scanner.edits, *deletions]}
    return sorted(different.values(), key=lambda e: e.start)
