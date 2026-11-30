# <span id="前言">原生 HarmonyOS ArkTS Demo</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室，使用 [**ArkTS 与 ArkUI**](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui-overview) 和 Stage 应用模型。应用包名为 `com.jobs.harmonyos`。功能目录承接 <u>[**Swift**](https://www.swift.org/)</u> UIKit 资产盘点。工程包含自己的源码、资源和本地 HAR，可单独复制并构建。

## 一、构建和运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 打开此目录，选择 `entry` 模块。命令行使用 DevEco 6.1.1.280 Command Line Tools、HarmonyOS 6.1.1 API 24 和 JDK 17。最低兼容 API 12。

```bash
export JOBS_HARMONY_CLT_HOME=/path/to/command-line-tools
zsh Tools/build.zsh
```

`ohpm install` 执行项目的 `hooks.postInstall`，检查本地 HAR、目录、翻译和启动资源。上述命令编译 unsigned HAP，设备调试使用 DevEco Studio 配置与目标设备相匹配的签名。 [华为命令行编译文档](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/ide-command-line-building-app/)

## 二、本地模块及回归 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 目录 | 用途 |
| --- | --- |
| [entry](./entry/) | Stage 应用入口、ArkTS 业务与 ArkUI 界面、随包资源 |
| [jobs_demo](./JobsByHarmonyPackages/jobs_demo/) | 工程内 HAR，管理功能、目录和本地能力 |
| [jobs_media_source_sheet](./JobsByHarmonyPackages/jobs_media_source_sheet/) | 独立 ArkUI 相册、照相、取消来源面板 |

父仓 [**GitHub Actions**](https://docs.github.com/actions) 在 ARM64 MacOS runner 核验工具包摘要、安装 HAR、执行安装钩子，编译与归档 unsigned HAP。 [Workflow](../.github/workflows/harmony-native-demo-build.yml)

交互、持久化、平台差异和验证状态见 [App 骨架资产盘点](<./项目相关报告/HarmonyOS App 骨架资产盘点.md>)及 [Demo 逐路由对照](<./项目相关报告/HarmonyOS 路由对照表.md>)。

## 三、<span id="profile-interactions">头像与认证组件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`jobs_demo` HAR 向宿主提供 `JobsAvatarHistory` 与 `JobsAuthDoor`。从功能实验室打开「下拉头像为轮播图」，点头像可从底部打开相册或拍照，下拉后横向浏览图片与视频。视频默认静音，加载完成前显示旋转提示。认证组件由宿主传入账号建议和异步提交，并通过字段与文案返回失败。详见[示例源码](./entry/src/main/ets/ui/ProfileInteractionsLab.ets)和[资产盘点](./项目相关报告/HarmonyOS%20App%20骨架资产盘点.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
