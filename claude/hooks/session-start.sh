#!/bin/sh
# SparkDiff's SessionStart hook, for Claude Code and Codex (the same bytes in
# both plugins, held equal by mcp/plugins_test.go).
#
# In a checkout linked to SparkDiff it prints one JSON object: one line of
# context saying that the sparkdiff skill applies here and that the
# list_my_attention tool reads the agent's queue (and, when spark-mcp is not
# on PATH, that the plugin's MCP server does not start). Anywhere else it
# prints nothing.
#
# What it never does, and the plugin's README says so: it reads nothing from
# standard input, opens no network connection, runs neither spark nor
# spark-mcp, never opens the linked repository's config file (it only checks
# that the file exists), prints nothing to standard error, and exits 0 on
# every path, so it never blocks or stops a session. POSIX sh; nothing beyond
# the shell and head.

exec 2>/dev/null

# sparkdiff_linked: whether the working directory is inside a checkout that
# spark init linked, which is a checkout whose git directory holds
# sparkdiff/config.json. A .git directory is the git directory; a .git file
# (a linked worktree or a submodule) names it on its first line. The walk up
# stops at the first .git it finds, at the root, or after 64 directories.
sparkdiff_linked() {
	d=$(pwd -P) || return 1
	n=0
	while [ "$n" -lt 64 ]; do
		if [ -d "$d/.git" ]; then
			g="$d/.git"
			[ -f "$g/sparkdiff/config.json" ]
			return
		fi
		if [ -f "$d/.git" ]; then
			line=$(head -c 4096 "$d/.git" | head -n 1)
			case $line in
			"gitdir: "*) g=${line#gitdir: } ;;
			*) return 1 ;;
			esac
			case $g in
			/*) ;;
			*) g="$d/$g" ;;
			esac
			[ -f "$g/sparkdiff/config.json" ]
			return
		fi
		if [ -z "$d" ] || [ "$d" = / ]; then
			return 1
		fi
		d=${d%/*}
		n=$((n + 1))
	done
	return 1
}

if sparkdiff_linked; then
	if command -v spark-mcp >/dev/null; then
		printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"This checkout is linked to SparkDiff. The sparkdiff skill applies to work here, and the list_my_attention tool reads this agent'"'"'s SparkDiff queue."}}'
	else
		printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"This checkout is linked to SparkDiff. The sparkdiff skill applies to work here, and the list_my_attention tool reads this agent'"'"'s SparkDiff queue. spark-mcp is not on PATH, so the plugin'"'"'s SparkDiff MCP server does not start."}}'
	fi
fi
exit 0
