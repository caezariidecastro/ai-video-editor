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
| Audience-facing content | [Content instructions](instructions/content.md), [brand context](brand/README.md), and [content policy](policies/content.md) |
| Choosing or developing a video genre/theme | [Video genre director](skills/video-genre-director/SKILL.md) and [ten-family usage guide](../documentation/video-genre-skills.md) |
| Content lifecycle and review | [Content workflow](workflows/content.md) and [quality rules](rules/content-quality.md) |
| Skill selection or changes | [Skill policy](policies/skills.md) and [alignment evaluation cases](evals/brand-content-alignment.md) |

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

The original [brand-content-alignment skill](skills/brand-content-alignment/SKILL.md)
is a first-party content addition, separate from the reviewed upstream batches.
Its references connect the selected brand and brief to existing craft skills.
Use the [templates](templates) when reusable project records help; small edits
may keep the applicable context and review inline. Do not create empty records
or require every skill or template for every task.

The [Claude entry guide](../CLAUDE.md) and
[Copilot entry guide](../.github/copilot-instructions.md) point to this canonical
tree. They contain no separate policy copies and do not change runtime settings.
See the [GitHub workflow guide](../.github/README.md) for issue forms, PR evidence
and the locally prepared guidance-check workflow.

Run `npm run check:guidance` to check these documents locally. The optional Git hook
uses the staged versions of the documents; it never stages or rewrites files.
