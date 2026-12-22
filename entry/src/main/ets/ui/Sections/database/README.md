# 数据库 Section

![Jobs出品，必属精品](https://picsum.photos/1500/400)

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在功能实验室首页展开「数据库」进入本组。以下入口与应用目录使用同一组 ID，跨组共用的实现通过源码链接定位。

## 一、<span id="details">示例与源码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 应用内入口 | 路由 ID | 源码或分派 |
| --- | --- | --- |
| [**JobsMobileDB**](./MobileDatabaseLab.ets) | `JobsMobileDBDemo` | [MobileDatabaseLab.ets](./MobileDatabaseLab.ets) |
| Core Data本地数据库示例 | `JobsCoreDataDemoVC` | 由本平台演示入口分派，支持状态以入口为准 |
| FMDB示例 | `FMDBDemoVC` | 由本平台演示入口分派，支持状态以入口为准 |
| Realm示例 | `JobsRealmDemoVC` | 由本平台演示入口分派，支持状态以入口为准 |
| WCDB 示例 | `WCDBDemoVC` | [DemoLabs.ets](<../shared/DemoLabs.ets>) |
| ObjectBox | `ObjectBoxDemoVC` | 由本平台演示入口分派，支持状态以入口为准 |

默认打开模拟账号 A，按消息编号倒序显示，每页 50 条。「重开校验」关闭再打开文件并核对计数。「回滚校验」故意触发唯一键冲突。切换至 B 可核对数据隔离。清空操作需确认，仅清除当前账号的演示消息和待发队列。「万条测速」写入独立库，页面继续显示原账号和页码。

页面从 `jobs_mobile_db` 导入 `Demo`，随应用打包两个架构的原生库。[本地库说明](../../../../../../../JobsByHarmonyPackages/JobsMobileDB/README.md)

开发版 `0.1.0-dev` 使用明文 [**SQLite**](https://www.sqlite.org/) 3.53.0，仅供模拟数据。未签名安装包已编译，运行待验。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
