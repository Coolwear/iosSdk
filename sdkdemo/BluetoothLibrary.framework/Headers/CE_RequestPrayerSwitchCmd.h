#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 仅查询全部 30 个日期槽位的礼拜开关（181 / 0xB5）。查询 180 已含开关，无需重复查询。
/// 查询应答表示设备已受理。SDK 每收到一组有效数据就通知一次，共 3 组。
/// 监听 CEProductK6ReceiveDataNoticeKey，匹配 DataType 为 DATA_TYPE_PRAYER_SWITCH。
/// Data 包含 groupIndex（1～3）、groupCount（3）、tableVersion、status（0x01 已校时、0x02 需整理、0x04 需恢复）和 records。
/// records 仅包含本组非空日期，空组返回空数组。按表版本和组号去重。每条含 year、month、day、validMask 和 enabledMask。
/// validMask 标记已设置时间的场次，enabledMask 标记开启的场次，位序见 CEPrayerMask。
@interface CE_RequestPrayerSwitchCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
