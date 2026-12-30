# Local documentation hook

The hook uses the existing Node.js runtime and Git. It needs no packages, network
access, agent event configuration, or package lifecycle script.

## Commands

From the repository root, in a shell with an available npm entrypoint:

```sh
npm run check:guidance
npm run check:guidance:staged
npm run test:guidance
npm run hooks:install
```

The same checks have native Node.js entrypoints. These work in Windows PowerShell
when its execution policy prevents the `npm.ps1` wrapper from loading; no policy
change is needed:

```powershell
node .agents/hooks/check-guidance.cjs
node .agents/hooks/check-guidance.cjs --staged
node --test .agents/hooks/check-guidance.test.cjs
node .agents/hooks/install.cjs
```

The first command checks working files, including new untracked guidance. The
second checks all covered Markdown files in the Git index and resolves links
against that same index. This catches missing staged link targets and protects
partially staged edits. The tests use disposable local Git repositories.

`hooks:install` changes only this repository's `core.hooksPath` to `.agents/hooks`.
It refuses a different effective hook path or existing hooks in the default hook
directory. It preserves global Git settings and never stages, commits, downloads,
or publishes anything. Repeat installation is safe when this path is already set.
Each clone needs its own explicit installation. Do not replace managed hooks to
enable this one; integrate through the existing approved setup instead.

On Unix, the installer makes `pre-commit` executable. When adding the hook to Git
there, preserve that executable mode. Git for Windows can invoke its `#!/bin/sh`
wrapper using Git's shell; WSL is not required. Node.js must be available on PATH.
The root `.gitattributes` keeps the wrapper's line endings as LF.

## Checks and limits

Covered files are root `AGENTS.md`, root `CONTRIBUTING.md`, `.agents/**/*.md`
excluding `.agents/skills/**`, and `.github/**/*.md`.

The checker verifies valid UTF-8, nonempty content, closed top-level backtick or
tilde code fences, and repository-local targets in inline links and reference
definitions outside code/comments. It accepts links to repository directories.
It rejects local links that escape the repository. It does not fetch URLs, check
heading anchors, validate all CommonMark syntax, parse issue-form YAML, scan
secrets, or lint/execute source code. Markdown inside YAML issue-form fields is
reviewed separately. See the [validation rules](../rules/validation.md) for
language-specific checks.

Existing production documentation, generated output, and upstream skill Markdown
are outside the checker scope. The policies still apply when authoring project
documentation. A passing hook is evidence only for the checks above.

To undo an installation made by this script, first verify that
`git config --local --get core.hooksPath` is still `.agents/hooks`, then run:

```sh
git config --local --unset core.hooksPath
```

This restores Git's inherited/default hook lookup. It is a local configuration
change; do not use it to remove somebody else's managed configuration.

The implementation follows Git's [hook documentation](https://git-scm.com/docs/githooks/2.56.1)
and [core.hooksPath setting](https://git-scm.com/docs/git-config/2.56.1#Documentation/git-config.txt-corehooksPath).
