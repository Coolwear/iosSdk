#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CECounterVibrationMode) {
    CECounterVibrationModeDefault = 0,       // 组合振动，每 100 次中的第 33、66、99、100 次
    CECounterVibrationModeCustom = 1,        // 自定义，每累计 interval 次
    CECounterVibrationModeLastTwoDigits = 2, // 末两位为 33、66、99 时振动
    CECounterVibrationModeEveryHundred = 3,  // 每 100 次振动
    CECounterVibrationModeFixed = 4,         // 仅第 33、66、99 次，不循环
    CECounterVibrationModeOff = 5,           // 正常计数，关闭计数振动
};

/// 设置计数振动配置（178 / 0xB2）。
@interface CE_SyncCounterVibrationConfigCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 自定义模式的 interval 为 1 至 99999 次，其余模式必须填 0。
+ (BOOL)isValidMode:(CECounterVibrationMode)mode interval:(NSInteger)interval;

/// 参数无效时返回 nil。旧固件不支持新模式时，设备可能返回参数错误 0x07。
- (nullable instancetype)initWithMode:(CECounterVibrationMode)mode interval:(NSInteger)interval;

@end

NS_ASSUME_NONNULL_END
