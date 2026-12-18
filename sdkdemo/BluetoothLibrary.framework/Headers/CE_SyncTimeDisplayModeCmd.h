#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CETimeDisplayMode) {
    /// 每次亮屏显示时间（默认）。
    CETimeDisplayModeAlways = 1,
    /// 直接显示计数。
    CETimeDisplayModeCountOnly = 2,
    /// 连续熄屏满 10 分钟后再亮屏才显示时间，否则显示计数。
    CETimeDisplayModeAfterTenMinutes = 3,
};

/// 设置时间显示模式（179 / 0xB3）。设备保存设置并自行计算熄屏时长。
@interface CE_SyncTimeDisplayModeCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

- (nullable instancetype)initWithMode:(CETimeDisplayMode)mode;

@end

NS_ASSUME_NONNULL_END
