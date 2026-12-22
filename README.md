# **HarmonyOS**@[**ArkTS**](https://developer.huawei.com/consumer/cn/arkts/)<font color=red>靶场项目</font>蓝皮书📘

[![HarmonyOS · ArkTS](https://img.shields.io/badge/HarmonyOS-ArkTS-2267b2)](./entry) [![HarmonyOS 最低兼容 SDK](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/main/build-profile.json5&query=%24.app.products%5B0%5D.compatibleSdkVersion&label=min%20SDK&color=0f766e)](./build-profile.json5) [![设备类型](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/main/entry/src/main/module.json5&query=%24.module.deviceTypes%5B*%5D&label=devices&color=0369a1)](./entry/src/main/module.json5) [![HAP · main](https://img.shields.io/github/actions/workflow/status/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/native-harmonyos-build.yml?branch=main&label=HAP&logo=githubactions&logoColor=white)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/actions/workflows/native-harmonyos-build.yml?query=branch%3Amain) [![GitHub Stars](https://img.shields.io/github/stars/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?style=flat&logo=github&logoColor=white&color=a66c00)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo) [![GitHub Forks](https://img.shields.io/github/forks/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?style=flat&color=2563a9)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/forks) [![未关闭的 Issue](https://img.shields.io/github/issues/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=c05621)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/issues) [![开放的 PR](https://img.shields.io/github/issues-pr/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?label=PRs&color=6554b9)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/pulls) [![最近提交](https://img.shields.io/github/last-commit/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=b43671)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/commits/main/) [![GitHub 按代码字节统计的主要语言占比](https://img.shields.io/github/languages/top/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=0f766e)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo) [![GitHub 统计的代码大小](https://img.shields.io/github/languages/code-size/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=0369a1)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/tree/main)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、构建和运行](#build)
- [二、模块依赖与页面分发](#architecture)
  - [2.1、从应用入口到本地组件](#modules)
  - [2.2、目录与页面分发](#routing)
- [三、功能实验室](#guide)
  - [3.1、首页、搜索与设置](#home)
  - [3.2、按功能找示例](#examples)
  - [3.3、九宫格与朋友圈](#media-grid)
  - [3.4、头像与认证组件](#profile-interactions)
  - [3.5、数据库与离线消息](#database)
- [四、WebSocket 局域网联调](#websocket-chat)
- [五、自动巡检与工程脚本](#automated-inspection)
  - [build.zsh](#jobs-toc-heading-14)
  - [postinstall.mjs](#jobs-toc-heading-15)
  - [【MacOS】🧪设备巡检.command](#jobs-toc-heading-16)
  - [ScriptsByAI.command](#jobs-toc-heading-17)
- [六、持续集成 GitHub Actions](#github-actions)
- [七、依赖与项目统计](#scale)
  - [7.1、工具链与直接依赖](#dependencies)
  - [7.2、代码规模](#code-size)
- [八、独立仓库与父仓引用](#repository)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：104（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

**JobsHarmonyOSArkTSBaseConfigDemo** 是 Jobs 维护的鸿蒙原生示例工程。适合从一个交互开始，沿着 ArkUI 页面、HAR 组件和系统服务理解功能如何落地。

## 一、<span id="build">构建和运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

这套原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室使用 [**ArkTS 与 ArkUI**](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui-overview) 和 Stage 应用模型。工程包含自己的源码、资源和本地 HAR，可单独复制并构建。

- **应用入口**　在 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 打开工程并选择 [entry](./entry/) 模块，应用包名为 `com.jobs.harmonyos`。
- **系统要求**　最低兼容 API 12。编译 SDK 和 Hvigor 插件使用当前 DevEco 工具链。目标 API 留空时默认跟随编译 SDK，也可在[构建配置](https://developer.huawei.com/consumer/en/doc/doccenter-deveco-studio/ide-hvigor-build-profile-app/)中显式指定。

```bash
zsh Scripts/build.zsh
```

脚本按 SDK 清单选择本机已安装的最新完整工具链，也可通过 `JOBS_HARMONY_CLT_HOME` 显式指定已校验的 DevEco Studio 或 CLT 目录。`ohpm install` 执行 `hooks.postInstall`，检查本地 HAR、目录、翻译和启动资源。新克隆的工程默认生成未签名 HAP。 [华为命令行编译文档](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/ide-command-line-building-app/)

真机调试时，用 DevEco Studio 为设备生成签名。把 `app.signingConfigs` 数组中名为 `default` 的单个对象以标准 JSON 保存到工程根目录的 `signing.local.json`，仅允许本人读写（权限 `0600`）。该文件已被 Git 忽略，复制工程时也请排除。将 IDE 写入[共享配置](./build-profile.json5)的签名项和产品签名引用移除，保留其他工程设置。

[Hvigor 插件](./hvigorfile.ts)优先使用本机已显式绑定的产品签名，否则在构建时将本地配置读入内存。[GitHub Actions](./.github/workflows/native-harmonyos-build.yml) 跳过本地文件，发现共享配置中仍有签名项或默认产品绑定了签名时会中止构建。

默认产品由[工程配置](./build-profile.json5)指定。构建未签名包时，输出在 `entry/build/default/outputs/default/entry-default-unsigned.hap`。要确认应用是否真正启动，请安装针对目标设备签名的调试包，再做[设备巡检](#automated-inspection)。

若安装后检查提示某个 HAR 缺失，先对照 [entry 的依赖表](./entry/oh-package.json5)检查本地源码和 `entry/oh_modules/` 的解析位置，再重新运行构建脚本。安装依赖后可单独执行 `node Scripts/postinstall.mjs` 检查输入。

## 二、<span id="architecture">模块依赖与页面分发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="modules">从应用入口到本地组件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[EntryAbility.ets](./entry/src/main/ets/entryability/EntryAbility.ets) 负责启动、前后台和系统配置变化。[Index.ets](./entry/src/main/ets/pages/Index.ets) 维护首页和当前路由。[jobs_demo](./JobsByHarmonyPackages/jobs_demo/) 中的 [DemoCore.ets](./JobsByHarmonyPackages/jobs_demo/src/main/ets/DemoCore.ets) 提供目录模型、翻译与本地记录。

```mermaid
flowchart TD
    A["EntryAbility.ets"] --> B["Index.ets · ArkUI"]
    B --> C["jobs_demo · DemoCore.ets"]
    B --> D["MessageLab.ets"] --> E["jobs_advanced_messages"]
    B --> F["GridLab.ets"] --> G["jobs_media_grid"]
    B --> H["ProfileInteractionsLab.ets"] --> I["jobs_media_source_sheet"]
    B --> J["MobileDatabaseLab.ets"] --> K[("JobsMobileDB / SQLite")]
    B --> L["NetworkLab.ets"] --> M["外部 HTTP 与 WebSocket 服务"]
```

### 2.2、<span id="routing">目录与页面分发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[随包目录](./entry/src/main/resources/rawfile/catalog.json)保存分组、入口和子项，[本地化表](./entry/src/main/resources/rawfile/catalog-localizations.json)提供对应文案。首页按稳定 ID 选择专用页面或[通用示例](./entry/src/main/ets/ui/Sections/shared/DemoLabs.ets)。例如 `JobsMicroApplicationDemoVC` 指向 [MicroAppLab.ets](./entry/src/main/ets/ui/Sections/micro-apps/MicroAppLab.ets)。

```mermaid
flowchart TD
    A["catalog.json + 翻译表"] --> B["Index.ets · 首页与搜索"]
    B --> C{"选中的是子目录？"}
    C -->|是| D["列出二级条目"] --> E["按入口 ID 分发"]
    C -->|否| E
    E --> F["专用页面"]
    E --> G["DemoLabs.ets · 通用交互或待移植提示"]
```

## 三、<span id="guide">功能实验室</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

第一次打开应用，可以先在「微应用与容器技术学习」中保存草稿，重载后观察网页如何从宿主取回数据。再进入「九宫格」试编辑和预览。

从「直播项目相关」打开 [JobsRemoteKits](./entry/src/main/ets/ui/Sections/live-media/README.md)，在同一台设备上轮流扮演共享者和观看者。先拒绝，再授权 30 秒。点击练习画布后收回控制，再次点击可核对拦截。仅操作内置画布，不会控制系统或连接远端。本地资源校验和未签名 HAP 构建通过。调试签名证书已过期，设备运行待验。

首页 Demo 按 Section 整理，每组的实际入口、路由及源文件见[Demo 分组导航](<./entry/src/main/ets/ui/Sections/README.md>)。

### 3.1、<span id="home">首页、搜索与设置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

首次进入可跳过图片开屏，默认展开首组。右上菜单提供搜索、全部展开或收缩和设置。按标题、分组或控制器 ID 搜索，取消时恢复首页位置。长按条目管理置顶，从左上抽屉进入最近使用。主题默认跟随系统，点按设置行可切换白天或黑夜。

应用通过 Preferences 保存语言、主题、最近使用、置顶和搜索历史。默认直接打开目录，也可在设置切换为底部标签栏。蓝色浮控打开世界时钟，紫色浮控在首尾间跳转，橙色浮控可暂停或恢复计时。抽屉中的崩溃日志只展示空态。

### 3.2、<span id="examples">按功能找示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 入口 | 可以尝试的操作 | 实现位置 |
| --- | --- | --- |
| [微应用与容器](./entry/src/main/ets/ui/Sections/micro-apps/README.md) | 保存 1–140 字的草稿，重载后读取。宿主仅开放获取信息和保存草稿的接口 | [ArkWeb 宿主](./entry/src/main/ets/ui/Sections/micro-apps/MicroAppLab.ets) · [本地网页](./entry/src/main/resources/rawfile/microapp-lesson.html) |
| [计时器](./entry/src/main/ets/ui/Sections/timers/README.md) | 连续点击或输入，比较节流与防抖，再观察多任务的独立计时 | [TimerCenter.ets](./entry/src/main/ets/ui/Sections/timers/TimerCenter.ets) · [TimerTasks.ets](./JobsByHarmonyPackages/jobs_demo/src/main/ets/TimerTasks.ets) |
| [网络请求](./entry/src/main/ets/ui/Sections/networking/README.md) | 先看本地模拟数据，再试并发、取消和[WebSocket 联调](#websocket-chat) | [NetworkLab.ets](./entry/src/main/ets/ui/Sections/networking/NetworkLab.ets) 使用 Network Kit，外部请求依赖实际服务 |
| [常见功能页面](./entry/src/main/ets/ui/Sections/feature-pages/README.md) | 在「消息」进入普通站内信或进阶系统消息，尝试详情与选择操作 | [MessageLab.ets](./entry/src/main/ets/ui/Sections/feature-pages/MessageLab.ets) · [消息组件](./JobsByHarmonyPackages/jobs_advanced_messages/) |
| [实用 UI](./entry/src/main/ets/ui/Sections/system-ui/README.md)、[工具](./entry/src/main/ets/ui/Sections/utilities/README.md) | 试按钮状态、文本输入、步进和提示框。剪贴板读取需点系统粘贴按钮授权 | [共享示例](./entry/src/main/ets/ui/Sections/shared/README.md) · [系统能力](./entry/src/main/ets/ui/Sections/system-hardware/README.md) |

[直播](./entry/src/main/ets/ui/Sections/live-media/README.md)、[设备条件编译](./entry/src/main/ets/ui/Sections/device-integrations/README.md)等分组目前保留导航入口。

### 3.3、<span id="media-grid">九宫格与朋友圈</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

「基础功能与导航容器 → 九宫格」默认进入编辑模式，点「完成编辑」切换为浏览。「一些常见功能模块页面 → 朋友圈」用同一[九宫格组件](./JobsByHarmonyPackages/jobs_media_grid/)展示静态图、动图和开屏原始视频。示例状态保留在当前页。 [ArkTS Demo](./entry/src/main/ets/ui/Sections/basic-navigation/GridLab.ets) · [独立模块](./JobsByHarmonyPackages/jobs_media_grid/Index.ets)

### 3.4、<span id="profile-interactions">头像与认证组件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`jobs_demo` HAR 向宿主提供 `JobsAvatarHistory` 与 `JobsAuthDoor`。从功能实验室打开「下拉头像为轮播图」，点头像可从[底部菜单](./JobsByHarmonyPackages/jobs_media_source_sheet/)打开相册或拍照，下拉后横向浏览图片与视频。视频默认静音，加载完成前显示旋转提示。认证组件由宿主传入账号建议和异步提交，并通过字段与文案返回失败。详见[示例源码](./entry/src/main/ets/ui/Sections/shared/ProfileInteractionsLab.ets)。

### 3.5、<span id="database">数据库与离线消息</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

「Core Data」「FMDB」「Realm」「WCDB」「ObjectBox」几个入口用系统 Preferences 分开存放样例，支持新增、查询、编辑、删除和清空。要看 SQLite 的实际读写和重复回执，请进入 [MobileDatabaseLab.ets](./entry/src/main/ets/ui/Sections/database/MobileDatabaseLab.ets)。

从首页 → 数据库 → [**JobsMobileDB**](./entry/src/main/ets/ui/Sections/database/README.md) 进入离线消息演示。[本地库](./JobsByHarmonyPackages/JobsMobileDB/README.md)通过 Node-API 桥接 SQLite，向 ArkTS 提供读写和回执接口。先写入 1,000 条，再离线发送一条。重新打开应用核对待发送为 1，点击「重复确认」后应为已发送 1、待发送 0。未签名安装包已编译，运行待验。[验证记录](./.项目相关报告/JobsMobileDB/verification.json)

默认账号为 A，每页 50 条。切换到 B 可以检查账号隔离，确认清空只影响当前模拟账号。测速单独落库。演示使用 `JobsMobileDB 0.1.0-dev` 和 `SQLite 3.53.0`，请用样例数据。

## 四、<span id="websocket-chat">WebSocket 局域网联调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Mac 打开 [WebSocket 终端工具](https://github.com/JobsKits/JobsOCBaseConfigDemo/blob/main/Scripts/tools/【MacOS】websocket_chat.command/README.md)，找到本轮显示的 `ws://IPv4:端口`。在 App 中搜索「WebSocket」，打开「WebSocket 双向通信」。地址初始为 `ws://192.168.1.15:8765`，实际地址不同时直接修改。点击「连接」后即可与电脑终端双向发送文本，点击「断开」结束本轮。

同一 Wi‑Fi 的鸿蒙真机使用 Mac 实际 LAN IPv4。模拟器使用其配置下可达的 Mac 地址。 [App 实现](./entry/src/main/ets/ui/Sections/networking/NetworkLab.ets)

用一条短消息验证两个方向。先看终端能否收到手机发出的文本，再从终端回复，并在页面查看接收记录。连接失败时先核对端口、局域网可达性和系统权限。地址和聊天记录仅在本页有效，离开后释放连接。

## 五、<span id="automated-inspection">自动巡检与工程脚本</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工程脚本](./Scripts/README.md)提供设备巡检和开发工具的使用说明。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">[build.zsh](./Scripts/build.zsh)</span><!-- jobs-toc:heading-end -->

> **目的**　用本机工具链构建调试 HAP。

- 按[构建说明](#build)选择工具链，通过 OHPM 安装本地包。
- 安装后检查通过后，Hvigor 为默认产品的 `entry` 模块执行 `assembleHap`。

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">[postinstall.mjs](./Scripts/postinstall.mjs)</span><!-- jobs-toc:heading-end -->

> **目的**　核对本地依赖、目录、文案和随包资源。

- OHPM 自动调用此检查。直接运行前先确保五个本地 HAR 已安装。
- 检查本地包解析位置、入口 ID 和原生库架构，缺件或不一致时以非零状态退出。

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">[【MacOS】🧪设备巡检.command](./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command)</span><!-- jobs-toc:heading-end -->

> **目的**　确认已安装的应用能启动并绘制界面。

- 在 DevEco Studio 启动模拟器，或连接已开启设备调试的真机。先为选定目标安装已签名的调试 HAP，再确认 `hdc list targets` 能列出目标。
- 在工程根运行下面的命令。只有一个在线目标时自动选择，多个目标通过 `--device` 指定。
- 运行时确认后启动本工程 App，检查可见界面并保存步骤、截图与结果 JSON。 [巡检脚本与参数](./Scripts/【MacOS】🧪设备巡检.command/README.md)
- 默认把截图、界面树、启动输出和 `result.json` 放到独立的系统临时目录。可用 `--output-dir` 指定已有父目录，应用数据会保留。各 Demo 的交互和网络请求需单独验证。

```bash
./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command
```

### <span id="jobs-toc-heading-17" data-jobs-toc="v2">[ScriptsByAI.command](./Scripts/ScriptsByAI.command/ScriptsByAI.command)</span><!-- jobs-toc:heading-end -->

> **目的**　为当前工程同步开发规则。构建应用可以跳过这一步。

- 查看[安装清单](./Scripts/ScriptsByAI.command/README.md)，回车继续，`Ctrl+C` 取消。自动化运行可传 `--yes`。
- 检查 Node.js 22.20 及以上、npx、Skills CLI 和 Git，再通过 npm 与 GitHub 联网取包。
- 结果写入本工程的 `.agents/skills/` 和 `skills-lock.json`，失败时按终端提示查看临时日志。

## 六、<span id="github-actions">持续集成 [**GitHub Actions**](https://docs.github.com/actions)</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工作流定义](./.github/workflows/native-harmonyos-build.yml) · [运行记录与制品](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/actions/workflows/native-harmonyos-build.yml)

向 `main` 推送、提交目标为 `main` 的拉取请求或在 Actions 页手动运行时触发。同一引用上有新运行时取消未完成的旧运行。

在 ARM64 的 `macos-15` 上使用 Temurin JDK 17。构建跳过本机签名，成功后可下载未签名 HAP。

| 阶段 | 做什么 |
| --- | --- |
| 工具链 | 从 SDL 镜像下载 CLT 6.1.1.280，校验 SHA-256、宿主架构及 SDK 目录 |
| 构建 | `zsh Scripts/build.zsh` 安装本地 HAR，执行安装后检查，再生成 `entry-default-unsigned.hap` |
| 检查安装包 | 校验 ZIP、包名 `com.jobs.harmonyos`、`ets/modules.abc` 的 PANDA 文件头，以及随包目录与源码的一致性 |
| 下载 | `jobs-native-harmonyos-arkts-unsigned-hap` 提供安装包，`jobs-native-harmonyos-arkts-logs` 汇总工具链、构建和包内容清单 |

制品保留 7 天。构建任务失败时也会尝试上传已有日志。自动检查不包含设备签名、安装或交互。设备检查见[自动巡检](#automated-inspection)。

## 七、<span id="scale">依赖与项目统计</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

截至 2026-12-20，[随包目录](./entry/src/main/resources/rawfile/catalog.json)含 19 组、172 个路由 ID（147 个一级入口、25 个二级入口），包括 6 个子目录。56 项已接入，110 项仍待移植。

### 7.1、<span id="dependencies">工具链与直接依赖</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工程模型](./hvigor/hvigor-config.json5)声明 6.1.1，[entry 锁文件](./entry/oh-package-lock.json5)已入库。按 2026-12-19 的[OHPM 清单](./entry/oh-package.json5)，应用直接引用 5 个本地 HAR，均随源码交付。JobsMobileDB 为 `0.1.0-dev`，其余本地包为 `1.0.0`。调用关系见[模块依赖图](#modules)。

原生数据库随附[许可文件](./JobsByHarmonyPackages/JobsMobileDB/LICENSE)与[第三方声明](./JobsByHarmonyPackages/JobsMobileDB/ThirdPartyNotices.txt)。本仓交付客户端和演示数据，未包含可部署后端。

### 7.2、<span id="code-size">代码规模</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 应用和组件包含 ArkTS、原生桥接、类型声明及随包网页。

| 分类 | 文件数 | 行数 | 行数占比 |
| --- | ---: | ---: | ---: |
| 业务和组件 | 33 | 4808 | 81.09% |
| 独立测试 | 0 | 0 | 0.00% |
| 配置与脚本 | 36 | 1121 | 18.91% |

```mermaid
pie showData
    title 代码行数分布
    "业务和组件" : 4808
    "配置与脚本" : 1121
```

## 八、<span id="repository">独立仓库与父仓引用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

可以独立克隆本仓，也可以从 [JobsBaseConfig](https://github.com/JobsKits/JobsBaseConfig) 检出父仓锁定的版本。[父仓登记](https://github.com/JobsKits/JobsBaseConfig/blob/main/.gitmodules)使用 `path` 指定本地目录，`url` 指定实际仓库。父仓记录的提交决定默认检出版本，`branch` 指明跟踪分支。

```ini
[submodule "JobsBaseConfig@JobsHarmonyOSArkTSBaseConfigDemo"]
	path = JobsBaseConfig@JobsHarmonyOSArkTSBaseConfigDemo
	url = https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo
	branch = main
```

| 父仓 | 按登记解析的子仓 |
| --- | --- |
| [GitHub · JobsKits](https://github.com/JobsKits/JobsBaseConfig) | [JobsHarmonyOSArkTSBaseConfigDemo](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo) |
| [Gitee · JobsGo](https://gitee.com/JobsGo/JobsBaseConfig) | 同一 [GitHub 地址](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo)。另配的 [Gitee 子仓](https://gitee.com/JobsGo/jobs-harmony-osark-tsbase-config-demo) 使用不同仓名 |

从父仓取得固定版本时，需要能访问指定地址，且对应提交仍可获取。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
