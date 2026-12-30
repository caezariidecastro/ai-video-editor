# TypeScript instructions

Apply this guide to `.ts`, `.tsx`, declarations and Markdown describing TypeScript code. Combine it with [Node.js](nodejs.md) for server or CLI code and the [development policy](../policies/development.md).

## Project compatibility

- Read the nearest `tsconfig.json`, package manifest, lockfile and local instructions. Preserve compiler version, module resolution, output target, JSX settings and public interfaces unless the task explicitly changes them.
- TypeScript tooling is not implied by the root Node.js dependencies. Locate an existing project-local compiler before documenting or running a type check; report unavailable tooling without downloading it.
- Do not introduce a repository-wide compiler configuration to check an isolated example or convert existing JavaScript as incidental cleanup.

## Implementation

- Prefer explicit types at exported boundaries and let local variables infer clear types. Use `unknown` for untrusted data and narrow it with runtime validation.
- Avoid `any`, non-null assertions, `@ts-ignore` and assertions that conceal a mismatch. When an escape hatch is necessary, explain the concrete constraint and keep it local.
- Use discriminated unions for distinct result or state variants. Keep optional properties, `undefined` and `null` consistent with existing APIs.
- Type asynchronous results and handle rejection, cancellation and resource cleanup. A type declaration does not validate incoming JSON, command arguments or external responses.
- Keep platform boundaries explicit: browser code must not assume Node filesystem access, and server code must not assume DOM globals.
- Preserve runtime behavior when changing only types. Avoid adding build outputs, generated declarations or source maps outside the project's existing output conventions.

## Validation and documentation

When an installed project compiler and configuration exist, invoke that compiler with `--noEmit -p path/to/tsconfig.json` from the documented project directory. Inspect the configuration first: referenced projects and plugins can affect what the command reads or loads. Reuse existing lint and test scripts only when relevant.

Mark illustrative snippets as TypeScript, distinguish compile-time checking from runtime validation, and document required configuration rather than assuming every snippet runs directly in Node. Apply the [documentation policy](../policies/documentation.md) and [hook checks](../hooks/README.md).
