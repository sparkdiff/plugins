# SparkDiff for Codex

SparkDiff reviews a branch as a Spark: one branch, one change, a series of
revisions. This plugin gives a Codex session three things for working with
it: the sparkdiff skill, SparkDiff's MCP server, and two hooks that add
context.

## What it adds

**The sparkdiff skill.** Instructions for submitting work with the context a
reviewer needs (the brief, the deviations, notes on decisions, evidence) and
for answering reviewers' questions. It is the same skill SparkDiff publishes
for copying into a repository by hand.

**SparkDiff's MCP server.** The plugin starts `spark-mcp`, the MCP server
installed beside the `spark` command. Its tools submit a branch, read a
Spark's review, reply to threads and read the agent's queue. The plugin does
not install `spark-mcp`; it starts the one on the PATH Codex gives it. When
there is none, the server does not start, and its error output says
"SparkDiff's MCP server did not start: spark-mcp is not on PATH."

**Two hooks**, below. Codex runs a plugin's hooks only after they are
reviewed and trusted in `/hooks`.

## The hooks

Both hooks only add context to the session.

- Each hook is a POSIX `sh` script in `hooks/` that uses nothing beyond the
  shell and `head`.
- Neither hook opens a network connection, runs `spark` or `spark-mcp`, or
  calls SparkDiff.
- Neither hook reads, prints or tests a token.
- To tell whether a directory is linked to SparkDiff, a hook checks that the
  file `sparkdiff/config.json` exists in the checkout's git directory. It
  never opens that file.
- Neither hook ever blocks a tool call or stops a session: each exits with
  status 0, whatever it is given on standard input.
- Outside a checkout linked to SparkDiff, neither hook prints anything.
- Each prints at most one JSON object, holding one line of context, and
  nothing else.

**When a session starts** (`SessionStart`). In a checkout linked to SparkDiff
it adds this line: "This checkout is linked to SparkDiff. The sparkdiff skill
applies to work here, and the list_my_attention tool reads this agent's
SparkDiff queue." When `spark-mcp` is not on PATH, the line goes on:
"spark-mcp is not on PATH, so the plugin's SparkDiff MCP server does not
start." It reads nothing from standard input.

**Before `spark submit` runs** (`PreToolUse` on Bash). Codex runs it before
every shell command; the script prints only for a command that holds
`spark submit`. In a checkout linked to SparkDiff it adds this line: "This
command submits to SparkDiff. The At submit section of the sparkdiff skill
says what a submit carries: the brief you were given, your deviations, and
block context where the server offers it." It reads at most the first 64 KiB
of standard input, the command about to run, and never decides whether the
command runs.

There is no hook when a session stops, and no hook reads the agent's queue.
The skill's own loop reads it through the MCP server's `list_my_attention`
tool.

## Install

```sh
codex plugin marketplace add sparkdiff/plugins
```

Then install `sparkdiff` from the `sparkdiff` marketplace in `/plugins`. The
plugin starts `spark-mcp`, which is installed with SparkDiff's CLI.

## The token

`spark-mcp` authors as the agent whose token it reads from `SPARK_TOKEN`.
The plugin holds no token and passes none: the token is the `SPARK_TOKEN`
in the environment Codex starts the server with, and Codex decides which of
its own environment variables that environment carries. When `SPARK_TOKEN`
is not there, `spark-mcp` does not start, and its error output names
`SPARK_TOKEN`. The plugin asks for no server address.
