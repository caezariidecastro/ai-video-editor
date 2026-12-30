# PowerShell instructions

Apply this guide to `.ps1`, `.psm1`, `.psd1` and Markdown containing PowerShell commands. Read the [development policy](../policies/development.md).

## Preserve the host contract

- Inspect `#requires`, callers, dot-sourced helpers and the intended PowerShell edition. Existing production scripts can require PowerShell 7; do not silently retarget them to Windows PowerShell 5.1.
- Use `$PSScriptRoot` or an explicitly resolved workspace root instead of assuming the caller's working directory. Preserve activation scripts and established environment-variable names.
- Read scripts before execution. Dot-sourcing and importing modules can have side effects; parsing a file does not require either operation.

## Implementation

- Use parameter blocks, meaningful names and `-LiteralPath` for paths supplied by users or the filesystem. Prefer native cmdlets over constructed shell command strings.
- Keep arguments separate when invoking native tools and check `$LASTEXITCODE`. A nonzero native exit is not reliably the same as a terminating PowerShell error.
- Use terminating error handling at the appropriate script boundary and clean up owned resources in `finally`. Preserve caller state when editing a shared dot-sourced helper.
- Do not repurpose automatic or common environment variables such as `$HOME` or `$env:CODEX_HOME`. Scope task variables and temporary paths clearly.
- Before recursive deletion or moving, resolve and verify the absolute target is inside the authorized workspace or explicitly named target. Keep the operation within PowerShell; do not hand enumerated paths to another shell.
- Use hidden windows for unattended `Start-Process` helpers and wait or persist process identity when task completion depends on them. Keep secret values out of arguments and logs.
- Avoid execution-policy changes, security-control changes and broad global configuration edits as routine compatibility fixes.

## Validation and documentation

Use `[System.Management.Automation.Language.Parser]::ParseFile` in the intended PowerShell host and inspect its returned errors before running a changed script. Use PSScriptAnalyzer only if already available and suitable for the project. Parser success does not validate native commands, paths or script behavior.

Label fences as `powershell`, show the required host and working directory, and distinguish invocation with `&` from dot-sourcing with `.`. Avoid command examples containing real credentials. Apply the [documentation policy](../policies/documentation.md) and [hook checks](../hooks/README.md).
