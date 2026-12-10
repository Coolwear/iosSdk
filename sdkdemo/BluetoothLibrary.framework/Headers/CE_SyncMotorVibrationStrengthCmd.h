//
//  CE_SyncMotorVibrationStrengthCmd.h
//  CLBluetoothModule
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

@interface CE_SyncMotorVibrationStrengthCmd : CE_Cmd

/// Motor vibration strength: 1 = weak, 2 = medium, 3 = strong.
@property (nonatomic, assign) Byte strengthLevel;

@end

NS_ASSUME_NONNULL_END
