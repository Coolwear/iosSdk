#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CECounterResetMode) {
    /// 连接 App 后才可长按清零，清零前需要 App 保存计数。
    CECounterResetModeWithApp = 1,
    /// 戒指和手机均可清零。支持 183 的固件会在重连后补传历史。
    CECounterResetModeWithoutApp = 2,
    /// 仅手机可通过 163 清零，不触发 177。收到合法 183 上报后再选择此模式。
    CECounterResetModeAppOnly = 3,
};

/// 设置念珠计数器重置模式（176 / 0xB0）。
@interface CE_SyncCounterResetModeCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 仅接受 1、2、3。设置模式不会清除当前计数。
- (nullable instancetype)initWithMode:(CECounterResetMode)mode;

@end

NS_ASSUME_NONNULL_END
