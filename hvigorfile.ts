import type { HvigorPlugin } from '@ohos/hvigor';
import { appTasks, OhosPluginId, type OhosAppContext } from '@ohos/hvigor-ohos-plugin';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

// 仅在本机把 DevEco 的签名配置合入当前构建，保持仓库默认产品可独立打包。
const localSigning: HvigorPlugin = {
  pluginId: 'jobs.local-signing',
  apply(node) {
    const context: OhosAppContext = node.getContext(OhosPluginId.OHOS_APP_PLUGIN);
    const profile = context.getBuildProfileOpt();
    const product = profile.app.products?.find(item => item.name === 'default');
    if (!product) {
      throw new Error('缺少默认产品 default');
    }
    if (process.env.GITHUB_ACTIONS === 'true') {
      if (product.signingConfig || profile.app.signingConfigs?.length) {
        throw new Error('请将本机调试签名移出 build-profile.json5，CI 只构建未签名 HAP。');
      }
      return;
    }
    const file = join(node.getNodePath(), 'signing.local.json');
    if (product.signingConfig || !existsSync(file)) {
      return;
    }
    let local: NonNullable<typeof profile.app.signingConfigs>[number];
    try {
      local = JSON.parse(readFileSync(file, 'utf8'));
    } catch {
      throw new Error('无法读取 signing.local.json，请检查文件权限和 JSON 格式。');
    }
    if (local?.name !== 'default' || !local.material) {
      throw new Error('signing.local.json 需要一项名为 default 的调试签名配置。');
    }
    profile.app.signingConfigs = [
      ...(profile.app.signingConfigs ?? []).filter(item => item.name !== local.name),
      local
    ];
    product.signingConfig = local.name;
    context.setBuildProfileOpt(profile);
  }
};

export default { system: appTasks, plugins: [localSigning] };
