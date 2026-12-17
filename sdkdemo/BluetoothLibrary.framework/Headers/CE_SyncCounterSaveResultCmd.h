#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// 回复设备的计数保存请求（177 / 0xB1）。SDK 的接收 ACK 不包含保存结果。
@interface CE_SyncCounterSaveResultCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// 收到 DATA_TYPE_COUNTER_SAVE_REQUEST 后，原样传入该请求的轮次和请求编号。
/// App 完成保存后传 YES（01），保存失败传 NO（02）。本指令不用于查询。
- (instancetype)initWithRoundNumber:(uint32_t)roundNumber
                      requestNumber:(uint16_t)requestNumber
                            success:(BOOL)success;

@end

NS_ASSUME_NONNULL_END
