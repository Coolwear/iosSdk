#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, CECounterResetMode) {
    /// 连接 App 后才可长按清零，清零前需要 App 保存计数。
    CECounterResetModeWithApp = 1,
    /// 可直接长按清零，未同步的计数会丢失。
    CECounterResetModeWithoutApp = 2,
};

/// 设置念珠计数器重置模式（176 / 0xB0）。
@interface CE_SyncCounterResetModeCmd : CE_Cmd

- (instancetype)init NS_UNAVAILABLE;

+ (instancetype)new NS_UNAVAILABLE;

/// 仅接受 With App 或 Without App 模式，其他值返回 nil。
- (nullable instancetype)initWithMode:(CECounterResetMode)mode;

@end

NS_ASSUME_NONNULL_END
