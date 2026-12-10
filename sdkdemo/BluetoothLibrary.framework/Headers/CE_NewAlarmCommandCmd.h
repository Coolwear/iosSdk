//
//  CE_NewAlarmCommandCmd.h
//  CLBluetoothModule
//
//  Created by Codex on 2026/7/3.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

@interface CE_NewAlarmCommandCmd : CE_Cmd

@property (nonatomic, assign) uint8_t idx;
@property (nonatomic, assign) uint8_t action;

- (instancetype)initWithIdx:(NSInteger)idx;
- (instancetype)initWithIdx:(NSInteger)idx action:(NSInteger)action;

@end

NS_ASSUME_NONNULL_END
