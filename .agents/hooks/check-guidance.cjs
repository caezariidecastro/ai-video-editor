'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { TextDecoder } = require('node:util');

function git(root, args) {
  const result = spawnSync('git', args, {
    cwd: root,
    windowsHide: true,
    maxBuffer: 32 * 1024 * 1024,
  });
  if (result.error || result.status !== 0) {
    throw new Error(`Git command failed (${args[0]}). Check repository/index access.`);
  }
  return result.stdout;
}

function isGuidance(file) {
  return file === 'AGENTS.md' || file === 'CONTRIBUTING.md'
    || (file.endsWith('.md') && (
      file.startsWith('.github/')
      || (file.startsWith('.agents/') && !file.startsWith('.agents/skills/'))
    ));
}

function workingFiles(root) {
  const files = [];
  function visit(relative) {
    const absolute = path.join(root, relative);
    if (!fs.existsSync(absolute)) return;
    const stat = fs.lstatSync(absolute);
    if (stat.isSymbolicLink()) return;
    if (stat.isDirectory()) {
      for (const entry of fs.readdirSync(absolute)) {
        const child = path.posix.join(relative, entry);
        if (child !== '.agents/skills') visit(child);
      }
    } else if (stat.isFile() && isGuidance(relative)) {
      files.push(relative);
    }
  }
  for (const entry of ['AGENTS.md', 'CONTRIBUTING.md', '.agents', '.github']) visit(entry);
  return files.sort();
}

function proseLines(text, problems) {
  let fence;
  const lines = [];
  const uncommented = text.replace(/<!--[\s\S]*?-->/g, (comment) => comment.replace(/[^\n]/g, ' '));
  for (const line of uncommented.split(/\r?\n/)) {
    const match = /^ {0,3}(`{3,}|~{3,})(.*)$/.exec(line);
    if (fence) {
      if (match && match[1][0] === fence[0]
          && match[1].length >= fence.length && match[2].trim() === '') fence = undefined;
      lines.push('');
    } else if (match) {
      fence = match[1];
      lines.push('');
    } else {
      lines.push(line.replace(/(`+)[\s\S]*?\1/g, ''));
    }
  }
  if (fence) problems.push('Unclosed fenced code block.');
  return lines.join('\n');
}

function linkTargets(prose) {
  const targets = [];
  // Deliberately bounded Markdown support: inline links and reference definitions.
  // Allow an angle destination, escaped punctuation, or a balanced pair of parentheses.
  const inline = /!?\[[^\]\n]*\]\(\s*(?:<([^>\n]*)>|((?:[^()\s\\]|\\.|\([^()\n]*\))+))(?:\s+["'][^"'\n]*["'])?\s*\)/g;
  const reference = /^ {0,3}\[[^\]\n]+\]:\s*(?:<([^>\n]*)>|(\S+))/gm;
  for (const pattern of [inline, reference]) {
    for (const match of prose.matchAll(pattern)) targets.push(match[1] ?? match[2]);
  }
  return targets;
}

function validateMarkdown(file, bytes, exists) {
  const problems = [];
  let text;
  try {
    text = new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  } catch {
    return ['File must be valid UTF-8.'];
  }
  if (!text.trim()) problems.push('Markdown must not be empty.');
  if (text.includes('\0')) problems.push('Markdown contains a NUL character.');
  const prose = proseLines(text, problems);
  for (let target of linkTargets(prose)) {
    if (!target || target.startsWith('#') || target.startsWith('//')
        || /^[a-z][a-z0-9+.-]*:/i.test(target)) continue;
    target = target.split(/[?#]/, 1)[0];
    try {
      target = decodeURIComponent(target).replace(/\\([\\`*{}\[\]()#+.!_> -])/g, '$1');
    } catch {
      problems.push('Local link has invalid percent encoding.');
      continue;
    }
    if (!target) continue;
    const local = path.posix.normalize(target.startsWith('/')
      ? target.slice(1) : path.posix.join(path.posix.dirname(file), target));
    if (local === '..' || local.startsWith('../') || local.includes('\\')) {
      problems.push(`Local link must stay inside the repository: ${target}`);
    } else if (!exists(local)) {
      problems.push(`Local link target is missing: ${target}`);
    }
  }
  return problems;
}

function main(args = process.argv.slice(2)) {
  if (args.some((arg) => arg !== '--staged') || args.length > 1) {
    console.error('Usage: node .agents/hooks/check-guidance.cjs [--staged]');
    return 2;
  }
  const staged = args.includes('--staged');
  const root = git(process.cwd(), ['rev-parse', '--show-toplevel']).toString('utf8').trim();
  let files;
  let read;
  let exists;
  if (staged) {
    const entries = git(root, ['ls-files', '--cached', '-z']).toString('utf8').split('\0').filter(Boolean);
    const targets = new Set(['.']);
    for (const entry of entries) {
      targets.add(entry);
      for (let parent = path.posix.dirname(entry); parent !== '.'; parent = path.posix.dirname(parent)) {
        targets.add(parent);
      }
    }
    files = [...new Set(entries.filter(isGuidance))].sort();
    read = (file) => git(root, ['cat-file', 'blob', `:${file}`]);
    exists = (file) => targets.has(file);
  } else {
    files = workingFiles(root);
    read = (file) => fs.readFileSync(path.join(root, file));
    exists = (file) => fs.existsSync(path.join(root, file));
  }
  let failures = 0;
  for (const file of files) {
    for (const problem of validateMarkdown(file, read(file), exists)) {
      console.error(`${file}: ${problem}`);
      failures += 1;
    }
  }
  if (failures) {
    console.error(`Guidance check failed: ${failures} problem(s). Files were not modified.`);
    return 1;
  }
  console.log(`Checked ${files.length} guidance Markdown file(s) from ${staged ? 'the Git index' : 'the working tree'}.`);
  return 0;
}

if (require.main === module) {
  try {
    process.exitCode = main();
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}

module.exports = { isGuidance, validateMarkdown };
