# Review rules

Use these rules for self-review and pull request review. They supplement the [development policy](../policies/development.md) and [root instructions](../../AGENTS.md); they do not activate a Git or agent-runtime policy.

- Confirm that the diff solves the stated problem and preserves unrelated staged work, existing sources and approved outputs.
- Check the relevant language guide, runtime contract, module format, paths and subprocess handling. Look for unhandled failures, unbounded work, accidental shell interpolation and misleading success states.
- Verify that dependency or configuration changes are necessary, explicit and compatible with the workstation. Reject accidental lockfile regeneration, tool upgrades and vendored skill rewrites.
- Review secrets and private-data handling without printing sensitive values. Ensure examples use placeholders and operational evidence is sanitized.
- Check documentation links, shell labels, prerequisites and commands against the implementation. Distinguish automatic checks from instructions that require a person or an external platform.
- Use the applicable [validation rules](validation.md). State meaningful coverage gaps and pre-existing failures rather than claiming unrun checks succeeded.
- Write findings with a concrete trigger, affected location and user impact. Prefer actionable issues over speculative style preferences.
- Prepare issue and pull request text using the project templates. Describe the resulting behavior and relevant validation; do not publish, merge or alter remote state without the applicable authorization.

For production-related code, also assess resumability, sequential rendering, output validation and preservation of approved artifacts under the existing production workflow.
