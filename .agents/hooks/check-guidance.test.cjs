'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');
const { validateMarkdown } = require('./check-guidance.cjs');

const checker = path.join(__dirname, 'check-guidance.cjs');

function fixture(t, { installer = false } = {}) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bytesstudio-guidance-'));
  t.after(() => {
    const relative = path.relative(os.tmpdir(), root);
    assert.ok(relative.startsWith('bytesstudio-guidance-') && !relative.includes(path.sep));
    fs.rmSync(root, { recursive: true, force: true });
  });
  const env = Object.fromEntries(Object.entries(process.env).filter(([key]) => !/^GIT_/i.test(key)));
  env.GIT_CONFIG_GLOBAL = path.join(root, 'isolated-global.gitconfig');
  fs.writeFileSync(env.GIT_CONFIG_GLOBAL, '');
  env.GIT_CONFIG_NOSYSTEM = '1';

  function run(executable, args) {
    const result = spawnSync(executable, args, {
      cwd: root,
      env,
      shell: false,
      windowsHide: true,
      encoding: 'utf8',
      timeout: 20000,
      maxBuffer: 1024 * 1024,
    });
    assert.ifError(result.error);
    assert.equal(result.signal, null, 'Fixture command must complete without a signal.');
    return result;
  }

  function git(...args) {
    const result = run('git', args);
    assert.equal(result.status, 0, `Fixture Git command failed: ${result.stderr}`);
    return result.stdout;
  }

  function write(relative, content) {
    const destination = path.join(root, relative);
    fs.mkdirSync(path.dirname(destination), { recursive: true });
    fs.writeFileSync(destination, content);
  }

  const template = path.join(root, 'empty-git-template');
  fs.mkdirSync(template);
  git('init', '--quiet', '--initial-branch=main', `--template=${template}`);
  if (installer) {
    for (const file of ['install.cjs', 'check-guidance.cjs', 'pre-commit']) {
      write(`.agents/hooks/${file}`, fs.readFileSync(path.join(__dirname, file)));
    }
  }

  return {
    root,
    git,
    write,
    run,
    check: (...args) => run(process.execPath, [checker, ...args]),
    install: () => run(process.execPath, [path.join(root, '.agents/hooks/install.cjs')]),
    commit: () => git('-c', 'user.name=Guidance Fixture', '-c', 'user.email=fixture@example.invalid',
      '-c', 'commit.gpgsign=false', 'commit', '--quiet', '-m', 'Fixture baseline'),
  };
}

test('invalid encoding, empty text, NUL characters and unclosed fences fail', () => {
  const cases = [
    [Buffer.from([0xc3, 0x28]), /valid UTF-8/],
    [Buffer.from(' \n\t\n'), /must not be empty/],
    [Buffer.from('# Heading\n\0'), /NUL character/],
    [Buffer.from('# Heading\n```javascript\nconst value = 1;\n'), /Unclosed fenced/],
    [Buffer.from('# Heading\n~~~~bash\necho ok\n~~~\n'), /Unclosed fenced/],
  ];
  for (const [bytes, expected] of cases) {
    assert.match(validateMarkdown('AGENTS.md', bytes, () => true).join('\n'), expected);
  }
  assert.deepEqual(validateMarkdown('AGENTS.md', Buffer.from('# Heading\n~~~bash\necho ok\n~~~~\n'),
    () => true), []);
});

test('working checks resolve inline and reference links while ignoring example links', (t) => {
  const f = fixture(t);
  f.write('docs/path with spaces.md', '# Target\n');
  f.write('docs/reference.md', '# Reference\n');
  f.write('.agents/instructions/example.md', [
    '# Examples',
    '[Inline](<../../docs/path with spaces.md#section>)',
    '[Reference][target]',
    '[target]: ../../docs/reference.md "Reference title"',
    '[Directory](../../docs/)',
    '[External](https://example.invalid/no-network-required)',
    '[Anchor](#examples)',
    '`[Inline example](missing-inline.md)`',
    '<!-- [Comment example](missing-comment.md) -->',
    '```markdown',
    '[Fenced example](missing-fenced.md)',
    '```',
    '',
  ].join('\n'));
  const result = f.check();
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /Checked 1 guidance Markdown/);

  f.write('.agents/instructions/example.md', '# Broken\n[Missing](../../docs/missing.md)\n');
  const broken = f.check();
  assert.equal(broken.status, 1);
  assert.match(broken.stderr, /Local link target is missing/);
});

test('links that escape the repository or use invalid encoding fail', () => {
  const escaping = validateMarkdown('AGENTS.md', Buffer.from('# Links\n[Escape](../outside.md)\n'),
    () => true);
  assert.match(escaping.join('\n'), /must stay inside the repository/);
  const malformed = validateMarkdown('AGENTS.md', Buffer.from('# Links\n[Malformed](bad%ZZ.md)\n'),
    () => true);
  assert.match(malformed.join('\n'), /invalid percent encoding/);
});

test('upstream skills and production documentation remain outside both check modes', (t) => {
  const f = fixture(t);
  f.write('AGENTS.md', '# Root\n');
  f.write('.agents/skills/upstream/SKILL.md', Buffer.from([0xff, 0xfe]));
  f.write('documentation/existing.md', '# Existing\n[Historical link](missing.md)\n```\n');
  f.write('working/project/AGENTS.md', '');
  f.git('add', '--', 'AGENTS.md', '.agents', 'documentation', 'working');
  for (const args of [[], ['--staged']]) {
    const result = f.check(...args);
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, /Checked 1 guidance Markdown/);
  }
});

