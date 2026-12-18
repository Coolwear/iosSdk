#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CounterHistorySaveResult) {
    CounterHistorySaveFailed,
    CounterHistorySaved,
    CounterHistoryDuplicate,
    CounterHistoryConflict
};

/// Demo 本地存储。仅处理 183 的有效历史记录，所有方法在后台串行队列执行。
@interface CounterHistoryStore : NSObject

+ (CounterHistorySaveResult)saveRecord:(NSDictionary *)record forDeviceID:(NSString *)deviceID;

/// 总量含未知日期的记录。日、周、月各列出最近 7 个有数据的时段。
+ (nullable NSDictionary *)statisticsForDeviceID:(NSString *)deviceID;

@end

NS_ASSUME_NONNULL_END
