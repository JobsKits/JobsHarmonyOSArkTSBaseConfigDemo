#!/bin/zsh
# shell: zsh

project_dir="${0:A:h:h}"
links=''

read_toolchain() {
  local root="$1" manifest="$1/sdk/default/openharmony/ets/oh-uni-package.json"
  tools_dir="$root"
  node_home="$root/tool/node"
  if [[ -d "$root/tools/node" ]]; then
    tools_dir="$root/tools"
    node_home="$tools_dir/node"
  fi
  [[ -x "$node_home/bin/node" && -x "$tools_dir/ohpm/bin/ohpm" &&
    -f "$tools_dir/hvigor/hvigor/bin/hvigor.js" &&
    -f "$tools_dir/hvigor/hvigor-ohos-plugin/package.json" &&
    -d "$root/sdk/default/hms/ets" && -r "$manifest" ]] || return 1
  sdk_api="$(/usr/bin/plutil -extract apiVersion raw -o - "$manifest" 2>/dev/null)" || return 1
  sdk_version="$(/usr/bin/plutil -extract version raw -o - "$manifest" 2>/dev/null)" || return 1
  [[ "$sdk_api" == <1-> && "$sdk_version" =~ '^[0-9]+(\.[0-9]+)+$' ]]
}

select_toolchain() {
  local candidate best_api=0 best_version=''
  if [[ -n "${JOBS_HARMONY_CLT_HOME:-}" ]]; then
    tool_root="${JOBS_HARMONY_CLT_HOME:A}"
    [[ "$tool_root" == *.app ]] && tool_root="$tool_root/Contents"
  else
    autoload -Uz is-at-least
    for candidate in /Applications/*DevEco*.app/Contents(N/) "$HOME"/Applications/*DevEco*.app/Contents(N/) \
      "$HOME/Library/Application Support/JobsHarmonySimulator"/clt-*(N/); do
      read_toolchain "$candidate" || continue
      if (( sdk_api > best_api )) || { (( sdk_api == best_api )) && is-at-least "$best_version" "$sdk_version"; }; then
        tool_root="$candidate"
        best_api="$sdk_api"
        best_version="$sdk_version"
      fi
    done
  fi
  if [[ -z "$tool_root" ]] || ! read_toolchain "$tool_root"; then
    print -u2 '未找到完整的鸿蒙工具链。请安装 DevEco Studio，或用 JOBS_HARMONY_CLT_HOME 指向已校验的 Command Line Tools。'
    return 2
  fi
}

cleanup() {
  local module
  for module in hvigor hvigor-ohos-plugin; do
    if [[ -L "$links/node_modules/@ohos/$module" ]]; then
      unlink "$links/node_modules/@ohos/$module"
    fi
  done
  rmdir "$links/node_modules/@ohos" "$links/node_modules" "$links"
}

main() {
  set -euo pipefail
  setopt NO_NOMATCH
  local tool_root='' tools_dir node_home sdk_api sdk_version
  select_toolchain || return $?
  export DEVECO_SDK_HOME="$tool_root/sdk"
  export DEVECO_NODE_HOME="$node_home"
  if [[ -x "$tool_root/jbr/Contents/Home/bin/java" ]]; then
    export JAVA_HOME="$tool_root/jbr/Contents/Home"
  fi
  export PATH="$node_home/bin:$PATH"
  export npm_config_offline=true
  print -r -- "HarmonyOS SDK API $sdk_api ($sdk_version) · $DEVECO_SDK_HOME"

  links="$(mktemp -d "${TMPDIR:-/tmp}/jobs-harmony-hvigor.XXXXXX")"
  mkdir -p "$links/node_modules/@ohos"
  trap cleanup EXIT
  ln -s "$tools_dir/hvigor/hvigor" "$links/node_modules/@ohos/hvigor"
  ln -s "$tools_dir/hvigor/hvigor-ohos-plugin" "$links/node_modules/@ohos/hvigor-ohos-plugin"
  export NODE_PATH="$links/node_modules"

  cd "$project_dir"
  "$tools_dir/ohpm/bin/ohpm" install --all --strict_ssl true --retry_times 0 --fetch_timeout 10000
  "$node_home/bin/node" "$tools_dir/hvigor/hvigor/bin/hvigor.js" --mode module -p product=default -p module=entry@default assembleHap --no-daemon --no-parallel --optimization-strategy memory --offline
}

main "$@"
