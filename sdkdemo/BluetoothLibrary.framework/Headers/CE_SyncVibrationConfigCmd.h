#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 174 版本 03 的两组独立振动参数。触发条件仍由设备和各业务指令决定。
typedef NS_ENUM(NSInteger, CEVibrationType) {
    CEVibrationTypeCounter = 0x01,  // 有效触摸计数、计数达到指定值（178）
    CEVibrationTypeReminder = 0x02, // 久未计数提醒（175）、五次礼拜提醒（180、181）
};

@interface CE_SyncVibrationConfigCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 版本 03（8 字节），只设置选中的一组参数。强度 1 弱、2 中、3 强。
/// 每次触发重复 1–20 次，每次振动 150–10000 ms，停顿 0–1000 ms。参数无效时返回 nil。
- (nullable instancetype)initWithVibrationType:(CEVibrationType)vibrationType
                                strengthLevel:(NSInteger)strengthLevel
                                  repeatCount:(NSInteger)repeatCount
                                   durationMs:(NSInteger)durationMs
                                      pauseMs:(NSInteger)pauseMs;

/// 兼容版本 02（7 字节），不区分振动类型。四项参数范围与版本 03 相同。
- (nullable instancetype)initWithStrengthLevel:(NSInteger)strengthLevel
                                   repeatCount:(NSInteger)repeatCount
                                    durationMs:(NSInteger)durationMs
                                       pauseMs:(NSInteger)pauseMs;

@end

NS_ASSUME_NONNULL_END
