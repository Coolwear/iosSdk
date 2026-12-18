# 更新记录

本文档记录 CoolWear iOS SDK、Demo 以及配套文档的重要修改。

## 2026-12-18

- 174 支持分别设置和读取计数振动、提醒振动。Demo 设置和读取时都可选择类型。用 `CE_RequestVibrationConfigCmd` 的 `initWithVibrationType:` 查询对应配置。旧版无参数查询仍可用，无法区分两组配置。
- 176 新增 `CECounterResetModeAppOnly`（03）。Demo 可直接选择「仅手机清零」，无需先同步 183。此模式下仅允许手机通过 163 清零，长按无效，不触发 177。保留 01 和默认 02，切换模式本身不会清零。
- 178 支持 0–5 共六种计数振动模式。仅自定义模式（1）允许设置间隔 `interval`，范围为 1–99999 次。其余模式填 0。
- 新增 179 时间显示模式设置和查询。支持每次亮屏显示时间、直接显示计数、连续熄屏满 10 分钟后显示时间。设备自行计时并保存模式，Demo 可读回 `Data.mode`。
- 新增 180 五次礼拜时间。按日期设置、修改或清除指定场次，查询时分 6 组返回时间和开关。
- 新增 181 礼拜开关。为已设置时间的场次独立开启或关闭提醒，查询时分 3 组返回开关。
- 180 和 181 的查询应答只表示设备是否受理。每组数据对应一条通知。App 按指令号和 `tableVersion` 分别汇总，用 `groupIndex` 去重，收齐 `groupCount` 组后合并 `records`。空组也要计入。可参考 Demo 的 `receivePrayerGroup:type:`。
- 新增 182 自动熄屏时间设置和查询。通过 `CE_SyncAutoScreenOffTimeCmd` 设置 10、20、30、40、50 或 60 秒，默认 10 秒。通过 `CE_RequestAutoScreenOffTimeCmd` 查询，从通知读取 `Data.seconds`。
- 新增 183 历史计数。通过 `CE_RequestCounterHistoryCmd` 查询待传记录，也可在重连时直接接收 `DATA_TYPE_COUNTER_HISTORY`。App 在持久保存后用 `CE_SyncCounterHistoryResultCmd` 逐条回复。`Data.isEnd` 为 `YES` 时表示本批结束，不保存、不回复。
- Demo 按设备和记录编号去重。日、周、月和累计只统计 183，时间未知的记录单列并计入总量。
- 163 和 177 的用法保持不变。
- `sdk/sdk.zip` 内含普通版 `BluetoothLibrary.framework` 和无 HealthKit 版 `BluetoothLibrary.xcframework`，工程选择其一。Demo 使用普通版。中英文接入指南和示例已更新。

## 2026-12-17

- K88 新增振动参数（174）、周期振动提醒（175）、计数器重置模式（176）、计数振动（178）的设置和查询。
- SDK 的 `deviceLogEnabled` 默认关闭设备日志（250）的控制台输出，Demo 接收区过滤这类日志。协议应答和 App 通知仍正常发送。
- sdk路径里面的sdk.zip压缩包，XCFramework是不带HealthKit，BluetoothLibrary.framework带苹果健康
- 中英文指南和 Demo 使用指南分别补充设置、查询和设备上报示例。

## 2026-12-09

- 增加皮肤温度主动测量命令 `CE_SyncBodyTempCmd`（`46 / 0x2E`），支持开始和停止，并解析实时温度上报。Demo 增加测量入口，中英文指南同步更新。
- 将第 7 章设备上报按 19 个 DataType 逐条拆开，每种上报独立说明用途、字段和 Objective-C 解析，并从指令章节提供跳转。
- 将新增蓝牙命令拆为 16 个独立小节，补充用途、参数、Objective-C 示例、Demo 操作和回包字段。新增设备上报按类型说明。

## 2026-12-08

- SDK 增加马达振动强度命令 `CE_SyncMotorVibrationStrengthCmd`（`171 / 0xAB`），支持弱、中、强三档，并解析设备上报的 `Data.data`。
- Demo 增加 **设置振动等级**，可选择弱、中、强并在响应区查看命令结果和设备上报。同步更新 SDK 指南。
- 修复 Demo 配对完成后未保存设备 UUID 的问题。设备意外断开时，SDK 可按已保存的 UUID 尝试重连，恢复连接后继续使用当前设备功能页。
- 移除 Demo 的 **模拟 App 进入前台** 入口。Demo 通过 **读取睡眠** 请求记录，SDK 的 `CE_RequestSleepAppOpenCmd` 仍可用于接入方 App 的前台生命周期。
- 重写新增命令的接入说明，补充 Demo 操作、Objective-C 示例、参数以及设备应答和数据通知的读取方式。

## 2026-12-07

### SDK 接口与协议

- 补齐睡眠主动请求和 App 进入前台后的睡眠同步命令。
- 增加新版闹钟配置、响铃、稍后提醒与停止响铃，补齐服药提醒及穆斯林祈祷提醒的读写和事件上报。
- 增加夜间模式、屏幕亮度、触控模式和连接震动命令，以及设备亮屏状态和蓝牙名称上报。
- 增加新运动实时数据和分钟记录、身体恢复数据、通用提醒事件及设备日志解析。硬件信息回包增加设备类型和固件上报的 OTA 数据块大小字段。

### Demo

- 在设备功能列表末尾增加 15 个协议操作入口，覆盖睡眠请求、提醒和新版闹钟读写、夜间模式、屏幕亮度、震动和触控。命令结果、回包和设备主动上报显示在原有响应区。

### 分发包

- 重新构建 iOS arm64 框架，同步 Demo 内嵌框架和 `sdk.zip`。分发框架的最低部署版本为 iOS 13.0。

### 文档

- 中英文 SDK 指南、中文 Markdown 使用指南、框架 DocC 和源码 README 补充新增命令与回包字段说明。

## 2026-10-24

### 文档

- 明确 `clearFlag` 必须设置为 `1`。
- 计数器清除流程：清除命令成功后，设备会自动上报 `DATA_TYPE_COUNTER`，无需再次发送读取命令。
- 明确应监听 `CEProductK6ReceiveDataNoticeKey` 中的 `DATA_TYPE_COUNTER` 上报，以确认清除结果。
- 更新中文、英文文档的计数器章节、命令表和 DataType 枚举表。
- 中文 SDK 文档增加计数器数据结构、读取方法、清除方法和回包处理示例。
- 英文 SDK 文档增加对应的 Counter 说明和 Objective-C 示例。
- 中英文命令表增加 `CE_RequestCounterInfoCmd` 和 `CE_SyncClearCounterCmd`。
- 中英文 DataType 枚举表增加 `DATA_TYPE_COUNTER (163 / 0xA3)`。


### Demo

- 增加“计数器”功能，用于读取设备当前计数值。
- 增加“清除计数器”功能，用于清除设备计数值。
- 增加计数器数据显示，读取结果来自 `Data.counterNum`。

### SDK 接口

- 读取计数器：`CE_RequestCounterInfoCmd`。
- 清除计数器：`CE_SyncClearCounterCmd`，`clearFlag` 固定传 `1`。
- 数据类型：`DATA_TYPE_COUNTER`，十进制值为 `163`，十六进制值为 `0xA3`。
- 计数器回包通过 `CEProductK6ReceiveDataNoticeKey` 通知返回，回包类型为 `DATA_TYPE_COUNTER`。


### 文档

