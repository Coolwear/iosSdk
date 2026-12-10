//
//  YD_SyncDrugUseAlarmCmd.h
//  CLBluetoothModule
//
//  Created by Codex on 2026/05/07.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// Medication reminder (eat drug) command.
/// Protocol: DATA_TYPE_DRUG_USE_ALARM (164)
@interface YD_SyncDrugUseAlarmCmd : CE_Cmd

@property (nonatomic, assign) uint8_t onoff;              // 0:off 1:on
@property (nonatomic, assign) uint32_t startTimestamp;    // UTC timestamp(s) for yyyy/MM/dd 00:00:00
@property (nonatomic, assign) uint8_t numOfDays;          // duration days
@property (nonatomic, copy) NSArray<NSString *> *timeStrings; // ["09:00", "18:30"] max 5

/// Initialize medication reminder command.
/// @param onoff Switch status. 0: off, 1: on
/// @param startTimestamp UTC timestamp(s) for yyyy/MM/dd 00:00:00
/// @param numOfDays Duration days
/// @param timeStrings Medication times, each formatted "HH:mm", max 5.
- (instancetype)initWithOnoff:(NSInteger)onoff
               startTimestamp:(uint32_t)startTimestamp
                    numOfDays:(NSInteger)numOfDays
                  timeStrings:(NSArray<NSString *> *)timeStrings;

@end

NS_ASSUME_NONNULL_END
