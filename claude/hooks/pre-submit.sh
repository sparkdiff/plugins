#!/bin/sh
# SparkDiff's PreToolUse hook on Bash, for Claude Code and Codex (the same
# bytes in both plugins, held equal by mcp/plugins_test.go).
#
# In a checkout linked to SparkDiff, when the command about to run holds
# `spark submit`, it prints one JSON object: one line of context pointing at
# the sparkdiff skill's At submit section (the brief, the deviations, block
# context). Anywhere else, and for any other command, it prints nothing.
# Claude Code narrows the hook to `spark submit` with its `if` field; Codex
# has no such field, so the script looks at the command itself.
#
# What it never does, and the plugin's README says so: it reads at most the
# first 64 KiB of standard input and only inside a linked checkout, opens no
# network connection, runs neither spark nor spark-mcp, never opens the
# linked repository's config file (it only checks that the file exists),
# never decides whether the command runs, prints nothing to standard error,
# and exits 0 on every path, so it never blocks a tool call. POSIX sh;
# nothing beyond the shell and head.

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
	input=$(head -c 65536)
	case $input in
	*"spark submit"*)
		printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"This command submits to SparkDiff. The At submit section of the sparkdiff skill says what a submit carries: the brief you were given, your deviations, and block context where the server offers it."}}'
		;;
	esac
fi
exit 0
