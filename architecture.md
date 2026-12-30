# architecture moon-kit

## Overview

moon-kit is one Go module of small packages. It has no process, no server and
no `main`. Each package runs inside the tool that imports it. Most packages
stand alone; a few build on another one, listed below.

## Structure

```
moon-kit/
  access/           the sandbox access manifest: parse, validate, render to srt settings JSON
  adrcheck/         pointers to decision records, checked over a repo
  agentdoc/         a tool's operating doc, MCP instructions and error hints
    agentcli/       the cobra docs and doctor commands
    agentdoctest/   the test gate over an embedded operating doc
  buildinfo/        version, commit, tag and build time of a binary, and the /version handler
  cobratest/        resets a cobra tree between test runs
  confdir/          config and state directories
    confdirtest/    points them into a test's own home
  cslask/           line limits of a csl_ask call
  cslignore/        what csl's index leaves out
  doctor/           a tool's self-checks and their report
  envdefault/       environment settings with a typed fallback
  evalbatch/        paid eval calls as a batch that survives a stop
  firstlaunchtest/  warms a new executable before a timed test
  gitloc/           where a directory sits in git
  httpserve/        serve until a context ends, and the local-only guard
  internalnames/    the shared internal-names file format
  llm/              hosted model backends for one-shot completions
  mcptest/          the test gate over an MCP server's tool list
  notify/           events to the local events service
  progstatus/       program status for the terminal (OSC 7501)
  repofind/         git repo discovery and remote parsing
  secretscan/       secret detection rules and scanner
  ticketcheck/      private tracker IDs in comments and markdown
  timespan/         time windows such as 24h or 7d
  workflow/         durable workflows and their file store
  buildinfo.mk      the linker flags for buildinfo, a file consumers copy
```

The imports between packages, outside their tests:

| Package | Imports |
|---|---|
| `agentdoc/agentcli` | `agentdoc`, `doctor` |
| `agentdoc/agentdoctest` | `agentdoc` |
| `doctor` | `agentdoc`, `buildinfo` |
| `evalbatch` | `workflow` |
| `secretscan` | `repofind` |

## Data flow

Most packages are a function call: a value goes in, a value comes out. These
have a flow of their own.

Build metadata: `buildinfo.mk` reads git in the consumer's Makefile and passes
four `-X` flags to the linker. `buildinfo.Get` returns those values and fills a
gap from the version control stamps Go records. The tool prints them, serves
them on `/version`, and `doctor` compares the two to find version skew.

Operating docs: a tool fills `agentdoc.Facts` from its own constants. The same
facts render its operating doc, its MCP instructions and its error hints.
`agentdoctest` checks the embedded doc against them in the tool's tests.

Workflows: `workflow.Engine` runs a plain function from the top on each
advance. A step that finished before returns its saved result, so its work runs
once. `evalbatch` puts one workflow run around each paid call, which is how a
rerun asks only what is left.

Access manifests: `access.Load` reads a `service-info.yaml` or an
`access.yaml`, decodes it strictly and validates it. `access.Render` returns
the settings JSON. The same manifest always gives the same bytes.

Repo checks: `adrcheck.Check` and `ticketcheck.Check` walk an `fs.FS` once and
return the problems sorted by path and line. The tests of both packages run
them on this repo.

## Storage

The library has no store of its own. Two packages write files, each in the
directory a tool gives it:

- `workflow.FileStore` keeps its runs in the directory it is given. One
  process writes to a directory at a time, with no file locks.
- `evalbatch` owns `state/`, `batch.json` and `batch.lock` in the batch's
  output directory. The lock lets one process work there at a time.

Others only read the files or directories they are pointed at: `access`,
`adrcheck`, `cslignore`, `doctor`, `internalnames`, `repofind`, `secretscan`
and `ticketcheck`.

`confdir` resolves paths and checks whether they exist. It reads no file and
creates none.

## Interfaces

The interface is the exported Go API, documented in each package comment and
additive-only (`CLAUDE.md`). `buildinfo.mk` is part of it too: consumers copy
that file.

Some packages read the environment:

| Package | Variables |
|---|---|
| `confdir` | `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, `HOME` |
| `doctor`, `repofind` | `HOME`, to expand a leading `~` in a path |
| `envdefault` | the name the caller passes |
| `llm` | `LITELLM_BASE_URL`, `LITELLM_API_KEY`, `OPENROUTER_API_KEY` |
| `notify` | `EVENTS_BASE_URL` |

Some run or call another program:

- `gitloc`, `repofind` and `secretscan` run `git`.
- `llm` calls a LiteLLM proxy or OpenRouter over HTTP, or runs the `claude`
  command.
- `notify` posts to the local events service.
- `doctor` probes the base URL of the tool it checks.
- `firstlaunchtest` runs the executable a test hands it.
