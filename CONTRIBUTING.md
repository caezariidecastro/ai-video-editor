# Contributing to BytesStudio

Read [AGENTS.md](AGENTS.md), the [development guidance](.agents/README.md), and the
relevant language instructions before changing code or Markdown examples. Inspect
the current diff first and preserve work already in progress. Keep changes focused
and explain any behavior or compatibility changes.

Reuse installed tools and the project's package manifests, lockfiles, module
systems, and virtual environments. Follow the [compatibility matrix](documentation/compatibility-matrix.md)
and [production workflow](documentation/production-workflow.md) for rendering work.
Do not replace pinned dependencies, regenerate approved exports, or run setup,
rendering, deployment, or publishing commands merely to check documentation.

Run the local guidance check from the repository root:

```text
npm run check:guidance
```

Use the [hook documentation](.agents/hooks/README.md) for staged checks and hook
setup, including native Node.js commands for Windows shells that cannot load the
npm PowerShell wrapper. Apply the language guide's relevant syntax, lint, type, or behavior checks
when editing source. Read test entrypoints before running them. Report commands
actually run and unavailable checks; passing a documentation check does not prove
that a script, renderer, or service works.

Use the bug, feature, or documentation issue form for new reports. Include a small
reproduction or clear acceptance criteria, relevant versions, and sanitized
evidence. Keep credentials, private production assets, and sensitive logs out of
issues and pull requests. Preserve existing approval requirements for production,
security controls, paid services, and private uploads.

Use the [pull request template](.github/pull_request_template.md) to describe the
problem, resulting behavior, validation, and any material risk or recovery steps.
Link related issues where applicable. Explain intentional version changes and
mark checks not performed accurately.

The issue forms and PR template were authored for BytesStudio using GitHub's
documented formats, reviewed on 2026-12-29:

- [Issue form syntax](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms)
- [Issue template chooser configuration](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/configuring-issue-templates-for-your-repository)
- [Pull request template locations and availability](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/creating-a-pull-request-template-for-your-repository)

GitHub makes these templates available after they reach the repository's default
branch. This local addition does not create remote issues or pull requests.
