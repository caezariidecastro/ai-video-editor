# JavaScript instructions

Apply this guide to `.js`, `.cjs`, `.mjs`, browser scripts and their Markdown examples. Read the [Node.js guide](nodejs.md) for CLI or server code and the [development policy](../policies/development.md).

## Module and runtime boundaries

- Determine whether a file runs in Node, a browser, a worker or the installed compositor. Read the nearest manifest and existing entrypoints before choosing an import style.
- Preserve CommonJS versus ESM and established browser loading conventions. The root package's CommonJS setting does not establish the format of every nested project or HTML script.
- Use syntax and APIs supported by the project's verified runtime. Keep pinned GSAP, Three.js, HyperFrames and browser dependencies unchanged unless updating them is part of the task.

## Implementation

- Prefer `const`, use `let` for reassignment and retain the surrounding formatting conventions. Keep functions focused and names descriptive.
- Validate external values at the boundary, including command arguments, JSON fields, durations and destination paths. Use strict comparisons and handle missing values deliberately.
- Await asynchronous operations and propagate useful errors. Avoid detached promises, empty catch blocks and success messages issued before child processes finish.
- Avoid `eval`, dynamically constructed function bodies and untrusted HTML injection. Build subprocess arguments without shell interpolation.
- Remove listeners, timers and resources when their owning task ends. Keep render timelines deterministic and preserve the project's approved frame rate and scene timing.
- Keep source changes separate from generated media and vendored bundles. Do not reformat reviewed skill packages or copied upstream libraries incidentally.

## Validation and documentation

Use `node --check path/to/script.cjs` for a compatible Node source file without running it. Browser modules and embedded scripts require the existing project parser or a representative local browser check; parsing alone does not verify DOM behavior, assets or rendering.

Add targeted behavior checks when the change warrants them. Label Markdown fences as `javascript` and identify the runtime and module format needed to use an example. Follow the [documentation policy](../policies/documentation.md) and [hook checks](../hooks/README.md).
