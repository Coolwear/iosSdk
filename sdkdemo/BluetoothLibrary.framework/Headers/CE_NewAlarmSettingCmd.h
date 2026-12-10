//
//  CE_NewAlarmSettingCmd.h
//  CLBluetoothModule
//
//  Created by Codex on 2026/7/3.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(uint8_t, CE_NewAlarmGestureAction) {
    CE_NewAlarmGestureActionReminderLater = 0,
    CE_NewAlarmGestureActionReminderTerminal = 1,
};

@interface CE_NewAlarmSettingCmd : CE_Cmd

@property (nonatomic, assign) uint8_t gestureSupport;
@property (nonatomic, assign) CE_NewAlarmGestureAction action;
@property (nonatomic, assign) uint8_t call;
@property (nonatomic, assign) uint8_t alarm;

- (instancetype)initWithGestureSupport:(BOOL)gestureSupport
                                action:(NSInteger)action
                                  call:(BOOL)call
                                 alarm:(BOOL)alarm;

@end

NS_ASSUME_NONNULL_END