test('staged validation works before the first commit without modifying the index', (t) => {
  const f = fixture(t);
  f.write('AGENTS.md', '# Initial guidance\n');
  f.git('add', '--', 'AGENTS.md');
  assert.notEqual(f.run('git', ['rev-parse', '--verify', 'HEAD']).status, 0);
  const before = f.git('ls-files', '--stage', '-z');
  const result = f.check('--staged');
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /from the Git index/);
  assert.equal(f.git('ls-files', '--stage', '-z'), before);
});

test('partially staged content is checked independently from working content', (t) => {
  const f = fixture(t);
  f.write('AGENTS.md', '# Valid staged content\n');
  f.git('add', '--', 'AGENTS.md');
  f.write('AGENTS.md', '# Invalid working content\n```javascript\n');
  assert.equal(f.check('--staged').status, 0);
  assert.equal(f.check().status, 1);

  f.git('add', '--', 'AGENTS.md');
  f.write('AGENTS.md', '# Repaired working content\n');
  const staged = f.check('--staged');
  assert.equal(staged.status, 1);
  assert.match(staged.stderr, /Unclosed fenced/);
  assert.equal(f.check().status, 0);
  assert.equal(fs.readFileSync(path.join(f.root, 'AGENTS.md'), 'utf8'), '# Repaired working content\n');
});

test('a working link target must also be staged for staged guidance to pass', (t) => {
  const f = fixture(t);
  f.write('AGENTS.md', '# Guidance\n[Target](docs/target.txt)\n');
  f.write('docs/target.txt', 'Target exists in the working tree.\n');
  f.git('add', '--', 'AGENTS.md');
  assert.equal(f.check().status, 0);
  const missing = f.check('--staged');
  assert.equal(missing.status, 1);
  assert.match(missing.stderr, /Local link target is missing: docs\/target.txt/);
  f.git('add', '--', 'docs/target.txt');
  assert.equal(f.check('--staged').status, 0);
});

test('deleting a staged target catches references in otherwise unchanged guidance', (t) => {
  const f = fixture(t);
  f.write('AGENTS.md', '# Guidance\n[Target](docs/target.txt)\n');
  f.write('docs/target.txt', 'Target\n');
  f.git('add', '--', 'AGENTS.md', 'docs/target.txt');
  f.commit();
  f.git('rm', '--cached', '--', 'docs/target.txt');
  assert.equal(f.check().status, 0);
  const result = f.check('--staged');
  assert.equal(result.status, 1);
  assert.match(result.stderr, /AGENTS.md: Local link target is missing/);
});

test('renamed guidance and targets containing spaces work in the index', (t) => {
  const f = fixture(t);
  f.write('.agents/instructions/old name.md', '# Renamed\n[Target](<../../docs/target name.md>)\n');
  f.write('docs/target name.md', '# Target\n');
  f.git('add', '--', '.agents', 'docs');
  f.commit();
  f.git('mv', '--', '.agents/instructions/old name.md', '.agents/instructions/new name.md');
  const result = f.check('--staged');
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /Checked 1 guidance Markdown/);
});

test('installer preserves an existing custom hook path', (t) => {
  const f = fixture(t, { installer: true });
  f.git('config', '--local', 'core.hooksPath', 'managed-hooks');
  const result = f.install();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /existing core.hooksPath/);
  assert.equal(f.git('config', '--local', '--get', 'core.hooksPath').trim(), 'managed-hooks');
});

test('installer preserves an explicitly empty hook path', (t) => {
  const f = fixture(t, { installer: true });
  f.git('config', '--local', 'core.hooksPath', '');
  const result = f.install();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /existing core.hooksPath/);
  const configured = f.run('git', ['config', '--local', '--get', 'core.hooksPath']);
  assert.equal(configured.status, 0);
  assert.equal(configured.stdout.trim(), '');
});

test('installer preserves an existing default hook', (t) => {
  const f = fixture(t, { installer: true });
  const existing = '#!/bin/sh\necho existing-hook\n';
  f.write('.git/hooks/pre-commit', existing);
  const result = f.install();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /Existing default hooks/);
  assert.equal(fs.readFileSync(path.join(f.root, '.git/hooks/pre-commit'), 'utf8'), existing);
  assert.equal(f.run('git', ['config', '--local', '--get', 'core.hooksPath']).status, 1);
});

test('installer conservatively refuses a non-file entry in the default hook directory', (t) => {
  const f = fixture(t, { installer: true });
  const directory = path.join(f.root, '.git/hooks/managed-hook');
  fs.mkdirSync(directory, { recursive: true });
  const result = f.install();
  assert.equal(result.status, 1);
  assert.match(result.stderr, /Existing default hooks/);
  assert.ok(fs.statSync(directory).isDirectory());
  assert.equal(f.run('git', ['config', '--local', '--get', 'core.hooksPath']).status, 1);
});

test('installer accepts sample hooks and can be repeated safely', (t) => {
  const f = fixture(t, { installer: true });
  const sample = '#!/bin/sh\necho sample\n';
  f.write('.git/hooks/pre-commit.sample', sample);
  for (let attempt = 0; attempt < 2; attempt += 1) {
    const result = f.install();
    assert.equal(result.status, 0, result.stderr);
    assert.equal(f.git('config', '--local', '--get', 'core.hooksPath').trim(), '.agents/hooks');
  }
  assert.equal(fs.readFileSync(path.join(f.root, '.git/hooks/pre-commit.sample'), 'utf8'), sample);
});
