#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h:h}"
tool_root="${JOBS_HARMONY_CLT_HOME:-}"
if [[ -z "$tool_root" ]]; then
  print -u2 'Set JOBS_HARMONY_CLT_HOME to the verified HarmonyOS 6.1.1.280 command-line-tools directory.'
  exit 2
fi
node_bin="$tool_root/tool/node/bin/node"
hvigor_js="$tool_root/hvigor/hvigor/bin/hvigor.js"
ohpm_bin="$tool_root/ohpm/bin/ohpm"
export DEVECO_SDK_HOME="$tool_root/sdk"
export DEVECO_NODE_HOME="$tool_root/tool/node"
if [[ ! -x "$node_bin" || ! -f "$hvigor_js" || ! -x "$ohpm_bin" || ! -d "$DEVECO_SDK_HOME/default/openharmony/ets" ]]; then
  print -u2 'The selected HarmonyOS CLI cache lacks Node, Hvigor, OHPM or the ArkTS SDK.'
  exit 2
fi

export PATH="${node_bin:h}:$PATH"
export npm_config_offline=true
links="$(mktemp -d "${TMPDIR:-/tmp}/jobs-harmony-hvigor.XXXXXX")"
mkdir -p "$links/node_modules/@ohos"
ln -s "$tool_root/hvigor/hvigor" "$links/node_modules/@ohos/hvigor"
ln -s "$tool_root/hvigor/hvigor-ohos-plugin" "$links/node_modules/@ohos/hvigor-ohos-plugin"
function cleanup() {
  unlink "$links/node_modules/@ohos/hvigor"
  unlink "$links/node_modules/@ohos/hvigor-ohos-plugin"
  rmdir "$links/node_modules/@ohos" "$links/node_modules" "$links"
}
trap cleanup EXIT
export NODE_PATH="$links/node_modules"

cd "$project_dir"
"$ohpm_bin" install --all --strict_ssl true --retry_times 0 --fetch_timeout 10000
"$node_bin" "$hvigor_js" --mode module -p product=default -p module=entry@default assembleHap --no-daemon --no-parallel --optimization-strategy memory --offline
