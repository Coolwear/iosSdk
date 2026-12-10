//
//  CE_SyncVibrateCmd.h
//  CLBluetoothModule
//
//  Created by coolwear0808 on 14/07/2026.
//
#import <BluetoothLibrary/CE_Cmd.h>

/**
 用于设置设备第一次连接震动开关
 */

/** 第一次连接震动开关*/
@interface CE_SyncVibrateCmd : CE_Cmd

+ (void)open;

+ (void)close;

/**
 0：关闭震动，1：打开震动。2:低电量弹窗震动
 */
@property (nonatomic,assign) uint8_t onoff;


/// initialize
/// @param onoff
///        打开震动发送onoff = 1.
///        关闭震动发送 onoff = 0.
- (instancetype)initWith:(NSInteger)onoff;

@end
