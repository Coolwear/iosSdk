#import <BluetoothLibrary/CE_SyncPrayerTimeCmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 设置指定日期的礼拜开关（181 / 0xB5），不修改时间。
@interface CE_SyncPrayerSwitchCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// mask 选择要修改的场次，enabledMask 选择其中要开启的场次，其余选中场次关闭。
/// 例如 mask 为 CEPrayerMaskFajr | CEPrayerMaskIsha，enabledMask 为 CEPrayerMaskFajr，表示开晨礼、关宵礼。
/// 日期无效、mask 为空或有未定义位、enabledMask 超出 mask 时返回 nil。
/// 任一选中场次尚未设时间时，设备返回 0x20，整条设置不生效。
- (nullable instancetype)initWithYear:(NSInteger)year
                               month:(NSInteger)month
                                 day:(NSInteger)day
                                mask:(CEPrayerMask)mask
                         enabledMask:(CEPrayerMask)enabledMask;

@end

NS_ASSUME_NONNULL_END
