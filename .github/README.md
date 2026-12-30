# GitHub contribution workflow

These files help contributors and agents make reviewable changes to BytesStudio.
Start with [the agent guide](../.agents/README.md) and [contribution instructions](../CONTRIBUTING.md).
The forms preserve the distinction between a proposal, verified work, and an
action that needs specific authorization.

## Choose and complete the work

Use the existing bug, feature, and documentation forms for tooling and guidance.
Use the content brief form for a deliverable, the content quality form for an
observable defect, and the skill proposal form for an addition or revision.
Unknown facts and missing approvals must remain explicit.

For content work, resolve the [content brief](../.agents/templates/content-brief.md),
applicable [brand references](../.agents/brand/README.md), and
[content-quality criteria](../.agents/rules/content-quality.md) before drafting.
Keep project evidence with the project. Link only sanitized, authorized evidence
from a public issue or pull request.

Implement the smallest relevant change and run its applicable local checks.
Prepare the [pull request description](pull_request_template.md) with actual
validation, remaining failures, and recovery information. Review content and
production evidence when those areas change; explain when a section is not
applicable. Preserve production, publishing, privacy, and cost authorization
boundaries throughout the work.

## Prepared continuous integration

The [guidance workflow](workflows/guidance.yml) checks proposed changes on
`pull_request` using an isolated GitHub-hosted Ubuntu runner. Its token has only
`contents: read`, checkout credentials are not persisted, and checkout is pinned
to the verified vendor commit for v7.0.1. The job reports the runner's Node.js and
Git versions and executes the existing dependency-free Markdown checker and its
tests. The tests create disposable local Git fixtures and test hook installation
only inside those fixtures. They do not install a hook in the checkout.

The workflow uses the hosted image's Node.js and does not claim parity with the
production workstation's pinned runtime. It installs no packages and invokes no
rendering, generation, deployment, or publishing commands. The checker covers the
files described in [the hook guide](../.agents/hooks/README.md); it does not parse
issue-form YAML, validate remote links, assess branding, or establish media
quality. Those require separate review and relevant production QA.

This is a local preparation. No remote workflow run or template UI acceptance has
been verified. Issue and PR templates become available through GitHub after they
reach the repository's default branch. A pull-request workflow may run while its
change is under review if repository settings and fork approval policies permit
it. A maintainer must review the diff, Actions permissions, and applicable usage
allowance before publishing or enabling remote behavior. Local preparation does
not change branch protection or create reviewer ownership rules.

## Source review

Reviewed on 2026-12-30:

- [GitHub issue-form syntax](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms)
  defines the form structure and field validations.
- [GitHub template guidance](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates)
  describes default-branch availability.
- [GitHub workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
  defines events, permissions, concurrency, and timeouts.
- [GitHub secure-use guidance](https://docs.github.com/en/actions/reference/security/secure-use)
  supports minimal token permissions and verifying pinned action sources.
- [The checkout v7.0.1 release](https://github.com/actions/checkout/releases/tag/v7.0.1)
  identifies [the pinned vendor commit](https://github.com/actions/checkout/commit/3d3c42e5aac5ba805825da76410c181273ba90b1).
  Its [action manifest](https://github.com/actions/checkout/blob/3d3c42e5aac5ba805825da76410c181273ba90b1/action.yml)
  documents credential persistence and its Node.js 24 action runtime.

Recheck vendor changes and runner compatibility when updating the workflow.
