#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 设置周期振动提醒（175 / 0xAF）。开关关闭时仍保存指定的间隔。
@interface CE_SyncPeriodicVibrationReminderCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 间隔可选 30、60、90 或 120 分钟，其他值返回 nil。
- (nullable instancetype)initWithIsOpen:(BOOL)isOpen intervalMinutes:(NSInteger)intervalMinutes;

@end

NS_ASSUME_NONNULL_END
