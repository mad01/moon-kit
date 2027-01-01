# moon-kit, shared Go packages (library)

Go library: one module, `github.com/mad01/moon-kit`, with one package per
concern at the repo root. It builds no binary, so there is no `cmd/`, no
`docs` or `doctor` command and no recipe. Why it exists: `why.md`. How the
packages depend on each other: `architecture.md`. The package list: `README.md`.

A "component" in the comments is a tool or service that imports the package.

## Commands

```bash
make check    # build, test, lint and llms: the gate
make build    # go build ./...
make test     # go test ./...
make lint     # golangci-lint run ./...
make llms     # check the links in llms.txt
make fmt      # golines with gofumpt, 100 columns
make install  # prints that a library has nothing to install
```

A change is done when `make check` passes after the last edit. Report its
last lines and its exit code.

## Conventions

- Conventional commits. A `fix` moves the patch version and a `feat` the minor
  version. A breaking change also moves the minor version while the module is
  on v0. A squash merge takes the PR title as the commit, so the title carries
  the type.
- release-please owns `CHANGELOG.md` and `.release-please-manifest.json`. Never
  edit them, and never tag by hand (`docs/releasing.md`).
- The package comment is the contract. Change it in the same commit as the
  behavior. Add a new package to the lists in `README.md` and
  `architecture.md`.
- Name no employer, internal tool, private repo or tracker ID. This repo is
  public. `ticketcheck` fails the tests on a tracker ID in a comment or doc.
- `.golangci.yml` is the same file in every repo of this family. Fix the code
  instead of changing it here.

## Invariants

- Exported signatures are additive-only. The importers live in other repos,
  so this repo's build stays green when a change breaks them. `README.md`
  lists only the public importers. Search every local checkout before you
  change or remove an exported name. A package with no importer in this repo
  is normal.
- No package here imports a tool. Dependencies point from the tools to
  moon-kit, never back.
- `agentdoc` stays free of cobra. The commands live in `agentdoc/agentcli`.
- The JSON of `buildinfo.Info` has a fixed shape of four keys, always present.
  Tools serve it on `/version` and parse it.
- `buildinfo.mk` names the package path for the linker. Consumers copy the
  file. A linker flag with a wrong path sets nothing and reports no error, so
  moving `buildinfo` breaks every copy in silence.
- `repofind` semantics are a compatibility surface. Two tools derive the
  same name list from it (`repofind/README.md`).
- A test that fakes the home directory uses `confdirtest`. Setting `HOME`
  alone passes on macOS and reads the runner's real config on Linux.

## Decision records

The decisions behind several packages were made in thismoon, and their records
stay there. A comment names one as `thismoon ADR-NNNN` with the full URL. A
record about moon-kit alone goes in `docs/adr/NNNN-slug.md` here, and
`adrcheck` then fails the tests when nothing points at it.
