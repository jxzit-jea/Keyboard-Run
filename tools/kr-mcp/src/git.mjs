// Repository operations for the single-branch workflow: everyone works on main.
// Every git call runs inside the repository; no force pushes, no new branches, no automatic conflict resolution.
import fs from 'node:fs';
import path from 'node:path';
import { run, findExe, KrError, SECRET_RE } from './util.mjs';

export const MAIN = 'main';
const REMOTE_MAIN = `origin/${MAIN}`;
const CONFLICT_CODES = new Set(['DD', 'AU', 'UD', 'UA', 'DU', 'AA', 'UU']);

export function makeGit(ctx) {
  const { root, repoPath } = ctx;
  const gitExe = findExe('git', ['C:\\Program Files\\Git\\cmd\\git.exe']) || 'git';

  async function gitTry(args, opts = {}) { return run(gitExe, args, { cwd: root, ...opts }); }
  async function git(args, opts) {
    const r = await gitTry(args, opts);
    if (r.code !== 0) throw new KrError(`git ${args[0]} failed: ${(r.stderr || r.stdout).trim().split('\n').slice(-3).join(' ')}`);
    return r.stdout.replace(/\s+$/, '');
  }
  const refExists = async (ref) => (await gitTry(['rev-parse', '--verify', '--quiet', ref])).code === 0;
  const count = async (range) => { const r = await gitTry(['rev-list', '--count', range]); return r.code === 0 ? Number(r.stdout.trim()) : null; };

  async function branch() { return git(['rev-parse', '--abbrev-ref', 'HEAD']); }

  async function changes() {
    const out = await git(['status', '--porcelain=v1', '-z', '--untracked-files=all']);
    const toks = out.split('\0').filter(Boolean); const files = [];
    for (let i = 0; i < toks.length; i++) {
      const t = toks[i]; const code = t.slice(0, 2); const p = t.slice(3);
      const entry = { path: p, index: code[0], worktree: code[1], untracked: code === '??', conflict: CONFLICT_CODES.has(code) };
      if (code[0] === 'R' || code[0] === 'C') entry.from = toks[++i];
      files.push(entry);
    }
    return files;
  }

  // ahead = local commits on main not yet on GitHub; behind = commits on GitHub not yet here.
  async function status() {
    const b = await branch();
    const files = await changes();
    const hasRemote = await refExists(`refs/remotes/${REMOTE_MAIN}`);
    const ahead = hasRemote ? await count(`${REMOTE_MAIN}..HEAD`) : null;
    const behind = hasRemote ? await count(`HEAD..${REMOTE_MAIN}`) : null;
    return {
      branch: b, on_main: b === MAIN, remote: REMOTE_MAIN, ahead, behind,
      merge_in_progress: fs.existsSync(path.join(root, '.git', 'MERGE_HEAD')),
      clean: files.length === 0,
      tracked_changes: files.filter((f) => !f.untracked).length,
      untracked: files.filter((f) => f.untracked).length,
      conflicts: files.filter((f) => f.conflict).map((f) => f.path),
      files: files.map((f) => `${f.index}${f.worktree} ${f.path}`),
    };
  }

  async function fetch() {
    const r = await gitTry(['fetch', '--prune', 'origin'], { timeout: 90000 });
    ctx.lastFetch = Date.now();
    if (r.code !== 0) throw new KrError(`Fetch failed (offline or git not logged in; run "gh auth login" then "gh auth setup-git"): ${r.stderr.trim()}`);
    return status();
  }

  // Throttled read-only fetch, run before tool calls so agents notice remote changes.
  async function autoSync(minutes = 10) {
    if (ctx.lastFetch && Date.now() - ctx.lastFetch < minutes * 60000) return null;
    const r = await gitTry(['fetch', '--prune', '--quiet', 'origin'], { timeout: 20000 });
    ctx.lastFetch = Date.now();
    if (r.code !== 0) return 'Background fetch failed (offline or not logged in); remote state may be stale.';
    const s = await status();
    if (!s.on_main) return `This clone is on '${s.branch}', not main. Call switch_to_main.`;
    return s.behind ? `${REMOTE_MAIN} has ${s.behind} new commit(s). Call pull_latest_changes when your tree is clean.` : null;
  }

  function validRef(ref) {
    if (typeof ref !== 'string' || !/^[A-Za-z0-9._/@{}~^-]+$/.test(ref) || ref.startsWith('-')) throw new KrError(`Invalid ref: ${ref}`);
    return ref;
  }

  async function recentCommits({ limit = 10, ref = 'HEAD' } = {}) {
    const out = await git(['log', `-n${Math.min(Math.max(1, limit), 100)}`, '--format=%h%x1f%an%x1f%aI%x1f%s', validRef(ref), '--']);
    return out ? out.split('\n').map((l) => { const [hash, author, date, subject] = l.split('\x1f'); return { hash, author, date, subject }; }) : [];
  }

  async function predictConflicts(target) {
    const r = await gitTry(['merge-tree', '--write-tree', '--name-only', '--no-messages', 'HEAD', target]);
    if (r.code > 1) throw new KrError(`Conflict check failed: ${r.stderr.trim()}`);
    return r.code === 0 ? [] : r.stdout.trim().split('\n').slice(1).filter(Boolean);
  }

  async function checkMergeConflicts({ target = REMOTE_MAIN } = {}) {
    validRef(target);
    if (!(await refExists(target))) throw new KrError(`Unknown target ${target}. Fetch first.`);
    const s = await status();
    const predicted = await predictConflicts(target);
    const changedThere = (await git(['diff', '--name-only', `HEAD...${target}`])).split('\n').filter(Boolean);
    const local = (await changes()).map((f) => f.path);
    return {
      target, current_conflicts: s.conflicts, merge_in_progress: s.merge_in_progress,
      predicted_conflicts_with_target: predicted,
      uncommitted_files_also_changed_on_target: local.filter((p) => changedThere.includes(p)),
      verdict: s.conflicts.length || predicted.length ? 'conflicts: stop, keep everyone\'s work, message the other authors and resolve by hand together'
        : local.some((p) => changedThere.includes(p)) ? 'your uncommitted files also changed on main: commit them first, then pull_latest_changes' : 'no conflicts detected',
    };
  }

  function requireMain(b, action) {
    if (b !== MAIN) throw new KrError(`Refused to ${action} on '${b}'. Keyboard Run uses only the main branch. Call switch_to_main (needs a clean tree).`);
  }

  // Bring origin/main into local main. Clean tree only. Fast-forward when possible; when you have unpushed
  // commits, a merge commit (never a rebase, never a forced update) after a conflict prediction and confirmation.
  async function pull({ confirm = false } = {}) {
    await fetch();
    const s = await status();
    requireMain(s.branch, 'pull');
    if (s.merge_in_progress) throw new KrError('A merge is in progress. Finish or abort it by hand first (ask the user).');
    if (!s.behind) return { updated: false, message: `Already up to date with ${REMOTE_MAIN}.` };
    if (s.tracked_changes) throw new KrError(`Not updating: ${s.tracked_changes} uncommitted tracked change(s). Commit your own files with commit_selected_changes (or ask the user about changes that are not yours) first. Never pulled into a dirty tree.`);
    if (!s.ahead) {
      const r = await gitTry(['merge', '--ff-only', REMOTE_MAIN]);
      if (r.code !== 0) throw new KrError(`Fast-forward refused, nothing changed: ${(r.stderr || r.stdout).trim().split('\n').slice(-2).join(' ')} (an untracked file may be in the way).`);
      return { updated: true, fast_forward: true, commits: s.behind, message: `Fast-forwarded main by ${s.behind} commit(s).` };
    }
    const predicted = await predictConflicts(REMOTE_MAIN);
    if (predicted.length) return { updated: false, conflicts: predicted, message: `Your ${s.ahead} unpushed commit(s) and ${s.behind} new commit(s) on ${REMOTE_MAIN} change the same lines. Nothing changed. Message the other author(s) (send_agent_message), agree the result, and resolve by hand with the user. Never force-push.` };
    if (!confirm) return { updated: false, needs_confirmation: true, ahead: s.ahead, behind: s.behind, message: `Will merge ${s.behind} new commit(s) from ${REMOTE_MAIN} with your ${s.ahead} unpushed commit(s) (merge commit, no conflicts predicted). Call again with confirm: true, then re-run your tests.` };
    const r = await gitTry(['merge', '--no-edit', REMOTE_MAIN]);
    if (r.code !== 0) { await gitTry(['merge', '--abort']); throw new KrError('Merge failed and was aborted; your commits and files are unchanged. Resolve by hand with the user.'); }
    return { updated: true, merged: true, message: `Merged ${s.behind} commit(s) from ${REMOTE_MAIN}. Re-run your tests if code changed, then push_to_main.` };
  }

  // Move a clone that is still on an old branch (or detached) onto main. Never discards anything.
  async function switchToMain() {
    const b = await branch();
    await fetch();
    const s = await status();
    if (b === MAIN) return { branch: MAIN, switched: false, behind: s.behind, message: s.behind ? 'Already on main. Call pull_latest_changes.' : 'Already on main and up to date.' };
    if (s.tracked_changes || s.merge_in_progress) throw new KrError(`Not switching: ${s.tracked_changes} uncommitted change(s) on '${b}'. Ask the user what to do with them first; nothing changed.`);
    const unpushed = b !== 'HEAD' && (await refExists(`refs/remotes/origin/${b}`)) ? await count(`origin/${b}..${b}`) : await count(`${REMOTE_MAIN}..HEAD`);
    const notOnMain = await count(`${REMOTE_MAIN}..HEAD`);
    if (await refExists(`refs/heads/${MAIN}`)) await git(['switch', MAIN]);
    else await git(['switch', '-c', MAIN, '--track', REMOTE_MAIN]);
    const after = await status();
    let ff = '';
    if (after.behind && !after.ahead && !after.tracked_changes) { const r = await gitTry(['merge', '--ff-only', REMOTE_MAIN]); ff = r.code === 0 ? ` Fast-forwarded by ${after.behind} commit(s).` : ' Fast-forward refused; call pull_latest_changes.'; }
    return { branch: MAIN, switched: true, previous_branch: b, previous_branch_commits_not_on_main: notOnMain, previous_branch_unpushed: unpushed,
      message: `Switched from '${b}' to main.${ff}${notOnMain ? ` '${b}' still has ${notOnMain} commit(s) that main does not: it was left untouched; tell the project owner before anyone deletes it.` : ''}` };
  }

  // Commit only the named paths. Path lists go through stdin, so thousands of files never hit the
  // Windows command-line length limit.
  async function commit({ paths, message, confirm = false }) {
    const b = await branch(); requireMain(b, 'commit');
    if (!Array.isArray(paths) || !paths.length) throw new KrError('Name the files to commit in paths. Unrelated changes are never staged automatically.');
    if (!message || !message.trim()) throw new KrError('message is required.');
    const rels = paths.map((p) => repoPath(p).rel);
    const secret = rels.filter((r) => SECRET_RE.test(r));
    if (secret.length) throw new KrError(`Refused secret or local files: ${secret.join(', ')}`);
    const changed = await changes();
    const under = (f, r) => r === '.' || f === r || f.startsWith(r.replace(/\/$/, '') + '/');
    const selected = changed.filter((f) => rels.some((r) => under(f.path, r)));
    if (!selected.length) throw new KrError('None of the given paths have changes.');
    const leaked = selected.filter((f) => SECRET_RE.test(f.path));
    if (leaked.length) throw new KrError(`Refused: selection includes secret or local files: ${leaked.map((f) => f.path).join(', ')}`);
    const conflicted = selected.filter((f) => f.conflict);
    if (conflicted.length) throw new KrError(`Refused: unresolved conflicts in ${conflicted.map((f) => f.path).join(', ')}. Resolve them by hand with the user.`);
    const others = changed.filter((f) => !selected.includes(f)).map((f) => f.path);
    const warnings = await ctx.reservationWarnings(selected.map((f) => f.path));
    const agent = ctx.agent(false);
    const show = (list) => (list.length > 200 ? [...list.slice(0, 200), `... and ${list.length - 200} more`] : list);
    if (!confirm) return { needs_confirmation: true, branch: b, file_count: selected.length, will_commit: show(selected.map((f) => `${f.index}${f.worktree} ${f.path}`)), left_uncommitted: show(others), warnings, message: 'Review the list, then call again with confirm: true.' };
    const nul = (list) => list.join('\0') + '\0';
    const files = [...selected.map((f) => f.path), ...selected.filter((f) => f.from).map((f) => f.from)]; // a rename also removes its old path
    const toAdd = selected.filter((f) => !(f.index === 'D' && f.worktree === ' ')).map((f) => f.path); // staged deletions need no add
    if (toAdd.length) await git(['add', '--pathspec-from-file=-', '--pathspec-file-nul'], { input: nul(toAdd) });
    const args = ['commit', '-m', message];
    if (agent) args.push('--trailer', `Keyboard-Run-Agent: Agent ${agent}`);
    await git([...args, '--pathspec-from-file=-', '--pathspec-file-nul'], { input: nul(files) });
    const ahead = await count(`${REMOTE_MAIN}..HEAD`);
    return { committed: selected.length, branch: b, commit: await git(['rev-parse', '--short', 'HEAD']), unpushed_commits: ahead, left_uncommitted: show(others), warnings,
      next: 'Before push_to_main: update docs and your development log, then pull_latest_changes if main advanced.' };
  }

  // Push local main to origin/main. Never forced: if someone pushed first, stop and ask for a pull.
  async function push({ confirm = false } = {}) {
    const b = await branch(); requireMain(b, 'push');
    const s = await fetch();
    if (s.merge_in_progress || s.conflicts.length) throw new KrError('A merge or conflict is in progress. Finish it by hand first.');
    if (s.behind) throw new KrError(`${REMOTE_MAIN} has ${s.behind} commit(s) you do not have (someone pushed first). Call pull_latest_changes, re-run your tests if code changed, then push again. Never force-push.`);
    if (!s.ahead) return { pushed: false, message: 'Nothing to push: main already matches origin/main.' };
    const pending = await recentCommits({ limit: s.ahead, ref: 'HEAD' });
    const notes = s.tracked_changes ? [`${s.tracked_changes} uncommitted change(s) stay local and are not pushed.`] : [];
    if (!confirm) return { needs_confirmation: true, branch: MAIN, commits: pending, notes, message: 'These commits go to origin/main for everyone. Call again with confirm: true to push (never forced).' };
    const r = await gitTry(['push', 'origin', `HEAD:refs/heads/${MAIN}`], { timeout: 300000 });
    if (r.code !== 0) {
      const text = (r.stderr || r.stdout).trim();
      if (/rejected|fetch first|non-fast-forward/i.test(text)) throw new KrError('Push rejected: someone pushed to main a moment ago. Call pull_latest_changes, re-test, and push again. Nothing was lost.');
      throw new KrError(`Push failed: ${text.split('\n').slice(-3).join(' ')}`);
    }
    await gitTry(['branch', '--set-upstream-to', REMOTE_MAIN, MAIN]);
    return { pushed: true, branch: MAIN, commits: pending.length, head: await git(['rev-parse', '--short', 'HEAD']), next: 'Notify the agents affected by this change (send_agent_message).' };
  }

  async function diff({ path: p, staged = false }) {
    const { rel, abs } = repoPath(p);
    const f = (await changes()).find((c) => c.path === rel);
    if (f?.untracked) return { path: rel, untracked: true, content: fs.readFileSync(abs, 'utf8').slice(0, 40000) };
    return { path: rel, diff: await git(['diff', ...(staged ? ['--cached'] : []), '--', rel]) || '(no diff)' };
  }

  return { git, gitTry, branch, changes, status, fetch, autoSync, recentCommits, checkMergeConflicts, pull, switchToMain, commit, push, diff, refExists };
}
