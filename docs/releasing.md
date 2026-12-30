# Releasing

Releases cut themselves on merge to main, with no manual tagging.
[release-please](https://github.com/googleapis/release-please) reads the
conventional commits on main and keeps one release pull request (PR) open while
there are releasable changes. When that PR merges, it tags `vX.Y.Z` and creates
a GitHub Release. The tag is the version of the Go module, so nothing else has
to be built.

## Version bumps

- `fix:` bumps the patch version.
- `feat:` bumps the minor version.
- `feat!:` (or a `BREAKING CHANGE:` footer) also bumps the minor version while
  the module is on v0. That is `bump-minor-pre-major` in
  `release-please-config.json`.
- `chore:`, `docs:`, `ci:` and the like cut no release.

The current version lives in `.release-please-manifest.json`. release-please
owns it and `CHANGELOG.md`; don't edit either by hand.

The module stays on 0.x on purpose. A `2.0.0` would need the module path
`github.com/mad01/moon-kit/v2`, so every importer would have to change its
imports.

Squash is the default merge: the PR title becomes the one commit
release-please reads, so the title carries the type. A rebase merge keeps
each commit, and release-please reads each one.

## The release PR

1. A releasable commit merges to main.
2. release-please opens or updates the release PR. It holds the version bump
   and the new `CHANGELOG.md` entry.
3. The `release-pr-automerge` job turns on auto-merge, so the PR lands once
   `ci-ok` passes. Turning auto-merge off on the PR holds the release until
   the next push to main turns it back on.
4. The merge tags `vX.Y.Z` and creates the GitHub Release.

## Artifacts

The one artifact is the tag. The `go` command fetches the module at that tag,
through the Go module proxy by default. A release carries no binary, no
checksum file and no signature.

A tag is for good. The proxy and the checksum database keep every version they
have served, so a moved tag fails the check for everyone who gets it. The next
version fixes a bad one. A `retract` line in `go.mod` warns whoever still pins
the bad one.

## Verifying a download

```sh
go mod download -json github.com/mad01/moon-kit@vX.Y.Z
```

The command downloads the module and prints its hash as `Sum`. The `go` command
checks that hash against the `go.sum` of the module you run it in. When
`go.sum` has no line for the version, it checks the public checksum database,
[sum.golang.org](https://sum.golang.org). A mismatch fails the download with a
`SECURITY ERROR`. `GOPRIVATE`, `GONOSUMDB` and `GOSUMDB=off` turn the database
check off.

To read the database's own record:

```sh
curl https://sum.golang.org/lookup/github.com/mad01/moon-kit@vX.Y.Z
```

`go mod verify` in an importing repo checks that the downloaded modules on disk
still match `go.sum`.

This proves that everyone gets the same code for a version. It does not prove
who made the tag.

## Repo settings and secrets

The workflows depend on this repo configuration:

- Auto-merge on: the repo setting "Allow auto-merge" must stay on, or the
  `release-pr-automerge` job fails.
- Squash and rebase merges only: merge commits are off, in the repo
  settings and in the `main` ruleset.
- `ci-ok` is the one required check on `main`. It fails when any CI job
  fails, so the ruleset names it and nothing else.
- Actions are limited to GitHub-owned and verified actions plus
  `golangci/golangci-lint-action` and `googleapis/release-please-action`, each
  pinned to a full commit SHA. A new third-party action needs a new entry in
  that list.
- Two release secrets in the `release` environment (Settings, Environments):
  `RELEASE_APP_ID` and `RELEASE_APP_PRIVATE_KEY`. The environment runs from
  `main` only, so a workflow on another branch cannot read the key.
  release-please runs on a token minted per run from a GitHub App, not on
  `GITHUB_TOKEN`. The default token cannot open PRs without a repo-wide
  Actions toggle, and PRs it opens never run `ci.yml`. The minted token
  expires within the hour.
- Dependabot security updates on. `.github/dependabot.yml` adds weekly version
  updates, one grouped PR per ecosystem, at least three days after a release.
- Private vulnerability reporting on: `SECURITY.md` sends reports there.

To set up the App (again, if it is ever lost):

1. Create a GitHub App under the account that owns the repo. Turn the
   webhook off and limit it to this account.
2. Give it repository permissions Contents, Pull requests and Issues, all
   read-write. Issues is for release-please's labels.
3. Note the App ID and generate a private key (a `.pem` file).
4. Install the App on this repo.
5. Store the App ID as `RELEASE_APP_ID` and the whole `.pem`, `BEGIN` and
   `END` lines included, as `RELEASE_APP_PRIVATE_KEY`. Both are secrets of
   the `release` environment, not of the repo.

## Where release-please starts

The history before this repo's first release came with the code from the
[thismoon](https://github.com/mad01/thismoon) repo, where the packages sat in
`kit/`. Three settings make the first release `v0.1.0`:

- `bootstrap-sha` in `release-please-config.json` names the last commit of
  that imported history. release-please reads only the commits after it.
- `.release-please-manifest.json` says `0.0.0`, which release-please reads as
  "no release yet".
- `initial-version` is `0.1.0`. Without it a first release is `1.0.0`.

`bootstrap-sha` and `initial-version` matter only until the first release from
this repo exists.
