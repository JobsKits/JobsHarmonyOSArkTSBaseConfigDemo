# <span id="前言">HarmonyOS ArkTS App 骨架资产盘点</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

根据 [Swift UIKit App 骨架资产盘点](<../../JobsBaseConfig@JobsSwiftBaseConfigDemo/项目相关报告.md/App骨架功能盘点.md>) 核对。保留 18 个分组与 169 条导航路由，49 条已接入、0 条部分实现、6 条为子目录、114 条待移植。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## 一、入口及状态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 资产 | 行为、默认值和生命周期 | 实现 |
| --- | --- | --- |
| 工程与安装 | Stage 入口使用 ArkTS 和 ArkUI。OHPM 的 `hooks.postInstall` 校验 HAR 实际解析位置、目录、文案与资源 | [Ability](../entry/src/main/ets/entryability/EntryAbility.ets)、[安装钩子](../Tools/postinstall.mjs) |
| 首页与开屏 | 开屏默认启用，可跳过。首组默认展开，首页分类可展开和置顶，顶部入口进入搜索、设置和抽屉 | [首页](../entry/src/main/ets/pages/Index.ets) |
| 偏好 | 默认主题、语言跟随系统。系统配置由 Ability 通知界面。主题、语言、置顶、搜索记录及近期条目通过设备 Preferences 保存 | [Ability](../entry/src/main/ets/entryability/EntryAbility.ets)、[本地 HAR](../JobsByHarmonyPackages/jobs_demo/src/main/ets/DemoCore.ets) |
| 本地模块 | 私有 HAR 管理 Swift 路由、翻译映射、持久化、主题及可复用逻辑。随 App 源码交付 | [HAR 包定义](../JobsByHarmonyPackages/jobs_demo/oh-package.json5)、[entry 本地依赖](../entry/oh-package.json5) |
| 资源与刷新 | 目录及图标来自包内 rawfile。时钟、开屏和 Demo 内部计时在页面退出时释放 | [App 页面](../entry/src/main/ets/pages/Index.ets)、[资源](../entry/src/main/resources/rawfile/) |

## 二、Demo 移植边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 计时与控件使用原生 ArkUI。计时按绝对截止时间推进，控件使用本地状态和事件处理。
- 五个数据库入口通过系统 Preferences 分开保存记录，支持新增、查询、编辑、删除及清空。关系数据库引擎及 Swift 专有 SDK 待适配。
- 网络页使用 Network Kit 的原生 HTTP 和 WebSocket。HTTP 提供本地 fixture、并发、取消和受支持的请求方法。外部服务连通性与设备运行待验。
- 本地表单、文本、随机数和剪贴板使用系统 API 或 ArkTS 本地逻辑。剪贴板读取使用系统粘贴按钮的用户授权。
- 平台专有资源、设备权限和待移植业务以逐路由状态为准。 [Demo 分发](../entry/src/main/ets/ui/DemoLabs.ets)

「首页联动」子目录的第一条保留页签说明，第二条只显示标题。两条目的地仍登记为待移植。目录和本地依赖校验通过。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## 三、验证记录 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 验证项 | 证据范围 |
| --- | --- |
| Finder 配置与拉取（2026-11-28） | 通过更新后的 JobsFrontendTools 自动发现本机 DevEco CLI。OHPM 6.1.2.268、Hvigor 6.24.2 可用，配置与拉取均返回 0。OHPM 安装钩子验证了本地 HAR、169 条 Demo 路由、翻译与资源。 |
| 独立构建 | 在改名后的独立源码快照中，用 DevEco CLI 6.1.1.280、SDK API 24、JDK 17 完成 OHPM 安装、postInstall、ArkTS 编译和 HAP 打包 |
| 包内容 | unsigned HAP 压缩校验、应用标识 `com.jobs.harmonyos`、ArkTS 字节码和随包目录资源已核查。HAP、日志与摘要见本机 `build/LanguageSplitRegression/` |
| 运行 | 当前 HDC 无已连接设备。待验证签名、安装、设备联网和实机交互 |
| 托管构建 | workflow 语义及脚本在本机校验，GitHub 托管运行待触发。 [HarmonyOS Actions](../../.github/workflows/harmony-native-demo-build.yml) |

## 四、<span id="profile-interactions-20261128">头像与认证本地 HAR</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

功能实验室的「下拉头像为轮播图」进入 `JobsAvatarHistory`。头像集合的首项是当前头像，选入的照片保存在页面状态。点头像打开本地 `jobs_media_source_sheet` HAR 的底部来源面板，图库由 `PhotoViewPicker` 读取，相机由 `cameraPicker` 调起。取消保留当前项。展开后可查看图片和带预览的视频，ArkUI Video 启动前显示居中旋转提示，右上角可以切换声音。视频默认静音，切换页、弹层打开或进入后台停止播放。纯图片在可见且未触摸时可自动翻页。

认证门同样通过 `jobs_demo` 的 `JobsAuthDoor` 及表单请求／响应类型接入。宿主回调接收请求和记住状态，Demo 数据保留在页面。

2026-11-29 用 DevEco CLI 6.1.1.280、SDK API 24 完成 OHPM 安装、两个本地 HAR 解析、ArkTS 编译及未签名 HAP 打包。压缩校验通过，SHA-256 为 `9a292fb8b7009f6ca39e4c370bee89f2125e7f76ab1ec96dd00b59b486050180`。HDC 当前无连接设备，签名、相册／相机权限、震动、音频和媒体交互待验证。[构建产物](../entry/build/default/outputs/default/entry-default-unsigned.hap)。

[轮播 HAR](../JobsByHarmonyPackages/jobs_demo/Index.ets) · [媒体面板 HAR](../JobsByHarmonyPackages/jobs_media_source_sheet/Index.ets) · [Demo 调用](../entry/src/main/ets/ui/ProfileInteractionsLab.ets)

## <span id="advanced-messages-20261129">消息 Demo 与本地进阶列表</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

「消息」有一般站内信与进阶两项。普通列表紧贴标题下方，点行进入详情。进阶通过原生半模态面板打开，默认列表，可切换双列网格。链式数据模型支持点按处理和覆盖默认滑动菜单，组件支持行内容和复选视图插槽。编辑状态以稳定记录 ID 维护多选，删除确认左删右取消，长按置顶开关默认开。示例数据为当次打开的内存数据，关闭面板释放状态。 [消息 Demo](../entry/src/main/ets/ui/MessageLab.ets) · [本地 HAR](../JobsByHarmonyPackages/jobs_advanced_messages/Index.ets)

DevEco CLI 6.1.1.280／API 24 在隔离工程中完成三个本地 HAR 解析、编译和无签名 HAP 打包。清除了重复的闭包刷新目录项，原刷新入口仍为待移植。设备手势及模态交互待验。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
