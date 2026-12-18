#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 回复单条历史计数的实际保存结果（183 / 0xB7）。SDK 不代发保存成功或 34 B7。
@interface CE_SyncCounterHistoryResultCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// 原样传入 Data.recordId 和 Data.count。任一为 0 时返回 nil。
/// 已持久保存或与已存记录完全相同传 YES。写入失败或同编号内容冲突传 NO。
- (nullable instancetype)initWithRecordId:(uint32_t)recordId
                                   count:(uint16_t)count
                                 success:(BOOL)success;

@end

NS_ASSUME_NONNULL_END
