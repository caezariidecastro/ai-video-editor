# Validation rules

These are agent and reviewer requirements for first-party work. They are Markdown guidance, not Codex execution rules, a sandbox policy or a universal automated linter.

1. Inspect the exact check entrypoint, target directory and installed tool before execution. Avoid network access, installations, service changes and heavy production jobs merely to validate a small edit.
2. Select checks proportional to the change. Documentation edits need the applicable [hook checks](../hooks/README.md) and human review of examples; behavior changes need an existing targeted test or representative bounded exercise when available.
3. Parse source with the target language's appropriate installed parser. A successful parse verifies syntax only; it does not prove dependencies, runtime behavior or output quality.
4. Use the project's existing type checker, formatter or linter when available and relevant. Report unavailable tooling or a placeholder test script accurately; do not silently install tooling or call a skipped check passed.
5. Keep generated validation files in an authorized temporary or project output location, preserve originals and clean up only artifacts owned by the check.
6. Review staged and working-tree changes without modifying the user's index. Check for unintended generated files, credentials, changed pins, line-ending churn and edits outside the requested scope.
7. After a failure, identify the cause and correct the affected work before retrying. Do not repeat an unchanged deterministic failure or broaden testing without a reason.
8. Report the check name, actual outcome and relevant limitation. Separate pre-existing failures from regressions introduced by the change.

Use the language-specific validation notes in the [instruction index](../README.md). Preserve the stronger production QA requirements whenever a task actually changes or renders production media.
