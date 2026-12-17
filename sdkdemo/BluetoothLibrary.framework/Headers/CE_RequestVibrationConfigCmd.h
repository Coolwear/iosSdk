#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取设备保存的振动配置（174 / 0xAE）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_VIBRATION_CONFIG。
/// Data 包含 version、strengthLevel、repeatCount、durationMs 和 pauseMs。
@interface CE_RequestVibrationConfigCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
