//
//  CE_SyncNewAlarmCmd.h
//  CLBluetoothModule
//
//  Created by Codex on 2026/7/3.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

@interface CE_NewAlarmItem : NSObject

@property (nonatomic, assign) uint8_t idx;                 // 1 ~ 16
@property (nonatomic, assign) uint8_t type;                // reserved
@property (nonatomic, assign) uint8_t status;              // 0: deleted, 1: closed, 2: open
@property (nonatomic, assign) uint8_t weekRepeat;          // bit7 repeat flag, b0 Sunday ... b6 Saturday; 0x7F means once
@property (nonatomic, assign) uint8_t hour;
@property (nonatomic, assign) uint8_t min;
@property (nonatomic, assign) uint8_t reminderCount;       // 0, 1, 3, 5, 7, 9
@property (nonatomic, assign) uint8_t reminderInterval;    // minutes
@property (nonatomic, assign) uint8_t reminderDur;         // seconds
@property (nonatomic, copy) NSString *labelName;           // UTF-8, max 30 bytes

- (instancetype)initWithIdx:(NSInteger)idx
                       type:(NSInteger)type
                     status:(NSInteger)status
                 weekRepeat:(NSInteger)weekRepeat
                       hour:(NSInteger)hour
                        min:(NSInteger)min
              reminderCount:(NSInteger)reminderCount
           reminderInterval:(NSInteger)reminderInterval
                reminderDur:(NSInteger)reminderDur
                  labelName:(NSString *)labelName;

- (NSData *)itemData;

@end

@interface CE_SyncNewAlarmCmd : CE_Cmd

// 166 设置/删除命令一次只发送一个 cw_new_alarm_t。
// 保留数组初始化是为了兼容 Swift 现有调用；实际发送取第一条。
@property (nonatomic, copy) NSArray<CE_NewAlarmItem *> *alarmItems;

- (instancetype)initWithItems:(NSArray<CE_NewAlarmItem *> *)alarmItems;

@end

NS_ASSUME_NONNULL_END
