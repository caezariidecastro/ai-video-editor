# Bash instructions

Apply this guide to Bash scripts and Markdown containing Bash commands. Read the [development policy](../policies/development.md).

## Execution environment

- Identify the actual target: Git Bash, WSL or a remote Linux host. Bash availability on this Windows workstation is not evidence that Linux paths, packages or services exist locally.
- Preserve the declared interpreter and distinguish Bash syntax from POSIX `sh`. Use an appropriate existing shebang and LF line endings for executable shell scripts.
- Confirm installed commands and versions before relying on optional utilities. Do not install WSL, a shell runtime or packages to validate a documentation example.

## Implementation

- Quote parameter expansions and paths. Use arrays for argument lists and `--` where the target command supports it; do not build commands by concatenating untrusted text.
- Avoid `eval`, untrusted `source` calls and network download-to-shell pipelines. Treat sourced files as executable code rather than passive configuration.
- Choose error handling deliberately. Check expected failures explicitly and account for pipeline and subshell behavior; adding `set -euo pipefail` does not replace those checks and can change existing behavior.
- Use a scoped temporary directory and cleanup trap for files the script owns. Verify absolute destinations before destructive operations and preserve original project assets.
- Keep credentials out of command arguments, traces, `set -x` output and checked-in files. Load only relevant variables through the approved credential procedure when needed.
- Preserve executable permissions when a script is intended for Unix execution. Do not normalize permissions across vendored tools or unrelated files.

## Validation and documentation

When Bash is already available, use `bash -n -- path/to/script.sh` to check syntax without executing the script. Use ShellCheck only if installed and appropriate for the declared shell. Syntax checks do not verify external commands, remote identity or runtime permissions.

Label fences as `bash`, identify the required environment and working directory, and show Bash path conventions. Provide a separate PowerShell example when Windows invocation differs. Follow the [documentation policy](../policies/documentation.md) and [hook checks](../hooks/README.md).
