# <span id="前言">原生 HarmonyOS ArkTS Demo</span>

[![HarmonyOS · ArkTS](https://img.shields.io/badge/HarmonyOS-ArkTS-2267b2)](./entry)
[![HarmonyOS 最低兼容 SDK](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/main/build-profile.json5&query=%24.app.products%5B0%5D.compatibleSdkVersion&label=min%20SDK&color=0f766e)](./build-profile.json5)
[![设备类型](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/main/entry/src/main/module.json5&query=%24.module.deviceTypes%5B*%5D&label=devices&color=0369a1)](./entry/src/main/module.json5)
[![HAP · main](https://img.shields.io/github/actions/workflow/status/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/native-harmonyos-build.yml?branch=main&label=HAP&logo=githubactions&logoColor=white)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/actions/workflows/native-harmonyos-build.yml?query=branch%3Amain)<br>
[![GitHub Stars](https://img.shields.io/github/stars/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?style=flat&logo=github&logoColor=white&color=a66c00)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo)
[![GitHub Forks](https://img.shields.io/github/forks/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?style=flat&color=2563a9)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/forks)
[![未关闭的 Issue](https://img.shields.io/github/issues/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=c05621)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/issues)
[![开放的 PR](https://img.shields.io/github/issues-pr/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?label=PRs&color=6554b9)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/pulls)
[![最近提交](https://img.shields.io/github/last-commit/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=b43671)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/commits/main/)
[![GitHub 按代码字节统计的主要语言占比](https://img.shields.io/github/languages/top/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=0f766e)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo)
[![GitHub 统计的代码大小](https://img.shields.io/github/languages/code-size/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo?color=0369a1)](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/tree/main)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室，使用 [**ArkTS 与 ArkUI**](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui-overview) 和 Stage 应用模型。应用包名为 `com.jobs.harmonyos`。功能目录承接 <u>[**Swift**](https://www.swift.org/)</u> UIKit 资产盘点。工程包含自己的源码、资源和本地 HAR，可单独复制并构建。

首页 Demo 按 Section 整理，每组的实际入口、路由及源文件见[Demo 分组导航](<entry/src/main/ets/ui/Sections/README.md>)。

从首页 → 数据库 → [**JobsMobileDB**](./entry/src/main/ets/ui/Sections/database/README.md) 进入离线消息演示。[本地库](./JobsByHarmonyPackages/JobsMobileDB/README.md)提供读写和回执接口。先写入 1,000 条，再离线发送一条。重新打开应用核对待发送为 1，点击「重复确认」后应为已发送 1、待发送 0。未签名安装包已编译，运行待验。[验证记录](./项目相关报告/JobsMobileDB/verification.json)

## 一、构建和运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 打开此目录，选择 `entry` 模块。编译 SDK、目标 API 和 Hvigor 插件随当前 DevEco 工具链，应用最低兼容 API 12。DevEco 会提示可显式配置目标 API，留空时构建自动沿用编译 SDK。 [华为构建配置说明](https://developer.huawei.com/consumer/en/doc/doccenter-deveco-studio/ide-hvigor-build-profile-app/)

```bash
zsh Scripts/build.zsh
```

脚本按 SDK 清单选择本机已安装的最新完整工具链，也可通过 `JOBS_HARMONY_CLT_HOME` 显式指定已校验的 DevEco Studio 或 CLT 目录。`ohpm install` 执行 `hooks.postInstall`，检查本地 HAR、目录、翻译和启动资源。新克隆的工程默认生成未签名 HAP。 [华为命令行编译文档](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/ide-command-line-building-app/)

真机调试时，用 DevEco Studio 为设备生成签名。把 `app.signingConfigs` 数组中名为 `default` 的单个对象以标准 JSON 保存到工程根目录的 `signing.local.json`，仅允许本人读写（权限 `0600`）。该文件已被 Git 忽略，复制工程时也请排除。将 IDE 写入[共享配置](./build-profile.json5)的签名项和产品签名引用移除，保留其他工程设置。

[Hvigor 插件](./hvigorfile.ts)优先使用本机已显式绑定的产品签名，否则在构建时将本地配置读入内存。[GitHub Actions](./.github/workflows/native-harmonyos-build.yml) 跳过本地文件，发现共享配置中仍有签名项或默认产品绑定了签名时会中止构建。

## 二、本地模块及回归 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 目录 | 用途 |
| --- | --- |
| [entry](./entry/) | Stage 应用入口、ArkTS 业务与 ArkUI 界面、随包资源 |
| [jobs_demo](./JobsByHarmonyPackages/jobs_demo/) | 工程内 HAR，管理功能、目录和本地能力 |
| [jobs_media_source_sheet](./JobsByHarmonyPackages/jobs_media_source_sheet/) | 独立 ArkUI 相册、照相、取消来源面板 |
| [工程脚本](./Scripts/README.md) | 项目级 Skills 与开发工具 |

本仓 [**GitHub Actions**](https://docs.github.com/actions) 在 ARM64 MacOS runner 使用 SDL 镜像中经摘要核验的 CLT，安装 HAR、执行安装钩子，编译并归档 unsigned HAP。 [本仓 Workflow](./.github/workflows/native-harmonyos-build.yml)

交互、持久化、平台差异和验证状态见 [App 骨架资产盘点](<./项目相关报告/HarmonyOS App 骨架资产盘点.md>)及 [Demo 逐路由对照](<./项目相关报告/HarmonyOS 路由对照表.md>)。

## 三、<span id="profile-interactions">头像与认证组件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`jobs_demo` HAR 向宿主提供 `JobsAvatarHistory` 与 `JobsAuthDoor`。从功能实验室打开「下拉头像为轮播图」，点头像可从底部打开相册或拍照，下拉后横向浏览图片与视频。视频默认静音，加载完成前显示旋转提示。认证组件由宿主传入账号建议和异步提交，并通过字段与文案返回失败。详见[示例源码](entry/src/main/ets/ui/Sections/shared/ProfileInteractionsLab.ets)和[资产盘点](./项目相关报告/HarmonyOS%20App%20骨架资产盘点.md)。

## 四、<span id="websocket-chat">WebSocket 局域网联调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Mac 打开 [WebSocket 终端工具](https://github.com/JobsKits/JobsOCBaseConfigDemo/tree/main/tools/%E3%80%90MacOS%E3%80%91websocket_chat.command)，找到本轮显示的 `ws://IPv4:端口`。在 App 中搜索「WebSocket」，打开「WebSocket 双向通信」。地址初始为 `ws://192.168.1.15:8765`，实际地址不同时直接修改。点击「连接」后即可与电脑终端双向发送文本，点击「断开」结束本轮。

同一 Wi‑Fi 的鸿蒙真机使用 Mac 实际 LAN IPv4。模拟器使用其配置下可达的 Mac 地址。 [App 实现](entry/src/main/ets/ui/Sections/networking/NetworkLab.ets)

## 五、<span id="automated-inspection">自动巡检</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 DevEco Studio 启动模拟器，或连接已开启设备调试的真机。先为选定目标安装已签名的调试 HAP，再确认 `hdc list targets` 能列出目标。

在工程根运行下面的命令。只有一个在线目标时可直接选择，多个目标通过 `--device` 指定。运行时确认后启动本工程 App，检查可见界面并保存步骤、截图与结果 JSON。 [巡检脚本与参数](./Scripts/【MacOS】🧪设备巡检.command/README.md)

```bash
./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command
```

## 九宫格与朋友圈 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

「基础功能与导航容器 → 九宫格」默认进入编辑模式，点「完成编辑」切换为浏览。「一些常见功能模块页面 → 朋友圈」用同一组件展示静态图、动图和开屏原始视频。示例状态保留在当前页。 [ArkTS Demo](entry/src/main/ets/ui/Sections/basic-navigation/GridLab.ets) · [独立模块](./JobsByHarmonyPackages/jobs_media_grid/Index.ets)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
