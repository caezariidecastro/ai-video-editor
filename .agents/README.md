# Development agent guide

Read [the root instructions](../AGENTS.md) first. This directory adds coding and
technical writing guidance to the existing production workflow. It does not
replace project instructions, managed approval rules, or installed skill guides.

## Select the relevant guidance

| Work | Read |
| --- | --- |
| Any development change | [Development policy](policies/development.md) |
| Markdown, examples, or runbooks | [Documentation policy](policies/documentation.md) |
| Node.js scripts and packages | [Node.js instructions](instructions/nodejs.md) and the matching language guide |
| TypeScript | [TypeScript instructions](instructions/typescript.md) |
| JavaScript | [JavaScript instructions](instructions/javascript.md) |
| Python | [Python instructions](instructions/python.md) |
| PowerShell | [PowerShell instructions](instructions/powershell.md) |
| Bash | [Bash instructions](instructions/bash.md) |
| Validation and review | [Validation rules](rules/validation.md) and [review rules](rules/review.md) |
| Local commit checks | [Hook setup and scope](hooks/README.md) |
| Issues and pull requests | [Contribution guide](../CONTRIBUTING.md) |

Read only the guides needed for the task. For a Markdown document containing code,
read the documentation policy and the guides for the languages in its examples.
Keep examples compatible with the actual project and label commands that change
files, contact services, install packages, or start rendering.

## How these files apply

The root `AGENTS.md` explicitly routes development work here. The Markdown files
under `instructions`, `policies`, and `rules` are guidance for contributors and
agents; their filenames do not register executable policies with an agent tool.
The nested [AGENTS.md](AGENTS.md) applies while editing this directory. Tools that
do not discover `AGENTS.md` automatically must be pointed to these documents.

The existing `skills/` directory contains reviewed production skills. Preserve its
upstream files, provenance, licenses, and version locks. Development guidance is
maintained outside that directory.

Run `npm run check:guidance` to check these documents locally. The optional Git hook
uses the staged versions of the documents; it never stages or rewrites files.
