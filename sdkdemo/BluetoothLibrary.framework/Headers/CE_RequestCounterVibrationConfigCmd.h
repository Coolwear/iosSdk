#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取设备保存的计数振动配置（178 / 0xB2）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_COUNTER_VIBRATION_CONFIG。
/// Data.mode 对应 CECounterVibrationMode（0～5）。仅自定义模式 1 的 interval 为 1～99999 次，其余均为 0。
/// 请按 mode 区分组合、末两位、每 100 次、固定及关闭模式。
@interface CE_RequestCounterVibrationConfigCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
