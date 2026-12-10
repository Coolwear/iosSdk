#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

/// Starts and stops a live skin-temperature measurement on supported devices.
@interface CE_SyncBodyTempCmd : CE_Cmd

/// Set to 1 to start or 0 to stop.
@property (nonatomic, assign) uint8_t onoff;

- (instancetype)initWithOnoff:(NSInteger)onoff;

@end

NS_ASSUME_NONNULL_END
