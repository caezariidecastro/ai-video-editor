# Instructions for the .agents directory

Read [the root AGENTS.md](../AGENTS.md) and [the development guide](README.md).
For coding or Markdown changes, apply the relevant language instructions,
development/documentation policies, and validation/review rules linked there.

Keep development guidance outside `skills/`. Treat existing skill content as
reviewed upstream material: preserve provenance, notices, locks, and local
compatibility adapters. Change a skill only when the task specifically calls for
it and follow the established skill update procedure.

Use repository-relative Markdown links and fenced examples with a language tag.
Document which checks actually run and which need a separate installed tool.
Markdown policies and rules do not alter sandbox, approval, credential, or memory
settings and do not automatically configure an agent runtime.

Hook changes must stay local, avoid network access and dependency installation,
preserve existing hook configuration, and validate the Git index during commits.
Run the documented guidance checks and focused hook tests after changing hook
behavior. Do not run application examples or production scripts as a hook check.
