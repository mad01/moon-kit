# Security

moon-kit is a Go library. It has no process of its own: its code runs inside
the tools that import it, with the rights those tools have. A package that does
something other than its documentation says, in a way that exposes data or
grants access, counts as a security issue here. A fault in how one tool uses a
package belongs to that tool's repo.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting: open the Security tab of this
repository and choose "Report a vulnerability". That keeps the details out of
the public issue list until a fix has shipped.

Include the package, the moon-kit version from your `go.mod`, and steps to
reproduce.

## What to expect

This is a one-person project. Reports get an acknowledgement within a week.
Fixes ship as a normal release, with a line in `CHANGELOG.md`. A tool that
imports moon-kit gets the fix when it moves to that version.

## Supported versions

Only the latest release gets fixes. Releases are tagged `vX.Y.Z`.
