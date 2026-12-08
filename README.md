# check-lists

[![CI](https://github.com/goblinworkbench/check-lists/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/goblinworkbench/check-lists/actions/workflows/test.yml)

Put a size limit on the Markdown lists your team uses to track work.
Run this in CI or before a push to catch a list that has outgrown its budget.

## Install

Requires Bash and awk, plus Git when checking a commit. From this checkout,
install into a directory on your PATH.

```sh
install -Dm755 check-lists "$HOME/.local/bin/check-lists"
```

## Use

```sh
check-lists --max 5 -- work.md
check-lists --mode bullets --max 10 -- backlog.md
check-lists --rev HEAD -- docs/work.md
```

The default limit is seven items per file. In `now` mode, the script
counts body rows in pipe-delimited tables under a level-two heading
beginning with the word `Now`. Tables need leading and trailing pipes on
their separator line. A missing section counts as zero. In `bullets` mode,
the script counts lines starting with a Markdown bullet or numbered marker
followed by text, including indented lines. Both modes use line patterns,
so use documents where matching syntax appears only in the lists you
intend to count.

Run from the repository root and pass repository-relative paths when using
`--rev`. Each file is checked independently. Exit status is 1 for an
over-limit list or a file read failure, and 2 for invalid CLI options or
an invalid revision.

## Test

Run `bash tests/test.sh`.
