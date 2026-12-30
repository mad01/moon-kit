# why moon-kit

## The problem

A set of small Go tools needs the same things: find a config directory, print
an operating doc, report a version, check itself, scan for repos. When each
tool carries its own copy, the copies drift. One tool honors `XDG_CONFIG_HOME`
and the next does not. Two guard tools that should block the same names walk
the disk in two ways and end up with two lists.

Some of the shared code is a contract between tools, not a convenience. `csl`
decides which files its index leaves out, and `belt` has to know the same rule.
Two copies of that rule are wrong the day one of them changes.

## Why its own repo

The packages started as `kit/` in the
[thismoon](https://github.com/mad01/thismoon) monorepo. Then tools moved out to
repos of their own and kept importing `kit/` from there. Each of them had to
pull in the monorepo as a dependency to get a few small packages, and a version
of that module said little about whether the shared code had changed.

As its own module, moon-kit has a small dependency list, and its version moves
only when the shared code or a dependency does. Dependabot can propose that
version to every importer.

## Why this shape

One module, not one per package: the packages are small, change together and
share a version, so an importer has one line to update.

One package per concern at the repo root, not one `util` package: an import
says what a tool uses, and Go links in only the packages a tool imports.

The two repo checks, `adrcheck` and `ticketcheck`, are plain functions over an
`fs.FS`. Any repo calls them from a small test, so they need no binary and no
extra step in continuous integration (CI).

## Non-goals

- It is not a framework. No package owns a tool's `main`, its flags or its
  config file.
- It is not a general library for everyone. The packages serve these tools, and
  the defaults suit them.
- It ships no binary and installs nothing.
- It holds no web UI code.
