# <span id="前言">HarmonyOS ArkTS App 骨架资产盘点</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、入口及状态](#jobs-toc-heading-2)
- [二、Demo 移植边界](#jobs-toc-heading-3)
- [三、验证记录](#jobs-toc-heading-4)
- [四、头像与认证本地 HAR](#profile-interactions-20261128)
- [消息 Demo 与本地进阶列表](#advanced-messages-20261129)
- [九宫格与朋友圈](#media-grid-20261204)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：55（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

根据 [Swift UIKit App 骨架资产盘点](<../../JobsBaseConfig@JobsSwiftBaseConfigDemo/项目相关报告.md/App骨架功能盘点.md>) 核对。2026-12-20 包内目录为 19 个分组及 172 条导航路由。各条目的界面、实现及验证状态见 [逐路由对照](<./HarmonyOS 路由对照表.md>)。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、入口及状态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 资产 | 行为、默认值和生命周期 | 实现 |
| --- | --- | --- |
| 首页 → 直播项目相关 → [JobsRemoteKits](../entry/src/main/ets/ui/Sections/live-media/README.md) | 默认未共享。拒绝后继续观看，允许 30 秒内可点击练习画布，收回或过期后拒绝输入，停止时清屏。离页释放页面，授权与画面不持久化。仅在本地演示，未接入跨网会话、系统录屏或键鼠。 | [路由](../entry/src/main/ets/pages/Index.ets) · [JobsRemoteKitsLab.ets](../entry/src/main/ets/ui/Sections/live-media/JobsRemoteKitsLab.ets) · [内置资源](../entry/src/main/resources/rawfile/jobsremote.html)。本地资源校验和未签名 HAP 构建通过。调试签名证书已过期，设备运行待验。 |
| 首页 → 数据库 → [**JobsMobileDB**](../entry/src/main/ets/ui/Sections/database/README.md) | 2026-12-15。默认 A，每页 50 条。账号独立持久化，切换和页码仅在当前页生效。后台执行读写，离页丢弃回调。重开、重复确认和回滚均核对数据。确认清空仅影响当前模拟账号，万条测速单独落库。 | [MobileDatabaseLab.ets](../entry/src/main/ets/ui/Sections/database/MobileDatabaseLab.ets) · [**Node-API**](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/napi-introduction) · [本地库](../JobsByHarmonyPackages/JobsMobileDB/README.md) · [验证记录](./JobsMobileDB/verification.json)。未签名安装包已编译，运行待验。 |
| 工程与安装 | Stage 入口使用 ArkTS 和 ArkUI。默认产品的编译 SDK、目标 API 和 Hvigor 插件随所选工具链，最低兼容 API 12。终端构建默认按本机 SDK 清单选版。新克隆默认不签名。本机 `default` 产品未显式绑定签名时，Hvigor 仅在构建期间加载 Git 忽略的 `signing.local.json`。GitHub Actions 跳过本地文件并拒绝共享签名配置。OHPM 的 `hooks.postInstall` 校验 HAR 实际解析位置、目录、文案与资源。 | [构建配置](../build-profile.json5)、[签名插件](../hvigorfile.ts)、[构建入口](../Scripts/build.zsh)、[Ability](../entry/src/main/ets/entryability/EntryAbility.ets)、[安装钩子](../Scripts/postinstall.mjs) |
| 首页与开屏 | 本地图片开屏默认启用，可跳过。首页左侧打开抽屉，导航中间显示图标和双行标题，右侧功能菜单含搜索、全部展开或收缩、设置。首组默认展开，分组以编号、名称、条目数与状态展示，长按可管理置顶。 | [首页](../entry/src/main/ets/pages/Index.ets) |
| 悬浮控件 | 首页显示蓝色时间、紫色列表跳转和橙色旋转计时入口。时钟默认开，轻点进入标题居中的世界时钟，原地长按 450 毫秒后松手直接关闭。设置中的「悬浮时间」可重新开启，沿用 `clock` 保存显隐。长按移动后松手吸边，拖回起点、取消或多指中断不会关闭。时制默认 24 小时，切换后持久化。紫色入口切换列表顶部与尾部，橙色入口点按暂停和恢复本次计时。 | [首页](../entry/src/main/ets/pages/Index.ets) |
| 搜索 | 经右侧功能菜单进入独占搜索，显示输入框及取消。结果按实际首页分组和编号呈现，可按名称、类名及分组匹配。搜索历史保存在 Preferences，清空前确认，取消恢复原列表位置。 | [搜索](../entry/src/main/ets/pages/Index.ets) |
| 侧滑抽屉 | 左侧导航按钮或边缘手势打开半屏抽屉。安装日期显示在图标下方，提供用户信息、崩溃日志、最近使用、设置及关于。点击遮罩关闭。主列表默认跟随位移，可在设置持久化固定模式。崩溃日志当前为空态，日志采集待接入。 | [抽屉](../entry/src/main/ets/pages/Index.ets) |
| 设置 | 白天采用浅灰页底及白色分组。通用行显示当前状态，点击主题行按跟随系统、白天、黑夜循环。语言、开屏内容及列表文字策略从各组展开，开屏素材当前提供本地图片。默认直接进入 Demo 列表，可切换保存在本机的三项 TabBar。 | [设置](../entry/src/main/ets/pages/Index.ets) |
| 偏好 | 默认主题、语言跟随系统。系统配置由 Ability 通知界面。主题、语言、置顶、搜索记录及近期条目通过设备 Preferences 保存 | [Ability](../entry/src/main/ets/entryability/EntryAbility.ets)、[本地 HAR](../JobsByHarmonyPackages/jobs_demo/src/main/ets/DemoCore.ets) |
| 本地模块 | 私有 HAR 管理 Swift 路由、翻译映射、持久化、主题及可复用逻辑。随 App 源码交付 | [HAR 包定义](../JobsByHarmonyPackages/jobs_demo/oh-package.json5)、[entry 本地依赖](../entry/oh-package.json5) |
| 资源与刷新 | 目录及图标来自包内 rawfile。时钟、开屏和 Demo 内部计时在页面退出时释放 | [App 页面](../entry/src/main/ets/pages/Index.ets)、[资源](../entry/src/main/resources/rawfile/) |
| WebSocket 双向通信 | 搜索「WebSocket」进入 `JobsWebSocketDemoVC`。可编辑指定服务器，默认 `ws://192.168.1.15:8765`，连接后收发纯文本。地址和消息只保留在本页，离开释放连接。使用 Network Kit 原生 WebSocket。 | [连接与页面](../entry/src/main/ets/ui/Sections/networking/NetworkLab.ets) |
| 微应用白名单桥接 | 从首组进入本地 ArkWeb 教学页。默认加载随包 HTML，宿主仅开放读取宿主信息和保存草稿，保存前校验 1–140 字。草稿保存在本机 Preferences，重新加载时恢复，页面退出时注销 JS 接口。 | [ArkTS 宿主](../entry/src/main/ets/ui/Sections/micro-apps/MicroAppLab.ets)、[业务页](../entry/src/main/resources/rawfile/microapp-lesson.html) |
| 自动巡检 | 从工程根运行原生 .command 入口，默认由调用方选定在线目标。启动已安装 App，确认前台 UI 并输出步骤、截图、布局与结果。单次运行独立落盘。已用设备命令替身验证执行链和产物，实际设备待验。 | [巡检入口](../Scripts/【MacOS】🧪设备巡检.command/README.md) |

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、Demo 移植边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 计时与控件使用原生 ArkUI。计时按绝对截止时间推进，控件使用本地状态和事件处理。
- 五个数据库入口通过系统 Preferences 分开保存记录，支持新增、查询、编辑、删除及清空。关系数据库引擎及 Swift 专有 SDK 待适配。
- 网络页使用 Network Kit 的原生 HTTP 和 WebSocket。HTTP 提供本地 fixture、并发、取消和受支持的请求方法。外部服务连通性与设备运行待验。
- 本地表单、文本、随机数和剪贴板使用系统 API 或 ArkTS 本地逻辑。剪贴板读取使用系统粘贴按钮的用户授权。
- 平台专有资源、设备权限和待移植业务以逐路由状态为准。 [Demo 分发](../entry/src/main/ets/ui/Sections/shared/DemoLabs.ets)

「首页联动」子目录的第一条保留页签说明，第二条只显示标题。两条目的地仍登记为待移植。目录和本地依赖校验通过。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、验证记录 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

2026-12-12 主题配色。jobs_demo 的 ShellPalette.ets 集中明暗语义色，原有 paletteFor(theme, systemDark) 与 Palette 导出继续可用。界面沿用 ArkUI 状态与系统配置刷新。已在隔离工作副本构建 HAP。

| 验证项 | 证据范围 |
| --- | --- |
| 2026-12-14 构建签名隔离 | CLT API 24 模拟 GitHub Actions，在本地签名文件格式无效时仍生成未签名 HAP。DevEco Studio API 26 命令行在无签名配置时也成功构建。两套工具链均通过工作流的压缩包、包名、字节码和目录资源校验。共享签名配置在 CI 模式下被拒绝，本地用虚构证书路径复现 `00303107`。未使用真实证书，签名安装待复验。 |
| 2026-12-13 首页时钟 | API 26 隔离构建与签名通过（HAP SHA-256 前 12 位 `d2a5a4a719ce`）。从首页源码提取触摸与点击逻辑，模拟短按、长按阈值、轻微抖动、拖动吸边、拖回、拖动取消、长按取消、多指、提前移动及计时异常，共 10 项通过。无 HDC 目标，模拟器首次启动待许可，设备手势、世界时钟标题位置和重启持久化待验。 |
| 2026-12-02 真机调试签名与安装 | 原工程的 `default` 产品关联了 DevEco 已保存的 `default` 调试签名。API 26 构建与签名 HAP 压缩校验通过，已从 Finder 右键脚本安装到 USB 真机。首次启动遇锁屏，HDC 返回 10106102。用户解锁后重试启动，HDC 返回成功，`EntryAbility` 实测为 `FOREGROUND`。 |
| 2026-12-02 动态选择鸿蒙工具链 | MacOS 默认选中 DevEco Studio 的 API 26，显式指定 CLT 可选 API 24。两套工具链分别完成本地 HAR 校验、ArkTS 编译和未签名 HAP 压缩校验，产物目标 API 分别为 26 和 24，最低兼容 API 均为 12。DevEco Studio 已在原工程成功同步，后续签名和真机结果见上行。 |
| 2026-12-02 首页及公共界面对照 | DevEco CLI 编译、unsigned HAP 校验及鸿蒙模拟器安装通过。已实屏核对首页、右侧功能菜单、左抽屉和从抽屉进入设置后返回。主题行按跟随系统、白天、黑夜循环，即时更新当前值。黑夜模式冷启动后保留，测试结束恢复跟随系统。搜索打开时触发系统输入法首次启用授权，关键字输入和结果交互待复验。 |
| 2026-12-02 逐 Demo 复查 | 调试 HAP 使用逐路由 ID 打开页面并校验标题标识及页面结构。168 条中 52 条打开功能页、6 条打开子目录、110 条显示待移植。另通过模拟器点按验证微应用宿主回包及草稿、倒计时开始／暂停／重置、一般站内信详情、随机数生成。每项实际验证范围见逐路由表。 |
| 2026-12-01 WebSocket、巡检与本仓 CI | DevEco 6.1.1.280、API 24、JDK 17 编译并核对 unsigned HAP。HDC 未列出目标，签名安装和设备收发待验。巡检已通过 HDC 隔离夹具，覆盖成功、无效截图及多目标分流。本仓 workflow 通过 actionlint。 |
| Finder 配置与拉取（2026-11-28） | 通过更新后的 JobsFrontendTools 自动发现本机 DevEco CLI。OHPM 6.1.2.268、Hvigor 6.24.2 可用，配置与拉取均返回 0。OHPM 安装钩子验证了本地 HAR、169 条 Demo 路由、翻译与资源。 |
| 独立构建 | 在改名后的独立源码快照中，用 DevEco CLI 6.1.1.280、SDK API 24、JDK 17 完成 OHPM 安装、postInstall、ArkTS 编译和 HAP 打包 |
| 包内容 | unsigned HAP 压缩校验、应用标识 `com.jobs.harmonyos`、ArkTS 字节码和随包目录资源已核查。HAP、日志与摘要见本机 `build/LanguageSplitRegression/` |
| 运行 | HarmonyOS 6.1.1（API 24）模拟器已完成安装和界面检查。API 26 USB 真机已确认签名安装及前台启动，设备联网和平台特有手势待验。 |
| 托管构建 | [第 2 次构建](https://github.com/JobsKits/JobsHarmonyOSArkTSBaseConfigDemo/actions/runs/49206535415)在 `SignHap` 阶段因缺少开发机签名材料报 `00303107`。修复后的[未签名构建流程](../.github/workflows/native-harmonyos-build.yml)待同一提交在 GitHub 托管环境复验。 |

## 四、<span id="profile-interactions-20261128">头像与认证本地 HAR</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

功能实验室的「下拉头像为轮播图」进入 `JobsAvatarHistory`。头像集合的首项是当前头像，选入的照片保存在页面状态。点头像打开本地 `jobs_media_source_sheet` HAR 的底部来源面板，图库由 `PhotoViewPicker` 读取，相机由 `cameraPicker` 调起。取消保留当前项。展开后可查看图片和带预览的视频，ArkUI Video 启动前显示居中旋转提示，右上角可以切换声音。视频默认静音，切换页、弹层打开或进入后台停止播放。纯图片在可见且未触摸时可自动翻页。

认证门同样通过 `jobs_demo` 的 `JobsAuthDoor` 及表单请求／响应类型接入。宿主回调接收请求和记住状态，Demo 数据保留在页面。

2026-11-29 用 DevEco CLI 6.1.1.280、SDK API 24 完成 OHPM 安装、两个本地 HAR 解析、ArkTS 编译及未签名 HAP 打包。压缩校验通过，SHA-256 为 `9a292fb8b7009f6ca39e4c370bee89f2125e7f76ab1ec96dd00b59b486050180`。HDC 当前无连接设备，签名、相册／相机权限、震动、音频和媒体交互待验证。[构建产物](../entry/build/default/outputs/default/entry-default-unsigned.hap)。

[轮播 HAR](../JobsByHarmonyPackages/jobs_demo/Index.ets) · [媒体面板 HAR](../JobsByHarmonyPackages/jobs_media_source_sheet/Index.ets) · [Demo 调用](../entry/src/main/ets/ui/Sections/shared/ProfileInteractionsLab.ets)

## <span id="advanced-messages-20261129">消息 Demo 与本地进阶列表</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

「消息」有一般站内信与进阶两项。普通列表紧贴标题下方，点行进入详情。进阶通过原生半模态面板打开，默认列表，可切换双列网格。链式数据模型支持点按处理和覆盖默认滑动菜单，组件支持行内容和复选视图插槽。编辑状态以稳定记录 ID 维护多选，删除确认左删右取消，长按置顶开关默认开。示例数据为当次打开的内存数据，关闭面板释放状态。 [消息 Demo](../entry/src/main/ets/ui/Sections/feature-pages/MessageLab.ets) · [本地 HAR](../JobsByHarmonyPackages/jobs_advanced_messages/Index.ets)

DevEco CLI 6.1.1.280／API 24 在隔离工程中完成三个本地 HAR 解析、编译和无签名 HAP 打包。清除了重复的闭包刷新目录项，原刷新入口仍为待移植。设备手势及模态交互待验。

## <span id="media-grid-20261204">九宫格与朋友圈</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 资产 | 入口、状态及验证 | 代码 |
| --- | --- | --- |
| 九宫格编辑与浏览 | 「基础功能与导航容器 → 九宫格」。打开含静态图、动图、开屏视频三项，默认编辑，可切换到浏览。最多九项，编辑状态在尾部补添加项。增删和顺序属于当前页，关闭即释放。API 26 原生 HAP 已编译签名；本轮 HDC 无目标，真机震动、相机和相册待验。 | [Demo](../entry/src/main/ets/ui/Sections/basic-navigation/GridLab.ets) · [模块](../JobsByHarmonyPackages/jobs_media_grid/Index.ets) |
| 朋友圈 | 「一些常见功能模块页面 → 朋友圈」。共用九宫格只读模式，视频默认静音。正文展开、点赞和评论为当次打开的示例状态，关页释放。API 26 原生 HAP 已编译签名；本轮 HDC 无目标，真机震动、相机和相册待验。 | [Demo](../entry/src/main/ets/ui/Sections/basic-navigation/GridLab.ets) |



当前源码按首页 Section 整理。19 个原有分组的路由 ID、排序、初始值、偏好键和页面打开／退出方式沿用现有实现。具体 Demo 与跨组共享源码见[分组源码导航](<../entry/src/main/ets/ui/Sections/README.md>)。

2026-12-15 隔离副本检查已验证本地模块、171 项目录、翻译与打包资源。未签名安装包构建通过，设备运行待验。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
