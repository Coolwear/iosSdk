//
//  YD_SyncMuslimPrayerAlarmCmd.h
//  CLBluetoothModule
//
//  Created by Codex on 2026/10/8.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// Muslim prayer reminder command.
/// Protocol: DATA_TYPE_MUSLIM_PRAYER_ALARM (172)
@interface YD_SyncMuslimPrayerAlarmCmd : CE_Cmd

@property (nonatomic, assign) Byte onoff;       // 0: off, 1: on
@property (nonatomic, assign) Byte start_hour;  // start time hour
@property (nonatomic, assign) Byte start_min;   // start time minute
@property (nonatomic, assign) Byte end_hour;    // end time hour
@property (nonatomic, assign) Byte end_min;     // end time minute
@property (nonatomic, assign) Byte interval;    // 0:30min, 1:1h, 2:2h, 3:3h
@property (nonatomic, assign) Byte week_repeat; // week alarm repeat bit set

- (instancetype)initWithOnoff:(NSInteger)onoff
                    startHour:(NSInteger)startHour
                  startMinute:(NSInteger)startMinute
                      endHour:(NSInteger)endHour
                    endMinute:(NSInteger)endMinute
                intervalLevel:(NSInteger)intervalLevel
                   weekRepeat:(NSInteger)weekRepeat;

@end

NS_ASSUME_NONNULL_END
