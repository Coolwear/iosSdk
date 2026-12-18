#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取念珠计数器重置模式（176 / 0xB0）。
/// 通过 CEProductK6ReceiveDataNoticeKey 接收配置，匹配 DataType 为 DATA_TYPE_COUNTER_RESET_MODE。
/// 从 Data.resetMode 读取当前模式（1 With App，2 Without App，3 App Only）。
@interface CE_RequestCounterResetModeCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
