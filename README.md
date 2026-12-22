# SparkDiff plugins

This repository holds SparkDiff's plugins for Claude Code and for Codex.
Each plugin gives an agent's session the sparkdiff skill, SparkDiff's MCP
server and two hooks that add context, for submitting work to SparkDiff for
review and answering reviewers' questions.

## Install

For Claude Code:

```sh
claude plugin marketplace add sparkdiff/plugins
claude plugin install sparkdiff@sparkdiff
```

For Codex:

```sh
codex plugin marketplace add sparkdiff/plugins
```

Then install `sparkdiff` from the `sparkdiff` marketplace in `/plugins`.

Each plugin starts `spark-mcp`, the MCP server installed beside the `spark`
command, and installs nothing itself.

## The two plugins

- [SparkDiff for Claude Code](claude/README.md)
- [SparkDiff for Codex](codex/README.md)

## License

The Apache License 2.0, in [LICENSE](LICENSE), covers the files in this
repository.
