#import <UIKit/UIKit.h>
#import <BluetoothLibrary/BluetoothLibrary.h>

typedef NS_ENUM(NSInteger, PrayerDemoAction) {
    PrayerDemoSetTimes,
    PrayerDemoClearTimes,
    PrayerDemoSetSwitches,
};

@interface PrayerDemoViewController : UITableViewController
@property (nonatomic) PrayerDemoAction action;
@property (nonatomic, strong) NSDate *selectedDate;
@property (nonatomic, copy) void (^onApply)(CE_Cmd *command, NSDate *date, NSString *details);

+ (NSString *)summaryForTable:(NSDictionary *)table type:(K6_DataFuncType)type;
@end
