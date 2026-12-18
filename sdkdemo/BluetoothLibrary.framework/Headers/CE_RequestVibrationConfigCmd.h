#import <BluetoothLibrary/CE_SyncVibrationConfigCmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 读取振动参数（174 / 0xAE）。结果通过 CEProductK6ReceiveDataNoticeKey 返回。
/// Data 中的 strengthLevel、repeatCount、durationMs、pauseMs 分别为强度、次数、振动和停顿时长（毫秒）。
/// init 或 new 保留旧版无参数查询，不能区分两类振动。
@interface CE_RequestVibrationConfigCmd : CE_Cmd

/// 分别查询计数振动或提醒振动。返回的 vibrationType 对应本次查询的类型。类型无效时返回 nil。
- (nullable instancetype)initWithVibrationType:(CEVibrationType)vibrationType;

@end

NS_ASSUME_NONNULL_END
