#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取自动熄屏时间（182 / 0xB6）。
/// 在 CEProductK6ReceiveDataNoticeKey 通知中匹配 DATA_TYPE_AUTO_SCREEN_OFF_TIME，
/// 从 Data.seconds 读取设备保存的秒数。
@interface CE_RequestAutoScreenOffTimeCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
