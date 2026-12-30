# Python instructions

Apply this guide to Python helpers, Blender Python and their Markdown documentation. Read the [development policy](../policies/development.md) first.

## Interpreter and environment

- Identify the script's actual interpreter, environment and dependency records. BytesStudio setup helpers use the Python 3.11 launcher selector; Blender has a separate embedded interpreter and `bpy` API.
- Verify live versions against [workstation configuration](../../config/workstation.json). Do not run Blender-dependent modules in ordinary CPython and call a missing `bpy` import a project failure.
- Reuse existing environments and pinned packages. Do not install a new runtime, mutate a shared environment or activate an unverified AI/GPU stack to make an example run.

## Implementation

- Use `pathlib` for filesystem paths, explicit text encodings, context managers for resources and argument lists for `subprocess` calls with shell execution disabled.
- Keep imports free of job execution. Place CLI orchestration behind `if __name__ == "__main__":` where compatible with the existing entrypoint.
- Validate external inputs and destinations before changing files. Preserve originals and use temporary sibling files plus replacement for production state updates.
- Catch specific exceptions at useful boundaries, preserve diagnostic context and return a nonzero status for failed CLI work. Never hide a failed render or subprocess behind an empty exception handler.
- Add types and docstrings where they explain an interface or non-obvious constraint; do not introduce a new typing or formatting toolchain for a small helper.
- Preserve Blender's verified engine, API version, thread limit and sequential rendering workflow when editing `bpy` scripts.

## Validation and documentation

For a standard Python 3.11 script, an AST parse checks syntax without importing it or creating bytecode:

```powershell
py -3.11 -I -c "import ast, pathlib; ast.parse(pathlib.Path('path/to/script.py').read_text(encoding='utf-8-sig'))"
```

Replace the example path and select the actual target interpreter. A successful parse does not verify imports or Blender behavior; use an appropriate bounded check when behavior changes. Inspect test entrypoints before running them.

Label Python examples and distinguish PowerShell, Bash and Python commands. Document interpreter selection, environment, input/output paths and required packages under the [documentation policy](../policies/documentation.md), then run the [hook checks](../hooks/README.md).
