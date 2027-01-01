# moon-kit

![moon-kit: shared Go packages for a family of local tools. A hand-drawn style moon holds a wrench and reaches into a box of tools.](docs/banner.png)

Shared Go packages for a family of local command-line tools and services:
[thismoon](https://github.com/mad01/thismoon),
[belt](https://github.com/mad01/belt),
[box](https://github.com/mad01/box),
[code-search-local](https://github.com/mad01/code-search-local) (`csl`),
[humanizer](https://github.com/mad01/humanizer),
[srtspec](https://github.com/mad01/srtspec),
[suspenders](https://github.com/mad01/suspenders) and
[worklog](https://github.com/mad01/worklog). Each package holds one thing
these tools should all do the same way.

moon-kit is a library. It has no binary and nothing to install.

## Use it

```bash
go get github.com/mad01/moon-kit@latest
```

```go
import "github.com/mad01/moon-kit/confdir"

path, err := confdir.Path("mytool", "config.yaml") // ~/.config/mytool/config.yaml
```

It needs Go at the version in `go.mod`.

## Packages

Command and service plumbing:

| Package | What it does |
|---|---|
| `agentdoc` | Renders a tool's operating doc, Model Context Protocol (MCP) instructions and error hints from one set of facts |
| `agentdoc/agentcli` | The cobra `docs` and `doctor` commands on top of `agentdoc` and `doctor` |
| `buildinfo` | Reports the version, commit, tag and build time of a binary; `buildinfo.mk` sets them at link time |
| `confdir` | Finds a tool's config and state directories, with the XDG variables honored |
| `doctor` | Runs a tool's self-checks: service reachable, store readable, version skew |
| `envdefault` | Reads a setting from the environment with a typed fallback |
| `httpserve` | Runs an HTTP server until a context ends, and limits a loopback service to local callers |
| `notify` | Sends an event to the local events service |
| `progstatus` | Tells the terminal whether a program is working, done, blocked or failed |
| `timespan` | Parses a time window such as `90m`, `24h`, `7d` or an RFC 3339 time |

Git and repos:

| Package | What it does |
|---|---|
| `gitloc` | Places a directory in git: working tree, main checkout, branch, commit and repo identity |
| [`repofind`](repofind/README.md) | Finds the git repos under a directory and parses their remotes |

Longer work and models:

| Package | What it does |
|---|---|
| `evalbatch` | Runs the paid calls of an eval as a batch that survives a stop |
| `llm` | Picks a hosted model backend from the environment and runs one-shot completions |
| `workflow` | Runs durable workflows: plain Go functions whose finished steps survive a restart |

Rules that several tools share:

| Package | What it does |
|---|---|
| `access` | Parses and validates a sandbox access manifest, and renders it to srt settings JSON |
| `cslask` | The line limits of one `csl_ask` call |
| `cslignore` | What csl's index leaves out: directory names, large files and `.cslignore` paths |
| [`internalnames`](internalnames/README.md) | Reads the internal-names files that belt and suspenders include |
| [`secretscan`](secretscan/README.md) | Finds secrets in files, lines and the git index |

Test helpers and repo checks, called from a `_test.go` file:

| Package | What it does |
|---|---|
| `adrcheck` | Checks that pointers to decision records and the records themselves match |
| `agentdoc/agentdoctest` | Checks a tool's embedded operating doc against its facts |
| `cobratest` | Puts a cobra command tree back to its flag defaults between runs |
| `confdir/confdirtest` | Points every directory `confdir` resolves into a test's own home |
| `firstlaunchtest` | Warms a new executable before a test times it |
| `mcptest` | Checks the names and annotations of an MCP server's tools |
| `ticketcheck` | Finds private tracker IDs in Go comments and markdown |

`go doc github.com/mad01/moon-kit/<package>` prints the full contract of each.

## Check your own repo

`adrcheck` and `ticketcheck` take a repo as an `fs.FS`. A small test turns
either one into a gate:

```go
func TestRepoPointers(t *testing.T) {
	problems, err := adrcheck.Check(os.DirFS("..")) // the path up to the repo root
	if err != nil {
		t.Fatal(err)
	}
	for _, p := range problems {
		t.Error(p)
	}
}
```

The path must end at the repo root. A folder below the start that holds a
`.git` entry counts as another checkout and is skipped.

## Compatibility

Exported signatures are additive-only. New names and new optional fields are
fine. Search the importing repos before you change or remove an exported name.

The module is on v0. A breaking change moves the minor version and says so in
the release notes.

## More

- [`why.md`](why.md): why this is a repo of its own
- [`architecture.md`](architecture.md): how the packages fit together
- [`docs/releasing.md`](docs/releasing.md): how a version is cut, and how to verify it
- [`SECURITY.md`](SECURITY.md): how to report a security issue
- [`CLAUDE.md`](CLAUDE.md): the rules for changing this repo

MIT licensed, see [`LICENSE`](LICENSE).
