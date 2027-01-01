#!/bin/bash
# What the action does, once the repository is there. All that comes from outside comes by the environment: nothing of it is read as a command.
set -euo pipefail
stop() { echo "::error title=azet::$1"; exit 2; }
[ -n "$AZET_API_KEY" ] || stop "There is no key. Add the secret AZET_API_KEY (gh secret set AZET_API_KEY) and hand it over as api-key. A pull request from a fork gets no secrets."
if [ -z "$AZET_PROMPT" ]; then
  [ -n "$AZET_PULL" ] || stop "Say what azet should do (prompt), or run this on a pull request."
  AZET_PROMPT="/review #$AZET_PULL and post what you find as one comment on the pull request. If there is nothing, post nothing."
fi

from=https://azet.io/install.sh; [ -z "$AZET_WANTED" ] || from="https://github.com/azet-llc/azet/releases/download/v${AZET_WANTED#v}/install.sh"
curl -fsSL --retry 3 "$from" -o "$RUNNER_TEMP/azet-install.sh" || stop "azet could not be fetched from $from"
sh "$RUNNER_TEMP/azet-install.sh" > "$RUNNER_TEMP/azet-install.log" 2>&1 || { cat "$RUNNER_TEMP/azet-install.log"; stop "azet could not be installed"; }
azet="$HOME/.azet/bin/azet"; "$azet" -v

# whoever commits here without a name of their own does so as GitHub's bot
git config user.name > /dev/null || { git config user.name "github-actions[bot]"; git config user.email "41898282+github-actions[bot]@users.noreply.github.com"; }

read -r -a more <<< "$AZET_ARGS"; said="$RUNNER_TEMP/azet-answer.md"; rm -f "$said"
[ -z "$AZET_MAX_CREDITS" ] || more+=(--max-credits "$AZET_MAX_CREDITS"); [ -z "$AZET_MAX_STEPS" ] || more+=(--max-steps "$AZET_MAX_STEPS")
unset AZET_PULL AZET_MAX_CREDITS AZET_MAX_STEPS AZET_ARGS AZET_WANTED; task="$AZET_PROMPT"; unset AZET_PROMPT
code=0; "$azet" -p ${more[@]+"${more[@]}"} -- "$task" | tee "$said" || code=$?

end="azet-$RANDOM$RANDOM$RANDOM"; { echo "answer<<$end"; cat "$said"; echo; echo "$end"; } >> "$GITHUB_OUTPUT"
{ echo "### azet"; echo; cat "$said"; echo; } >> "$GITHUB_STEP_SUMMARY"
exit "$code"
