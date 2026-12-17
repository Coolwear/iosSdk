#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取设备保存的计数振动配置（178 / 0xB2）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_COUNTER_VIBRATION_CONFIG。
/// Data 包含 mode（0 默认、1 自定义）和 interval（默认 0，自定义 1 至 99999 次）。
@interface CE_RequestCounterVibrationConfigCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
