#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 查询待同步的历史计数（183 / 0xB7）。查询应答只表示设备受理。
/// 连接前监听 CEProductK6ReceiveDataNoticeKey，匹配 DATA_TYPE_COUNTER_HISTORY。
/// 重连主动补传和查询共用同一通知。deviceID 在 userInfo 顶层，Data 中包含
/// recordId、timestamp（设备本地秒，0 表示日期未知）、count（本段增量）和 isEnd。
/// isEnd 为 YES 时结束，不保存、不回复。其余记录须由 App 持久化后逐条回复。
@interface CE_RequestCounterHistoryCmd : CE_Cmd
@end

NS_ASSUME_NONNULL_END
