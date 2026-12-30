# Node.js instructions

Apply this guide to Node.js entrypoints, subprocess wrappers, package scripts and their Markdown documentation. Also read the [development policy](../policies/development.md) and the [JavaScript](javascript.md) or [TypeScript](typescript.md) guide for the source language.

## Inspect before editing

- Read the nearest `package.json`, lockfile and local project instructions. The BytesStudio root uses CommonJS; a nested project can use a different module system.
- Confirm the intended Node executable and version against live state and [workstation configuration](../../config/workstation.json). Keep existing dependency pins and lockfiles.
- Inspect package scripts before invoking them. An entry named `test`, `prepare` or `build` can install software, launch a renderer or write outside the project.

## Implementation

- Use the existing package manager and locally installed tools. Add dependencies only when the task needs them; never use a floating `npx` command to obtain a missing tool.
- Prefer built-in `node:` modules for small filesystem, argument and process helpers. Preserve the established module format and import style.
- Pass subprocess arguments as an array with shell execution disabled. Check exit status, handle spawn errors, use bounded output capture and timeouts where needed, and redact sensitive diagnostics.
- Await asynchronous work, propagate failures to the caller and return a nonzero CLI exit status on failure. Close files and child processes on the relevant completion and cancellation paths.
- Resolve paths from a defined project root or entrypoint location. Validate destinations before writes, preserve originals and keep generated artifacts in configured local destinations.
- Keep heavyweight production jobs sequential and retain the existing one-worker limit when invoking browser rendering.

## Validation and documentation

Use `node --check path/to/script.cjs` for a compatible Node source file without executing its body. Run the repository's existing relevant checks only after inspecting their entrypoints. TypeScript and browser-only syntax need the appropriate project parser rather than a CommonJS assumption.

Follow the [documentation policy](../policies/documentation.md) for commands and examples. State the working directory, required environment-variable names, output paths and expected exit status without copying credentials. Run the applicable [documentation hook checks](../hooks/README.md).
