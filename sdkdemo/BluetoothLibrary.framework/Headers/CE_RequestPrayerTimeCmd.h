#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 查询全部 30 个日期槽位的礼拜时间和开关（180 / 0xB4）。
/// 查询应答表示设备已受理。SDK 每收到一组有效数据就通知一次，共 6 组。
/// 监听 CEProductK6ReceiveDataNoticeKey，匹配 DataType 为 DATA_TYPE_PRAYER_TIME。
/// Data 包含 groupIndex（1～6）、groupCount（6）、tableVersion、status（0x01 已校时、0x02 需整理、0x04 需恢复）和 records。
/// records 仅包含本组非空日期，空组返回空数组。按表版本和组号去重。每条含 year、month、day、validMask、enabledMask 和 minutes。
/// validMask 标记已设置时间的场次，enabledMask 标记开启的场次，位序见 CEPrayerMask。
/// minutes 按晨、晌、晡、昏、宵排列，数值为距当地午夜的分钟数，未设置为 NSNull，0 表示午夜。
@interface CE_RequestPrayerTimeCmd : CE_Cmd

@end

NS_ASSUME_NONNULL_END
