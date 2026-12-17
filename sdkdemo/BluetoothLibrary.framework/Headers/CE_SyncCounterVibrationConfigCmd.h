#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CECounterVibrationMode) {
    CECounterVibrationModeDefault = 0,
    CECounterVibrationModeCustom = 1,
};

/// 设置计数振动配置（178 / 0xB2）。
@interface CE_SyncCounterVibrationConfigCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// interval 的单位为计数次数。默认模式填 0，自定义模式填 1 至 99999，参数无效时返回 nil。
- (nullable instancetype)initWithMode:(CECounterVibrationMode)mode interval:(NSInteger)interval;

@end

NS_ASSUME_NONNULL_END
