#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 设置自动熄屏时间（182 / 0xB6）。设备保存设置，每次有效计数后重新计时。
@interface CE_SyncAutoScreenOffTimeCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 仅支持 10、20、30、40、50、60 秒，设备默认 10 秒。其他值返回 nil。
- (nullable instancetype)initWithSeconds:(NSInteger)seconds;

@end

NS_ASSUME_NONNULL_END
