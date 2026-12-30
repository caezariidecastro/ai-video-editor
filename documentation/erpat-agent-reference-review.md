# ERPat agent guidance reference review

Reviewed on 2026-12-30 for the BytesStudio agent and content alignment work. This
document records a read-only structural comparison with the user-designated
`Y:\erpat` repository. It contains original summaries of process patterns; it does
not reproduce ERPat instructions, templates, source code, or brand assets.

## Access and evidence

The initial restricted session had no `Y:` drive and could not enumerate SMB
mappings. A subsequent read through the normal approved tool boundary reached the
requested directory. No drive mapping, authentication, security control, or ERPat
file was changed. The review inspected the root agent guides, license notice,
agent directory structure, selected rules and skills, and GitHub template and
workflow definitions. It did not run those workflows or inspect application data.

The following reference paths were inspected as source evidence. They are
external to BytesStudio and are not dependencies of its guidance:

- `Y:\erpat\AGENTS.md` and `Y:\erpat\CLAUDE.md`.
- `Y:\erpat\.github\copilot-instructions.md` as a referenced entry point; its
  complete body was not part of this focused inspection.
- Directory listings for `.claude/rules`, `.claude/agents`, and `.claude/skills`.
- Selected rules for documentation authoring, feature proposals, accessibility,
  and authoritative data ownership.
- The documentation writing skill and the code review role definition.
- GitHub ticket, pull request, and changelog guides.
- GitHub release and linked-issue automation definitions.
- The root `LICENSE` notice.

## Patterns useful to BytesStudio

| Observed pattern | BytesStudio application |
| --- | --- |
| Tool-specific entry guides route to a shared instruction tree. | Keep root `AGENTS.md` and `.agents/README.md` authoritative; use short pointers for other tools instead of duplicating policy bodies. |
| Scoped rules are separate from repeatable task skills and reviewer roles. | Keep brand facts, content policies, task procedures, and review criteria in clearly named documents with explicit activation conditions. |
| Work items connect requirements, implementation, review, and release evidence. | Connect a content brief to its source evidence, production plan, QA findings, and related issue or PR where one exists. |
| Specialized changes have conditional alignment and validation sections. | Request brand context and content QA evidence for creative changes without imposing production checklists on unrelated documentation edits. |
| Brand rules refer to canonical design values and their owners. | Maintain verified product and brand context once, and identify project overrides and unresolved facts. Do not infer a palette or product promise from a reference repository. |
| Review roles state scope and report actionable findings. | Ask reviewers for the affected scene, line or artifact, its audience impact, evidence, and a concrete correction. |
| Documentation procedures distinguish audience and document purpose. | Separate contributor instructions, production procedures, brand reference, and audience-facing content. |
| Accessibility guidance includes explicit criteria. | Connect captions, readable text, contrast, and alternatives to actual output review rather than using a generic quality checkbox. |

The benefit to content quality remains a hypothesis until a representative
before-and-after comparison is performed. A larger instruction tree alone is not
evidence of clearer writing, better motion, stronger performances, or improved
audience outcomes.

## Patterns deliberately not carried over

- ERPat account assignments, branch names, issue prefixes, authorship trailers,
  authentication arrangements, runtime commands, brand values, and product
  promises are specific to that repository.
- The inspected GitHub workflows can publish releases or modify issue state.
  Those side effects are unnecessary for this local preparation task. A
  BytesStudio guidance check should have only the permissions it needs and should
  not add publication or issue mutation implicitly.
- Large overlapping entry guides create maintenance risk. The reference root
  guide explicitly identifies differences with a companion workflow document;
  BytesStudio should avoid duplicated policy text and maintain one authoritative
  home for each requirement.
- Broadly activated task guides can impose unnecessary questions and document
  packages. BytesStudio should select the smallest relevant set and preserve its
  standing authorization for routine local production.
- Credential examples and private operational details are not useful brand or
  content context and are excluded from this report and the new guidance.

## Reuse and follow-up

The inspected license identifies ERPat materials, including documentation and
branding, as proprietary and restricts copying and derivative use. This review
does not establish any additional reuse permission. The BytesStudio work uses
generic process ideas and independently written text; it does not import the
reference files or change ERPat's license or branding.

See the [agent guidance index](../.agents/README.md) for the implemented local
routing and the [content alignment research](agent-content-alignment-research.md)
for external sources, skill assessment, and the proposed quality evaluation.
