#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取设备保存的振动配置（174 / 0xAE）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_VIBRATION_CONFIG。
/// 查询不带参数。Data 包含 version、strengthLevel、repeatCount、durationMs 和 pauseMs。
/// 设备返回版本 03 的 8 字节配置时，另含 vibrationType（1 计数、2 提醒）。版本 02 无此字段。
@interface CE_RequestVibrationConfigCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
