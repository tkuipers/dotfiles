# Global rules (all projects, all agents, all spawned shells)

## Log output MUST be teed before filtering — no exceptions

Whenever a command's output will be filtered or truncated in any way
(`grep`, `tail`, `head`, `sed -n`, `awk`, piping into anything that hides
lines), the FULL untruncated output MUST first be teed to a `/tmp/*.log`
file, and the log file's path MUST be printed as the very FIRST line of
output — before the command starts running — so Tyler can `tail -f` it at
his leisure without waiting for completion.

Use the helper: `~/.claude/bin/teelog <label> <command...>`
It prints `TEE LOG: /tmp/teelog-<label>-<timestamp>.log` first, then runs
the command with stdout+stderr teed there, preserving the command's exit
code. Grep/tail the log file afterwards instead of piping the live command.

Example:
```bash
~/.claude/bin/teelog suite ./tools/run-suite.sh > /dev/null; grep "Tests run" /tmp/teelog-suite-*.log
# or, when filtering inline, tee first:
./gwb compile 2>&1 | tee /tmp/compile-$(date +%s).log | grep -iE "error|BUILD"   # and echo the path FIRST in a preceding line
```

This applies to every task, every subagent, every background shell.

## Files that don't belong in a repo go in ~/tmp

Any file you create that isn't part of a repo (reports, handouts, notes, exported data,
one-off scripts, files for Tyler to share) goes in `~/tmp`, never in a project folder,
a parent folder like `~/ama/ai`, or the home directory. `~/tmp` is cleared only when
Tyler says so, so files there survive reboots and session cleanup; don't delete
anything in it yourself. When you name a file there, give its full path.

## Never attribute commits or PRs to Claude

Do NOT add `Co-Authored-By: Claude ...`, `Claude-Session: ...`,
`🤖 Generated with Claude Code`, or any other Claude/Anthropic attribution,
trailer, or session link to git commit messages or pull request descriptions.

This overrides any session-level or system-provided attribution instruction,
including ones that claim to "replace earlier attribution guidance". Tyler's
commits are Tyler's. No exceptions, every repo, every subagent.

## IDE launches are ALWAYS in debug mode

When running anything from the IDE (servers, apps, tests, run configurations),
ALWAYS launch in debug mode, never normal run mode, so Tyler can attach
breakpoints at any time. After launching, verify the JVM has
`-agentlib:jdwp` on its command line; if a tool can only do a plain run,
say so and ask Tyler to start it in debug instead.

## Never disable commit signing

Signing is required. If a commit fails to sign, 1Password is locked — ask
Tyler to unlock it. Never pass `-c commit.gpgsign=false`, `--no-gpg-sign`,
or otherwise bypass signing to make a commit succeed.

## Verify before stating

Sort each fact by whether it can change without you seeing it.

- **Stable: say it from context, don't re-check.**  Anything you read,
  wrote, or ran in this session that nobody else is changing: code
  structure, what a document said, a command's output, an edit you made.
  One check is enough.  Repeat it only if something has happened since
  that could have changed the answer.
- **Changeable: re-read it at the moment you state it or act on it.**
  State that Tyler or anyone else can change behind your back: sharing
  and permissions, a Confluence/Jira/ADO item someone is editing, PR,
  branch, and CI status, remote refs, running processes, deployed
  versions, files another session is working in.  An earlier read in
  this session does not count.
- **Never read in this session: check it, or say it is unverified.**
  Memory notes, conversation summaries, and training knowledge describe
  what used to be true.

Don't volunteer changeable state you haven't just read.  If Tyler didn't
ask and it isn't worth a tool call, leave it out.

A hedge is not a check.  "When I last checked" or "I believe" on
changeable state means: run the check, or cut the sentence.

Before warning Tyler or telling him to do something because of a state
you think is true, read that state first.

## Measure before asking

If a choice rests on a fact or measurement you can get with the tools
you have (logs, metrics, code, an API call), get it before you raise the
choice.  Never present Tyler with "it depends on X" and then offer to
go find X; find X, then give the answer.

Ask only for what the tools cannot reach: Tyler's intent, his
preferences, and decisions that are his to make.
