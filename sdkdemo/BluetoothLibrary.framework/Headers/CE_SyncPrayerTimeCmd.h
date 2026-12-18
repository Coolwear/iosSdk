#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 180、181 共用的场次掩码，可按位组合。
typedef NS_OPTIONS(NSInteger, CEPrayerMask) {
    CEPrayerMaskFajr    = 1 << 0,  // 晨礼
    CEPrayerMaskDhuhr   = 1 << 1,  // 晌礼
    CEPrayerMaskAsr     = 1 << 2,  // 晡礼
    CEPrayerMaskMaghrib = 1 << 3,  // 昏礼
    CEPrayerMaskIsha    = 1 << 4,  // 宵礼
    CEPrayerMaskAll     = 0x1F,
};

static inline BOOL CEPrayerValidDate(NSInteger year, NSInteger month, NSInteger day) {
    static const uint8_t days[] = {31,28,31,30,31,30,31,31,30,31,30,31};
    if (year < 2000 || year > 2099 || month < 1 || month > 12 || day < 1) { return NO; }
    return day <= days[month - 1] + (month == 2 && year % 4 == 0);
}

/// 设置或清除指定日期的礼拜时间（180 / 0xB4）。
/// 支持 2000～2099 年有效公历日期，mask 至少选一场，参数无效时返回 nil。
@interface CE_SyncPrayerTimeCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// minutes 仅包含选中场次，按晨、晌、晡、昏、宵的顺序传入当地时间距午夜的整数分钟数（0～1439）。
/// 例如 mask 为 CEPrayerMaskFajr | CEPrayerMaskIsha 时，@[@330, @1175] 表示 05:30 和 19:35。
/// 新场次默认关闭，写入成功后用 181 开启。修改已有时间会保留原开关。
- (nullable instancetype)initWithYear:(NSInteger)year
                               month:(NSInteger)month
                                 day:(NSInteger)day
                                mask:(CEPrayerMask)mask
                             minutes:(NSArray<NSNumber *> *)minutes;

/// 清除所选场次的时间和开关。清除最后一场后释放该日期。
- (nullable instancetype)initClearWithYear:(NSInteger)year
                                    month:(NSInteger)month
                                      day:(NSInteger)day
                                     mask:(CEPrayerMask)mask;

/// 仅在设备要求整理或恢复时使用（状态码 0x23、0x24 或表状态位 0x02、0x04）。
/// 必须先完成 180 全表查询并保留可信备份，不得用异常表覆盖备份。
/// 在同一连接内紧接着传入该次查询的 tableVersion。超时或断连后先重新查询，禁止直接重试维护。
- (instancetype)initMaintenanceWithTableVersion:(uint32_t)tableVersion;

@end

NS_ASSUME_NONNULL_END
