#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取时间显示模式（179 / 0xB3）。
/// 在 CEProductK6ReceiveDataNoticeKey 通知中匹配 DATA_TYPE_TIME_DISPLAY_MODE，
/// 从 Data.mode 读取设备保存的模式（1 每次亮屏显示时间，2 直接显示计数，3 熄屏满 10 分钟后显示时间）。
@interface CE_RequestTimeDisplayModeCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
