#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

@interface CE_SyncVibrationConfigCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 强度 1 弱、2 中、3 强。重复次数 1–20，振动时长 150–10000 ms，停顿时长 0–1000 ms。
/// 任一参数超出范围时返回 nil。
- (nullable instancetype)initWithStrengthLevel:(NSInteger)strengthLevel
                                   repeatCount:(NSInteger)repeatCount
                                    durationMs:(NSInteger)durationMs
                                       pauseMs:(NSInteger)pauseMs;

@end

NS_ASSUME_NONNULL_END
