# Documentation policy

Apply this policy to first-party Markdown, including language instructions, runbooks, issue forms and pull request guidance. Preserve the [development policy](development.md) and the scope of [root instructions](../../AGENTS.md).

## Structure and accuracy

- State the document's purpose and audience, then give the concrete procedure or contract. Keep requirements separate from examples and optional suggestions.
- Use descriptive headings, concise paragraphs, relative links to repository files and meaningful link labels. Add a blank line before lists and fenced code blocks; mark fences with the actual language.
- Preserve existing document style where practical. Avoid unrelated rewrapping and do not edit reviewed upstream skill Markdown as ordinary project documentation.
- Distinguish verified behavior, intended behavior and unresolved assumptions. Include an observation date, scope and source when recording workstation or operational facts that can become stale.
- Link to the authoritative project configuration rather than duplicating pins or hardware values across every guide. Check current primary documentation when external behavior or syntax is uncertain.

## Commands and examples

- Identify the shell or interpreter, working directory, prerequisites and expected outputs. Separate PowerShell and Bash examples when quoting or paths differ.
- Use clear placeholder values and explain which paths or arguments the reader must replace. Never copy real tokens, passwords, keys, credential-bearing URLs, private user data or full environment dumps.
- Show the smallest relevant command. Explain side effects, destination paths and required approval before an example that can affect external services, production or originals.
- Keep installation and activation steps explicit. Do not imply that an installed guide provides its optional runtime, credentials, models or service authorization.
- Prefer repository-local tools and exact existing configuration. Do not document a floating `npx` download as a validation step or show a new package installation as though it already happened.

## Validation and evidence

Run the documented [hook checks](../hooks/README.md) for supported Markdown checks and inspect local links, code-fence labels and command examples. The hook is a limited check; it does not establish that example commands are safe or that remote links are available.

When behavior changes, update the relevant guide with the code. Record the actual checks performed and meaningful limitations. Do not fabricate successful executions, approvals, screenshots, production results or externally submitted issues and pull requests.
