#!/bin/bash
# Keeps the claude.ai Slack connector inside #weekly-numbers.
# Exit 2 blocks the tool call and shows stderr to Claude.
# Does nothing on machines without the AFS work folder.

[ -d "$HOME/Documents/work/afs" ] || exit 0

ALLOWED_CHANNEL="C0CQNCX2804"
ALLOWED_CANVAS="F0CQLJ9TGF3"

input=$(cat)
tool=$(jq -r '.tool_name // ""' <<<"$input")
action=${tool#mcp__claude_ai_Slack__}
channel=$(jq -r '.tool_input.channel_id // ""' <<<"$input")
canvas=$(jq -r '.tool_input.canvas_id // ""' <<<"$input")

block() {
  echo "Blocked by slack-channel-guard: $1. Claude may only use Slack in #weekly-numbers ($ALLOWED_CHANNEL)." >&2
  exit 2
}

case "$action" in
  slack_send_message|slack_send_message_draft|slack_schedule_message|\
  slack_read_channel|slack_read_thread|slack_add_reaction|slack_get_reactions|\
  slack_list_channel_members)
    [ "$channel" = "$ALLOWED_CHANNEL" ] || block "$action on channel '${channel:-none}'"
    ;;
  slack_complete_file_upload)
    [ "$channel" = "$ALLOWED_CHANNEL" ] || block "file upload not shared to #weekly-numbers"
    ;;
  slack_read_canvas|slack_update_canvas)
    [ "$canvas" = "$ALLOWED_CANVAS" ] || block "$action on canvas '${canvas:-none}'"
    ;;
  slack_read_file|slack_get_file_upload_url)
    ;;
  *)
    block "$action can reach beyond one channel"
    ;;
esac

exit 0
