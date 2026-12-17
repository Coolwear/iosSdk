#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取设备保存的周期振动提醒（175 / 0xAF）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_PERIODIC_VIBRATION_REMINDER。
/// Data 包含 isOpen（0 关闭、1 开启）和 intervalMinutes（分钟）。
@interface CE_RequestPeriodicVibrationReminderCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
