# Development policy

This policy guides first-party source and development documentation. It supplements [root project instructions](../../AGENTS.md); it does not grant additional production, publishing, credential or infrastructure authorization.

## Scope and preservation

- Establish the requested outcome, relevant project directory, current Git status and nearest instructions before editing. Preserve staged and unstaged work; never reset, stash or reformat unrelated changes automatically.
- Read the relevant [language guide](../README.md) and existing manifests, lockfiles, entrypoints and configuration. Verify installed state before declaring a tool missing or proposing installation.
- Keep changes focused. Preserve established module formats, runtime targets, pinned dependencies, workstation compatibility, production defaults and approved exports.
- Treat `.agents/skills` as reviewed upstream material. Use its documented maintenance workflow for updates rather than applying first-party formatting or policy edits to it.
- Preserve managed rules, approval controls, sandbox settings and memory configuration. Markdown guidance in this directory does not implement runtime enforcement or override those controls.

## Safe implementation

- Validate external input and filesystem destinations at boundaries. Use structured argument lists for subprocesses, bounded execution and explicit exit-status handling.
- Inspect scripts and test entrypoints before invoking them. A command called `test`, `lint`, `plan` or `dry-run` can still write files, use services or start production work.
- Reuse installed local tools. Do not use floating downloads, new global dependencies or runtime upgrades as incidental fixes.
- Keep credentials and private assets out of source, Markdown, tool output and logs. For authorized credential-dependent work, use only relevant entries from `C:\Users\Admin\.config\.env` without printing values.
- Apply existing approval requirements to impactful external actions. A documentation or coding request alone does not authorize publishing, production deployment, security-control changes or destructive cleanup.

## Verification and handoff

Follow the [validation rules](../rules/validation.md) and [review rules](../rules/review.md). Run relevant checks using their actual installed tools, inspect the resulting diff and report what changed, what passed and what remains unverified. Do not claim that a syntax parse, hook or stream-presence check proves application or production behavior.

Write commands and operational examples under the [documentation policy](documentation.md). Follow the documented [hook entrypoint](../hooks/README.md); do not claim a hook is active merely because its file exists.
