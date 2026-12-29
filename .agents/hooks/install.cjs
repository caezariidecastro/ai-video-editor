'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

function git(root, args, allowMissing = false) {
  const result = spawnSync('git', args, { cwd: root, encoding: 'utf8', windowsHide: true });
  if (allowMissing && !result.error && result.status === 1) return undefined;
  if (result.error || result.status !== 0) {
    throw new Error(`Git command failed (${args[0]}). Check repository/configuration access.`);
  }
  return result.stdout.trim();
}

function main() {
  const root = git(process.cwd(), ['rev-parse', '--show-toplevel']);
  if (path.resolve(root) !== path.resolve(__dirname, '../..')) {
    throw new Error('Run the installer from this BytesStudio checkout.');
  }
  const desired = '.agents/hooks';
  const configured = git(root, ['config', '--get', 'core.hooksPath'], true);
  if (configured !== undefined && configured !== desired) {
    throw new Error('An existing core.hooksPath is configured. Preserve it and integrate through its approved setup.');
  }
  if (configured === undefined) {
    const hooks = git(root, ['rev-parse', '--git-path', 'hooks']);
    const absolute = path.resolve(root, hooks);
    if (fs.existsSync(absolute)
        && fs.readdirSync(absolute).some((name) => !name.endsWith('.sample'))) {
      throw new Error('Existing default hooks were found. Preserve them and integrate through their approved setup.');
    }
  }
  const hook = path.join(root, desired, 'pre-commit');
  if (!fs.existsSync(hook) || !fs.existsSync(path.join(root, desired, 'check-guidance.cjs'))) {
    throw new Error('The pre-commit wrapper or guidance checker is missing.');
  }
  if (process.platform !== 'win32') fs.chmodSync(hook, 0o755);
  git(root, ['config', '--local', 'core.hooksPath', desired]);
  console.log('Installed the repository-local documentation hook at .agents/hooks.');
}

try {
  main();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
