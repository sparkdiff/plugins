#!/bin/sh
# Starts spark-mcp, SparkDiff's MCP server, for the plugin's MCP definition
# (the same bytes in the Claude Code and Codex plugins, held equal by
# mcp/plugins_test.go).
#
# The token: spark-mcp reads SPARK_TOKEN. When the plugin's spark_token
# option is set, Claude Code hands it to this script as SPARK_PLUGIN_TOKEN and
# it becomes SPARK_TOKEN; when the option is empty, or the client passed the
# reference through unexpanded, SPARK_TOKEN stays what the session's
# environment gave. SPARK_PLUGIN_TOKEN is removed before spark-mcp starts.
# The script never prints either value.
#
# When spark-mcp is not on PATH it says so on standard error, which the
# client keeps in its MCP log, and exits 127. Standard output is the MCP
# protocol stream: this script writes nothing there.

if [ -n "${SPARK_PLUGIN_TOKEN:-}" ]; then
	case $SPARK_PLUGIN_TOKEN in
	'${'*) ;;
	*)
		SPARK_TOKEN=$SPARK_PLUGIN_TOKEN
		export SPARK_TOKEN
		;;
	esac
fi
unset SPARK_PLUGIN_TOKEN

if ! command -v spark-mcp >/dev/null 2>&1; then
	printf '%s\n' "SparkDiff's MCP server did not start: spark-mcp is not on PATH." >&2
	exit 127
fi
exec spark-mcp "$@"
