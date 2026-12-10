//
//  CE_SyncScreenBrightnessCmd.h
//  CLBluetoothModule
//
//  Created by coolwear0808 on 23/12/2025.
//
#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

@interface CE_SyncScreenBrightnessCmd : CE_Cmd

@property (nonatomic, assign) Byte lightLevel; // 1,2,3

@end

NS_ASSUME_NONNULL_END
