//
//  DemoViewController.m
//  sdkdemo
//
//  Created by coolwear on 2022/9/20.
//

#import "FuncListViewController.h"
#import "ListSwtCell.h"
#import "DialViewController.h"
#import "AppViewController.h"
#import "AlarmViewController.h"
#import "FuncModel.h"
#import "RealTestViewController.h"

typedef NS_ENUM(NSUInteger, ProtocolDemoRow) {
    ProtocolDemoReadSleep,
    ProtocolDemoReadMedicationReminder,
    ProtocolDemoReadNewAlarms,
    ProtocolDemoReadAlarmSettings,
    ProtocolDemoReadPrayerReminder,
    ProtocolDemoSetNightMode,
    ProtocolDemoSetBrightness,
    ProtocolDemoSetMedicationReminder,
    ProtocolDemoSetNewAlarm,
    ProtocolDemoControlRingingAlarm,
    ProtocolDemoSetAlarmSettings,
    ProtocolDemoSetVibration,
    ProtocolDemoSetTouchControl,
    ProtocolDemoSetPrayerReminder,
    ProtocolDemoSetVibrationIntensity,
    ProtocolDemoMeasureSkinTemperature,
    ProtocolDemoSetVibrationConfig,
    ProtocolDemoReadVibrationConfig,
    ProtocolDemoSetPeriodicVibrationReminder,
    ProtocolDemoReadPeriodicVibrationReminder,
    ProtocolDemoSetCounterResetMode,
    ProtocolDemoReadCounterResetMode,
    ProtocolDemoSetCounterVibrationConfig,
    ProtocolDemoReadCounterVibrationConfig,
    ProtocolDemoSendCounterSaveSuccess,
    ProtocolDemoViewSavedCounts,
};

static BOOL ProtocolDemoReadInteger(UITextField *field, NSInteger *value) {
    NSScanner *scanner = [NSScanner scannerWithString:field.text ?: @""];
    return [scanner scanInteger:value] && scanner.isAtEnd;
}

@interface FuncListViewController ()<UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *resultPanel;
@property (nonatomic, strong) UILabel *connectionLabel;
@property (nonatomic, strong) UILabel *lastCommandLabel;
@property (nonatomic, strong) UITextView *resultTextView;
@property (nonatomic, strong) NSMutableArray<NSString *> *resultLogs;
@property (nonatomic, strong) NSArray *data;
@property (nonatomic, assign) NSUInteger protocolDemoRowStart;
@property (nonatomic, weak) UIAlertController *savedCountsAlert;
@property (nonatomic, strong) UIButton *counterSaveButton;
@property (nonatomic, strong) NSDictionary *counterSaveRequest;
@property (nonatomic, copy) NSString *resetModeLabel;
@property (nonatomic, strong) NSNumber *expectedResetMode;
@property (nonatomic, assign) NSUInteger resetModeRequest;
@property (nonatomic, assign) BOOL resetModePending;
@property (nonatomic, assign) BOOL writingResetMode;
@property (nonatomic, weak) UIAlertController *counterVibrationAlert;
@property (nonatomic, strong) NSNumber *expectedCounterInterval;
@property (nonatomic, assign) NSUInteger counterVibrationRequest;
@property (nonatomic, assign) BOOL awaitingCounterVibration;
@property (nonatomic, assign) BOOL writingCounterVibration;

@property (nonatomic, assign) BOOL ppGswitch;
@property (nonatomic, assign) BOOL gsensorswitch;


@end

@implementation FuncListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.97 blue:0.99 alpha:1.0];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(dataReceiveFinish:) name:@"DataReceivceFinish" object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(originalDataLog:) name:@"CEOriginalDataLog" object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(counterVibrationStatusChanged:) name:ProductStatusChangeNoticeKey object:nil];
    [self initData];
    [self initUI];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(counterSavePendingChanged:) name:CECounterSavePendingDidChange object:DataReceiver.shared];
    [self updateCounterSaveButton];
    [self appendLog:NSLocalizedString(@"Waiting for commands or device response data", nil) direction:@"INFO"];
    
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    CGFloat safeTop = 0;
    CGFloat safeBottom = 0;
    if (@available(iOS 11.0, *)) {
        safeTop = self.view.safeAreaInsets.top;
        safeBottom = self.view.safeAreaInsets.bottom;
    }
    
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    CGFloat panelHeight = MIN(280, MAX(220, height * 0.36));
    self.resultPanel.frame = CGRectMake(12, height - safeBottom - panelHeight - 12, width - 24, panelHeight);
    self.tableView.frame = CGRectMake(0, safeTop, width, CGRectGetMinY(self.resultPanel.frame) - safeTop - 10);
    
    CGFloat panelWidth = self.resultPanel.bounds.size.width;
    self.connectionLabel.frame = CGRectMake(14, 12, 86, 26);
    self.lastCommandLabel.frame = CGRectMake(CGRectGetMaxX(self.connectionLabel.frame) + 8, 12, panelWidth - CGRectGetMaxX(self.connectionLabel.frame) - 22, 26);
    CGFloat textTop = 48;
    if (!self.counterSaveButton.hidden) {
        self.counterSaveButton.frame = CGRectMake(12, textTop, panelWidth - 24, 44);
        textTop += 52;
    }
    self.resultTextView.frame = CGRectMake(12, textTop, panelWidth - 24, panelHeight - textTop - 12);
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}


- (void)initData{
        
    FuncModel *dial = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Watch Face", nil) type:0 page:@"DialViewController"];
    FuncModel *app = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"App Notifications", nil) type:0 page:@"AppViewController"];
    FuncModel *alarm = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Alarm", nil) type:0 page:@"AlarmViewController"];
    FuncModel *sms = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"SMS Reminder", nil) type:1];
    FuncModel *call = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Call Reminder", nil) type:1];
    FuncModel *longsit = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Sedentary Reminder", nil) type:1];
    FuncModel *goal = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Goal Reminder", nil) type:1];
    FuncModel *water = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Drink Water Reminder", nil) type:1];
    FuncModel *time = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Time Format", nil) type:1];
    FuncModel *date = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Date Format", nil) type:1];
    FuncModel *find = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Find Band", nil) type:2];
    FuncModel *disturb = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Do Not Disturb", nil) type:1];
    FuncModel *raise = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Raise to Wake", nil) type:1];
    FuncModel *autoHr = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Auto Heart Rate", nil) type:1];
    FuncModel *takePhoto = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Remote Camera", nil) type:1];
    FuncModel *realHeartPPG = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Heart Rate PPG", nil) type:1];
    FuncModel *realGensor = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"G-Sensor Data", nil) type:1];

    FuncModel *ota = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"OTA", nil) type:2];
    FuncModel *weather = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Send Weather", nil) type:2];
    FuncModel *contact = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Contacts", nil) type:0 page:@"ContactViewController"];
    FuncModel *realhr = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Real-time Heart Rate", nil) type:2];
    FuncModel *realo2 = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Real-time Blood Pressure", nil) type:2];
    FuncModel *realbp = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Real-time Blood Oxygen", nil) type:2];
    FuncModel *realHrv= [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Real-time HRV", nil) type:2];
    FuncModel *counter = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Counter", nil) type:2];
    FuncModel *clearCounter = [[FuncModel alloc] initWithTitle:NSLocalizedString(@"Clear Counter", nil) type:2];

    self.data = @[dial, app, alarm, sms, call, longsit, goal, water, time, date, find, disturb, raise, autoHr, takePhoto, realHeartPPG, realGensor, ota, weather, contact, realhr, realo2, realbp, realHrv, counter, clearCounter];
    self.protocolDemoRowStart = self.data.count;
    NSArray<NSString *> *protocolTitles = @[
        NSLocalizedString(@"Read Sleep", nil),
        NSLocalizedString(@"Read Medication Reminder", nil),
        NSLocalizedString(@"Read New Alarms", nil),
        NSLocalizedString(@"Read Alarm Settings", nil),
        NSLocalizedString(@"Read Prayer Reminder", nil),
        NSLocalizedString(@"Set Night Mode", nil),
        NSLocalizedString(@"Set Screen Brightness", nil),
        NSLocalizedString(@"Set Medication Reminder", nil),
        NSLocalizedString(@"Set New Alarm", nil),
        NSLocalizedString(@"Control Ringing Alarm", nil),
        NSLocalizedString(@"Set Alarm Settings", nil),
        NSLocalizedString(@"Set Connection Vibration", nil),
        NSLocalizedString(@"Set Touch Control", nil),
        NSLocalizedString(@"Set Prayer Reminder", nil),
        NSLocalizedString(@"Set Vibration Intensity", nil),
        NSLocalizedString(@"Skin Temperature", nil),
        NSLocalizedString(@"Set Vibration Configuration", nil),
        NSLocalizedString(@"Read Vibration Configuration", nil),
        NSLocalizedString(@"Set Periodic Vibration Reminder", nil),
        NSLocalizedString(@"Read Periodic Vibration Reminder", nil),
        NSLocalizedString(@"Set Counter Reset Mode", nil),
        NSLocalizedString(@"Read Counter Reset Mode", nil),
        NSLocalizedString(@"Set Counter Vibration", nil),
        NSLocalizedString(@"Read Counter Vibration", nil),
        NSLocalizedString(@"Send Save Success (177)", nil),
        NSLocalizedString(@"View Saved Counts (177)", nil),
    ];
    NSMutableArray<FuncModel *> *protocolRows = [NSMutableArray arrayWithCapacity:protocolTitles.count];
    for (NSString *title in protocolTitles) {
        [protocolRows addObject:[[FuncModel alloc] initWithTitle:title type:2]];
    }
    self.data = [self.data arrayByAddingObjectsFromArray:protocolRows];
    
}

- (void)initUI{
    
    
    self.title = self.sp.name;
    
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Back", nil) style:UIBarButtonItemStylePlain target:self action:@selector(backAction:)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Clear", nil) style:UIBarButtonItemStylePlain target:self action:@selector(clearLogs)];
    
    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.showsVerticalScrollIndicator = NO;
    self.tableView.rowHeight = 55;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorInset = UIEdgeInsetsMake(0, 16, 0, 16);
    [self.view addSubview:self.tableView];
    
    self.resultPanel = [[UIView alloc] initWithFrame:CGRectZero];
    self.resultPanel.backgroundColor = UIColor.whiteColor;
    self.resultPanel.layer.cornerRadius = 8;
    self.resultPanel.layer.borderWidth = 1;
    self.resultPanel.layer.borderColor = [UIColor colorWithRed:0.86 green:0.89 blue:0.93 alpha:1.0].CGColor;
    self.resultPanel.layer.shadowColor = UIColor.blackColor.CGColor;
    self.resultPanel.layer.shadowOpacity = 0.08;
    self.resultPanel.layer.shadowRadius = 12;
    self.resultPanel.layer.shadowOffset = CGSizeMake(0, 4);
    [self.view addSubview:self.resultPanel];
    
    self.connectionLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.connectionLabel.text = NSLocalizedString(@"Response", nil);
    self.connectionLabel.textColor = UIColor.whiteColor;
    self.connectionLabel.backgroundColor = [UIColor colorWithRed:0.12 green:0.47 blue:0.85 alpha:1.0];
    self.connectionLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    self.connectionLabel.textAlignment = NSTextAlignmentCenter;
    self.connectionLabel.layer.cornerRadius = 5;
    self.connectionLabel.layer.masksToBounds = YES;
    [self.resultPanel addSubview:self.connectionLabel];
    
    self.lastCommandLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lastCommandLabel.text = NSLocalizedString(@"Last command: None", nil);
    self.lastCommandLabel.textColor = [UIColor colorWithRed:0.23 green:0.27 blue:0.33 alpha:1.0];
    self.lastCommandLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [self.resultPanel addSubview:self.lastCommandLabel];
    
    self.resultTextView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.resultTextView.editable = NO;
    self.resultTextView.selectable = YES;
    self.resultTextView.backgroundColor = [UIColor colorWithRed:0.07 green:0.09 blue:0.12 alpha:1.0];
    self.resultTextView.textColor = [UIColor colorWithRed:0.86 green:0.93 blue:1.0 alpha:1.0];
    if (@available(iOS 13.0, *)) {
        self.resultTextView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    } else {
        self.resultTextView.font = [UIFont fontWithName:@"Menlo" size:12] ?: [UIFont systemFontOfSize:12];
    }
    self.resultTextView.layer.cornerRadius = 6;
    self.resultTextView.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
    [self.resultPanel addSubview:self.resultTextView];

    // 177 已保存且待回复时，在响应区显示快捷入口。
    self.counterSaveButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.counterSaveButton.backgroundColor = self.connectionLabel.backgroundColor;
    self.counterSaveButton.layer.cornerRadius = 6;
    self.counterSaveButton.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    self.counterSaveButton.titleLabel.adjustsFontSizeToFitWidth = YES;
    [self.counterSaveButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [self.counterSaveButton addTarget:self action:@selector(sendCounterSaveSuccess) forControlEvents:UIControlEventTouchUpInside];
    [self.resultPanel addSubview:self.counterSaveButton];
    
}

- (void)dataReceiveFinish:(NSNotification *)noti{
    [self.tableView reloadData];
    if ([noti.userInfo[@"DataType"] integerValue] == DATA_TYPE_COUNTER_SAVE_REQUEST) {
        [self refreshSavedCounts];
    }
    NSString *message = [self prettyStringFromObject:noti.userInfo];
    if ([noti.userInfo[@"DataType"] integerValue] == DATA_TYPE_REAL_TEMP) {
        message = [NSString stringWithFormat:@"DATA_TYPE_REAL_TEMP\n%@", message];
    }
    if ([noti.userInfo[@"DataType"] integerValue] == DATA_TYPE_COUNTER_RESET_MODE) {
        if (CEProductK6.shareInstance.status != ProductStatus_completed) { return; }
        // 写入尚未确认时，迟到的 33 B0 不能结束写入或取消后续读回。
        if (self.writingResetMode) { return; }
        NSNumber *mode = noti.userInfo[@"Data"][@"resetMode"];
        NSNumber *expected = self.expectedResetMode;
        self.expectedResetMode = nil;
        self.resetModePending = NO;
        NSString *label = nil;
        if ([mode integerValue] == CECounterResetModeWithApp) {
            label = NSLocalizedString(@"1 · With App", nil);
        } else if ([mode integerValue] == CECounterResetModeWithoutApp) {
            label = NSLocalizedString(@"2 · Without App", nil);
        }
        self.resetModeLabel = label;
        [self.tableView reloadData];
        if (!label) {
            [self appendLog:NSLocalizedString(@"176 Invalid reset mode. Read again.", nil) direction:@"ERR"];
            return;
        }
        message = [message stringByAppendingFormat:@"\n%@", [NSString stringWithFormat:NSLocalizedString(@"176 Current reset mode %@", nil), label]];
        if (expected && ![expected isEqualToNumber:mode]) {
            [self appendLog:[message stringByAppendingFormat:@"\n%@", [NSString stringWithFormat:NSLocalizedString(@"176 Requested mode %@ differs from the device.", nil), expected]] direction:@"ERR"];
            return;
        }
    }
    if ([noti.userInfo[@"DataType"] integerValue] == DATA_TYPE_COUNTER_VIBRATION_CONFIG) {
        if (CEProductK6.shareInstance.status != ProductStatus_completed) { return; }
        self.awaitingCounterVibration = NO;
        NSDictionary *data = noti.userInfo[@"Data"];
        NSNumber *interval = data[@"interval"];
        if (!data[@"mode"] || !interval) {
            [self counterVibrationError:NSLocalizedString(@"178 Invalid device configuration. Read again.", nil)];
            return;
        }
        NSString *rule = [data[@"mode"] integerValue] == CECounterVibrationModeCustom
            ? [NSString stringWithFormat:NSLocalizedString(@"178 Custom mode. Vibrate 3 times every %@ counts.", nil), interval]
            : NSLocalizedString(@"178 Default mode. Vibrate 3 times at counts 33, 66, 99 and 100 in each cycle of 100.", nil);
        [self showCounterVibrationStatus:[interval integerValue] == 0
            ? NSLocalizedString(@"178 Current mode: Default", nil) : rule];
        message = [message stringByAppendingFormat:@"\n%@", rule];
        NSNumber *expected = self.expectedCounterInterval;
        self.expectedCounterInterval = nil;
        if (expected && ![expected isEqualToNumber:interval]) {
            NSString *warning = [NSString stringWithFormat:NSLocalizedString(@"178 Requested interval %@, device returned %@ (0 = default).", nil), expected, interval];
            [self appendLog:[message stringByAppendingFormat:@"\n%@", warning] direction:@"ERR"];
            return;
        }
        if (expected) {
            message = [message stringByAppendingFormat:@"\n%@", NSLocalizedString(@"178 Device configuration verified.", nil)];
        }
    }
    [self appendLog:message.length > 0 ? message : NSLocalizedString(@"Received device data", nil) direction:@"RECV"];
}

- (void)originalDataLog:(NSNotification *)noti {
    NSString *direction = noti.userInfo[@"direction"] ?: @"RAW";
    NSString *data = noti.userInfo[@"data"] ?: @"";
    [self appendLog:data direction:direction];
}

- (void)backAction:(id)sender{
    [[CEProductK6 shareInstance] releaseBind];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSMutableArray<NSString *> *)resultLogs {
    if (!_resultLogs) {
        _resultLogs = [NSMutableArray array];
    }
    return _resultLogs;
}

- (void)clearLogs {
    [self.resultLogs removeAllObjects];
    self.resultTextView.text = @"";
    self.lastCommandLabel.text = NSLocalizedString(@"Last command: None", nil);
}

- (void)appendLog:(NSString *)message direction:(NSString *)direction {
    if (message.length == 0) {
        return;
    }
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"HH:mm:ss";
    NSString *time = [formatter stringFromDate:NSDate.date];
    NSDictionary<NSString *, NSString *> *directionTitles = @{
        @"INFO": NSLocalizedString(@"INFO", nil),
        @"RECV": NSLocalizedString(@"RECV", nil),
        @"RAW": NSLocalizedString(@"RAW", nil),
        @"SEND": NSLocalizedString(@"SEND", nil),
        @"ERR": NSLocalizedString(@"ERR", nil),
        @"DONE": NSLocalizedString(@"DONE", nil),
        @"RAW SEND": NSLocalizedString(@"RAW SEND", nil),
        @"RAW RECV": NSLocalizedString(@"RAW RECV", nil)
    };
    NSString *directionTitle = directionTitles[direction] ?: direction;
    NSString *log = [NSString stringWithFormat:@"[%@] %@\n%@", time, directionTitle, message];
    [self.resultLogs addObject:log];
    if (self.resultLogs.count > 40) {
        [self.resultLogs removeObjectAtIndex:0];
    }
    
    self.resultTextView.text = [self.resultLogs componentsJoinedByString:@"\n\n"];
    NSRange bottom = NSMakeRange(MAX((NSInteger)self.resultTextView.text.length - 1, 0), 1);
    [self.resultTextView scrollRangeToVisible:bottom];
}

- (void)recordCommandWithTitle:(NSString *)title {
    NSString *command = [NSString stringWithFormat:NSLocalizedString(@"Last command: %@", nil), title ?: NSLocalizedString(@"Unknown", nil)];
    self.lastCommandLabel.text = command;
    [self appendLog:title ?: NSLocalizedString(@"Unknown command", nil) direction:@"SEND"];
}

- (NSString *)prettyStringFromObject:(id)object {
    if (!object) {
        return @"";
    }
    
    if ([NSJSONSerialization isValidJSONObject:object]) {
        NSError *error = nil;
        NSData *data = [NSJSONSerialization dataWithJSONObject:object options:NSJSONWritingPrettyPrinted error:&error];
        if (!error && data) {
            return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        }
    }
    
    return [object description];
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    FuncModel *model = self.data[indexPath.row];
    
    if (model.type == 1) {
        ListSwtCell* cell = [[ListSwtCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.textLabel.text = model.title;
        cell.swt.tag = indexPath.row;
        [cell.swt addTarget:self action:@selector(swtAction:) forControlEvents:UIControlEventTouchUpInside];
        [self updateCell:cell atIndexPath:indexPath];
        return cell;
    }
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"cell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
    }
    if (model.type != 1) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }else{
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    cell.textLabel.text = model.title;
    cell.detailTextLabel.text = @"";
    if (indexPath.row == 20){
        cell.detailTextLabel.text = DataManager.shared.heartRateValueText;
    } else if (indexPath.row == 21) {
        cell.detailTextLabel.text = DataManager.shared.bloodPressureValueText;
    } else if (indexPath.row == 22) {
        cell.detailTextLabel.text = DataManager.shared.bloodOxygenValueText;
    } else if (indexPath.row == 24) {
        cell.detailTextLabel.text = DataManager.shared.counterValueText;
    } else if (indexPath.row == self.protocolDemoRowStart + ProtocolDemoReadCounterResetMode) {
        cell.detailTextLabel.text = self.resetModeLabel;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{

    FuncModel *model = self.data[indexPath.row];
    if ((NSUInteger)indexPath.row >= self.protocolDemoRowStart) {
        [self selectProtocolDemo:(NSUInteger)indexPath.row - self.protocolDemoRowStart title:model.title];
        return;
    }
    [self recordCommandWithTitle:model.title];
    if (model.type == 0) {
        Class class = NSClassFromString(model.page);
        if ([class isKindOfClass:RealTestViewController.class]){
            RealTestViewController* vc = [[RealTestViewController alloc] init];
            vc.type = indexPath.row;
            [self.navigationController pushViewController:vc animated:YES];
        }else{
            UIViewController *vc = [class new];
            [self.navigationController pushViewController:vc animated:YES];
        }

    }
    if (10 == indexPath.row) {
        YD_SyncFindDevCmd *tFindDevCmd = [[YD_SyncFindDevCmd alloc] initWithOnoff:1];
        [[CEProductK6 shareInstance] sendCmdToDevice:tFindDevCmd complete:nil];
    }
 
    if (17 == indexPath.row) {
        OtaViewController *vc = [[OtaViewController alloc] init];
        vc.customerId = DataManager.shared.devInfo.customer_id;
        [self.navigationController pushViewController:vc animated:YES];
    }
    if (18 == indexPath.row){
        [self sendWeather];
    }
    if (20 == indexPath.row){
        DataManager.shared.heartRateValueText = NSLocalizedString(@"Measuring...", nil);
        [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        CE_SyncHeartRateCmd *cmd = [[CE_SyncHeartRateCmd alloc] init];
        cmd.status = 1;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];

    }
    if (21 == indexPath.row) {
        DataManager.shared.bloodPressureValueText = NSLocalizedString(@"Measuring...", nil);
        [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        CE_SyncBloodPressureCmd *cmd = [[CE_SyncBloodPressureCmd alloc] init];
        cmd.status = 1;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];
    }
    if (22 == indexPath.row) {
        DataManager.shared.bloodOxygenValueText = NSLocalizedString(@"Measuring...", nil);
        [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        CE_SyncHeartO2Cmd *cmd = [[CE_SyncHeartO2Cmd alloc] init];
        cmd.status = 1;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];
        
        
    }
    
    if (23 == indexPath.row) {
        DataManager.shared.realHrvValueText = NSLocalizedString(@"Measuring...", nil);
        [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        CE_SyncRRIHRVCmd *cmd = [[CE_SyncRRIHRVCmd alloc] init];
        cmd.status = 1;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];
        
        
    }

    if (24 == indexPath.row) {
        CE_RequestCounterInfoCmd *cmd = [[CE_RequestCounterInfoCmd alloc] init];
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:^(NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error) {
                    [self appendLog:error.localizedDescription ?: NSLocalizedString(@"Failed to read counter", nil) direction:@"ERR"];
                } else {
                    [self appendLog:NSLocalizedString(@"Counter request sent", nil) direction:@"DONE"];
                }
            });
        }];
    }

    if (25 == indexPath.row) {
        CE_SyncClearCounterCmd *cmd = [[CE_SyncClearCounterCmd alloc] initWithOnoff:1];
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:^(NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (error) {
                    [self appendLog:error.localizedDescription ?: NSLocalizedString(@"Failed to clear counter", nil) direction:@"ERR"];
                } else {
                    [self appendLog:NSLocalizedString(@"Clear command acknowledged; waiting for DATA_TYPE_COUNTER report", nil) direction:@"DONE"];
                }
            });
        }];
    }
    


}

#pragma mark - Additional protocol examples

- (void)selectProtocolDemo:(NSUInteger)index title:(NSString *)title {
    switch (index) {
        case ProtocolDemoReadSleep:
            [self sendProtocolDemoCommand:[CE_RequestSleepCmd new] title:title];
            break;
        case ProtocolDemoReadMedicationReminder:
            [self sendProtocolDemoCommand:[CE_RequestDrugUseAlarmInfoCmd new] title:title];
            break;
        case ProtocolDemoReadNewAlarms:
            [self sendProtocolDemoCommand:[CE_RequestNewAlarmInfoCmd new] title:title];
            break;
        case ProtocolDemoReadAlarmSettings:
            [self sendProtocolDemoCommand:[CE_RequestNewAlarmSettingCmd new] title:title];
            break;
        case ProtocolDemoReadPrayerReminder:
            [self sendProtocolDemoCommand:[YD_RequestMuslimPrayerAlarmCmd new] title:title];
            break;
        case ProtocolDemoSetNightMode: {
            UIAlertController *alert = [self protocolDemoAlert:title message:NSLocalizedString(@"This sets the night mode schedule to 22:00–07:00.", nil)];
            [self addProtocolDemoAction:NSLocalizedString(@"Enable", nil) toAlert:alert command:[[CE_SyncNightModeCmd alloc] initWithOnoff:1 startHour:22 startMintue:0 endHour:7 endMinute:0]];
            [self addProtocolDemoAction:NSLocalizedString(@"Disable", nil) toAlert:alert command:[[CE_SyncNightModeCmd alloc] initWithOnoff:0 startHour:22 startMintue:0 endHour:7 endMinute:0]];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetBrightness: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            NSArray<NSString *> *choices = @[NSLocalizedString(@"High", nil), NSLocalizedString(@"Medium", nil), NSLocalizedString(@"Low", nil)];
            for (NSUInteger choice = 0; choice < choices.count; choice++) {
                CE_SyncScreenBrightnessCmd *command = [CE_SyncScreenBrightnessCmd new];
                command.lightLevel = (Byte)(choice + 1);
                [self addProtocolDemoAction:choices[choice] toAlert:alert command:command];
            }
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetMedicationReminder: {
            UIAlertController *alert = [self protocolDemoAlert:title message:NSLocalizedString(@"This replaces the medication reminder with a test schedule for one day, at 09:00 and 18:00. The start date is today in UTC.", nil)];
            NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
            calendar.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
            uint32_t start = (uint32_t)[[calendar startOfDayForDate:NSDate.date] timeIntervalSince1970];
            YD_SyncDrugUseAlarmCmd *command = [[YD_SyncDrugUseAlarmCmd alloc] initWithOnoff:1 startTimestamp:start numOfDays:1 timeStrings:@[@"09:00", @"18:00"]];
            [self addProtocolDemoAction:NSLocalizedString(@"Apply Demo Settings", nil) toAlert:alert command:command];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetNewAlarm:
            [self presentProtocolDemoAlarmSlot:title ringing:NO];
            break;
        case ProtocolDemoControlRingingAlarm:
            [self presentProtocolDemoAlarmSlot:title ringing:YES];
            break;
        case ProtocolDemoSetAlarmSettings: {
            UIAlertController *alert = [self protocolDemoAlert:title message:NSLocalizedString(@"This replaces the global alarm settings. The demo enables gesture control with snooze, call reminders, and alarm reminders.", nil)];
            CE_NewAlarmSettingCmd *command = [[CE_NewAlarmSettingCmd alloc] initWithGestureSupport:YES action:CE_NewAlarmGestureActionReminderLater call:YES alarm:YES];
            [self addProtocolDemoAction:NSLocalizedString(@"Apply Demo Settings", nil) toAlert:alert command:command];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetVibration: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            NSArray<NSString *> *choices = @[NSLocalizedString(@"Disable", nil), NSLocalizedString(@"Enable", nil), NSLocalizedString(@"Low Battery Vibration", nil)];
            for (NSUInteger choice = 0; choice < choices.count; choice++) {
                [self addProtocolDemoAction:choices[choice] toAlert:alert command:[[CE_SyncVibrateCmd alloc] initWith:choice]];
            }
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetTouchControl: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            NSArray<NSString *> *choices = @[NSLocalizedString(@"Disable", nil), NSLocalizedString(@"Short Video", nil), NSLocalizedString(@"Music", nil), NSLocalizedString(@"Reader", nil), NSLocalizedString(@"Camera", nil), NSLocalizedString(@"Phone", nil)];
            for (NSUInteger choice = 0; choice < choices.count; choice++) {
                CE_TouchControlCmd *command = [CE_TouchControlCmd new];
                command.type = (TouchControl_type)choice;
                [self addProtocolDemoAction:choices[choice] toAlert:alert command:command];
            }
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetPrayerReminder: {
            UIAlertController *alert = [self protocolDemoAlert:title message:NSLocalizedString(@"This replaces the prayer reminder with a test schedule from 10:00 to 12:00 every day, once per hour.", nil)];
            YD_SyncMuslimPrayerAlarmCmd *command = [[YD_SyncMuslimPrayerAlarmCmd alloc] initWithOnoff:1 startHour:10 startMinute:0 endHour:12 endMinute:0 intervalLevel:1 weekRepeat:0x7F];
            [self addProtocolDemoAction:NSLocalizedString(@"Apply Demo Settings", nil) toAlert:alert command:command];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetVibrationIntensity: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            NSArray<NSString *> *levels = @[NSLocalizedString(@"Weak", nil), NSLocalizedString(@"Medium", nil), NSLocalizedString(@"Strong", nil)];
            for (NSUInteger level = 0; level < levels.count; level++) {
                CE_SyncMotorVibrationStrengthCmd *command = [CE_SyncMotorVibrationStrengthCmd new];
                command.strengthLevel = (Byte)(level + 1);
                [self addProtocolDemoAction:levels[level] toAlert:alert command:command];
            }
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoMeasureSkinTemperature: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            CE_SyncBodyTempCmd *start = [CE_SyncBodyTempCmd new];
            start.onoff = 1;
            [self addProtocolDemoAction:NSLocalizedString(@"Start Measurement", nil) toAlert:alert command:start];
            CE_SyncBodyTempCmd *stop = [CE_SyncBodyTempCmd new];
            stop.onoff = 0;
            [self addProtocolDemoAction:NSLocalizedString(@"Stop Measurement", nil) toAlert:alert command:stop];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoSetVibrationConfig:
            [self presentProtocolDemoVibrationConfig:title];
            break;
        case ProtocolDemoReadVibrationConfig:
            [self sendProtocolDemoCommand:[CE_RequestVibrationConfigCmd new] title:title];
            break;
        case ProtocolDemoSetPeriodicVibrationReminder: {
            UIAlertController *alert = [self protocolDemoAlert:title message:nil];
            for (NSNumber *interval in @[@30, @60, @90, @120]) {
                NSInteger minutes = interval.integerValue;
                NSString *enableTitle = [NSString stringWithFormat:NSLocalizedString(@"Enable (%ld min)", nil), (long)minutes];
                NSString *disableTitle = [NSString stringWithFormat:NSLocalizedString(@"Disable (%ld min)", nil), (long)minutes];
                [self addProtocolDemoAction:enableTitle toAlert:alert command:[[CE_SyncPeriodicVibrationReminderCmd alloc] initWithIsOpen:YES intervalMinutes:minutes]];
                [self addProtocolDemoAction:disableTitle toAlert:alert command:[[CE_SyncPeriodicVibrationReminderCmd alloc] initWithIsOpen:NO intervalMinutes:minutes]];
            }
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoReadPeriodicVibrationReminder:
            [self sendProtocolDemoCommand:[CE_RequestPeriodicVibrationReminderCmd new] title:title];
            break;
        case ProtocolDemoSetCounterResetMode: {
            if (self.resetModePending) {
                [self appendLog:NSLocalizedString(@"176 Waiting for device configuration.", nil) direction:@"INFO"];
                break;
            }
            NSString *hint = NSLocalizedString(@"In mode 1 (With App), tap Send Save Success as soon as the count is saved. K88 waits 3 seconds after sending 177. If the reply arrives late, K88 keeps the count.", nil);
            NSString *message = self.resetModeLabel.length ? [NSString stringWithFormat:@"%@\n\n%@", self.resetModeLabel, hint] : hint;
            UIAlertController *alert = [self protocolDemoAlert:title message:message];
            __weak typeof(self) weakSelf = self;
            [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"1 · With App", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [weakSelf sendCounterResetMode:@(CECounterResetModeWithApp)];
            }]];
            [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"2 · Without App", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [weakSelf sendCounterResetMode:@(CECounterResetModeWithoutApp)];
            }]];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        case ProtocolDemoReadCounterResetMode:
            [self sendCounterResetMode:nil];
            break;
        case ProtocolDemoSetCounterVibrationConfig:
            [self presentProtocolDemoCounterVibrationConfig:title];
            break;
        case ProtocolDemoReadCounterVibrationConfig:
            [self readCounterVibrationExpecting:nil];
            break;
        case ProtocolDemoSendCounterSaveSuccess:
            [self sendCounterSaveSuccess];
            break;
        case ProtocolDemoViewSavedCounts:
            [self showSavedCounts:title];
            break;
    }
}

// 176 的 34 B0 只确认命令，实际模式来自设备另发的 33 B0。
- (void)sendCounterResetMode:(NSNumber *)mode {
    CEProductK6 *product = CEProductK6.shareInstance;
    if (product.status != ProductStatus_completed) {
        [self appendLog:NSLocalizedString(@"Connect a device before sending the command.", nil) direction:@"ERR"];
        return;
    }
    if (self.resetModePending) {
        [self appendLog:NSLocalizedString(@"176 Waiting for device configuration.", nil) direction:@"INFO"];
        return;
    }
    BOOL setting = mode != nil;
    CE_Cmd *command = setting ? (CE_Cmd *)[[CE_SyncCounterResetModeCmd alloc] initWithMode:mode.integerValue] : [CE_RequestCounterResetModeCmd new];
    if (!command) { return; }
    [self recordCommandWithTitle:setting ? NSLocalizedString(@"Set Counter Reset Mode", nil) : NSLocalizedString(@"Read Counter Reset Mode", nil)];
    self.resetModePending = YES;
    self.writingResetMode = setting;
    self.resetModeLabel = nil;
    [self.tableView reloadData];
    NSUInteger request = ++self.resetModeRequest;
    __weak typeof(self) weakSelf = self;
    [product sendCmdToDevice:command complete:^(NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || self.resetModeRequest != request || !self.resetModePending) { return; }
            self.writingResetMode = NO;
            if (error) {
                self.expectedResetMode = nil;
                self.resetModePending = NO;
                [self appendLog:[NSString stringWithFormat:@"176 %@", error.localizedDescription] direction:@"ERR"];
                return;
            }
            if (setting) {
                self.resetModePending = NO;
                self.expectedResetMode = mode;
                [self sendCounterResetMode:nil];
                return;
            }
            [self appendLog:NSLocalizedString(@"176 Waiting for device configuration.", nil) direction:@"INFO"];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                if (weakSelf.resetModeRequest == request && weakSelf.resetModePending) {
                    weakSelf.resetModePending = NO;
                    weakSelf.expectedResetMode = nil;
                    [weakSelf appendLog:NSLocalizedString(@"176 No mode received. Read again.", nil) direction:@"ERR"];
                }
            });
        });
    }];
}

- (void)counterSavePendingChanged:(NSNotification *)notification {
    [self updateCounterSaveButton];
}

- (void)updateCounterSaveButton {
    NSDictionary *request = DataReceiver.shared.pendingCounterSave;
    if (self.sp.peripheral && self.sp.peripheral != CEProductK6.shareInstance.peripheral) {
        request = nil;
    }
    self.counterSaveRequest = request;
    self.counterSaveButton.hidden = !request;
    if (request) {
        NSString *title = [NSString stringWithFormat:NSLocalizedString(@"177 · %@ counts · Send Save Success", nil), request[@"counterNum"]];
        [self.counterSaveButton setTitle:title forState:UIControlStateNormal];
    }
    [self.view setNeedsLayout];
}

- (void)sendCounterSaveSuccess {
    if ([DataReceiver.shared sendCounterSaveSuccessForRequest:self.counterSaveRequest]) {
        [self recordCommandWithTitle:NSLocalizedString(@"Send Save Success (177)", nil)];
    } else {
        [self appendLog:NSLocalizedString(@"177 No pending request. In mode 1, stay connected and hold the device button for 5 seconds. Reply within 3 seconds of the request or K88 keeps the count.", nil) direction:@"INFO"];
    }
}

- (void)showSavedCounts:(NSString *)title {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Close", nil) style:UIAlertActionStyleCancel handler:nil]];
    self.savedCountsAlert = alert;
    [self presentViewController:alert animated:YES completion:nil];
    [self refreshSavedCounts];
}

- (void)refreshSavedCounts {
    __weak UIAlertController *alert = self.savedCountsAlert;
    if (!alert) { return; }
    NSString *deviceID = self.sp.peripheral.identifier.UUIDString ?: CEProductK6.shareInstance.peripheral.identifier.UUIDString;
    if (!deviceID.length) {
        alert.message = NSLocalizedString(@"Select a device to view its saved counts.", nil);
        return;
    }
    [DataReceiver.shared loadSavedCountsForDeviceID:deviceID completion:^(NSArray<NSDictionary *> *records, NSError *error) {
        if (!alert) { return; }
        if (!records.count) {
            alert.message = error.localizedDescription ?: NSLocalizedString(@"No counts saved for this device. Select With App (mode 1) in 176. While connected, hold the device button for 5 seconds. This may reset the count. The device sends 177 automatically. This view only reads local records.", nil);
            return;
        }
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
        NSMutableArray *lines = [NSMutableArray arrayWithObject:NSLocalizedString(@"Latest local records (up to 10, newest first)", nil)];
        for (NSDictionary *record in records) {
            NSDictionary *data = record[@"data"];
            NSString *date = [formatter stringFromDate:record[@"date"]];
            [lines addObject:[NSString stringWithFormat:NSLocalizedString(@"%@\nRound %@ · Request %@ · Count %@", nil),
                              date, data[@"roundNumber"], data[@"requestNumber"], data[@"counterNum"]]];
        }
        alert.message = [lines componentsJoinedByString:@"\n\n"];
    }];
}

- (UIAlertController *)protocolDemoAlert:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Cancel", nil) style:UIAlertActionStyleCancel handler:nil]];
    return alert;
}

- (void)addProtocolDemoAction:(NSString *)actionTitle toAlert:(UIAlertController *)alert command:(CE_Cmd *)command {
    NSString *title = alert.title;
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:actionTitle style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [weakSelf sendProtocolDemoCommand:command title:title];
    }]];
}

- (void)presentProtocolDemoAlarmSlot:(NSString *)title ringing:(BOOL)ringing {
    NSString *message = ringing ? NSLocalizedString(@"Enter the slot number shown in the ringing alarm response.", nil) : NSLocalizedString(@"This replaces the selected slot with a disabled, one-time 08:00 alarm named Demo.", nil);
    UIAlertController *alert = [self protocolDemoAlert:title message:message];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = NSLocalizedString(@"Alarm slot (1–16)", nil);
        field.keyboardType = UIKeyboardTypeNumberPad;
    }];

    __weak typeof(self) weakSelf = self;
    __weak UIAlertController *weakAlert = alert;
    void (^sendForSlot)(NSInteger) = ^(NSInteger action) {
        NSString *text = weakAlert.textFields.firstObject.text;
        NSScanner *scanner = [NSScanner scannerWithString:text ?: @""];
        NSInteger slot = 0;
        if (![scanner scanInteger:&slot] || !scanner.isAtEnd || slot < 1 || slot > 16) {
            [weakSelf appendLog:NSLocalizedString(@"Enter a valid alarm slot from 1 to 16.", nil) direction:@"ERR"];
            return;
        }

        CE_Cmd *command;
        if (ringing) {
            command = [[CE_NewAlarmCommandCmd alloc] initWithIdx:slot action:action];
        } else {
            CE_NewAlarmItem *item = [[CE_NewAlarmItem alloc] initWithIdx:slot type:0 status:1 weekRepeat:0x7F hour:8 min:0 reminderCount:0 reminderInterval:0 reminderDur:0 labelName:@"Demo"];
            command = [[CE_SyncNewAlarmCmd alloc] initWithItems:@[item]];
        }
        [weakSelf sendProtocolDemoCommand:command title:title];
    };
    if (ringing) {
        [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Snooze", nil) style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            sendForSlot(0);
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Stop", nil) style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            sendForSlot(1);
        }]];
    } else {
        [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Replace Alarm Slot", nil) style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
            sendForSlot(0);
        }]];
    }
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)presentProtocolDemoVibrationConfig:(NSString *)title {
    NSString *message = NSLocalizedString(@"Strength 1–3, repeats 1–20, vibration 150–10000 ms, pause 0–1000 ms.", nil);
    UIAlertController *alert = [self protocolDemoAlert:title message:message];
    NSArray<NSString *> *labels = @[NSLocalizedString(@"Strength", nil),
                                   NSLocalizedString(@"Repeat Count", nil),
                                   NSLocalizedString(@"Vibration Duration (ms)", nil),
                                   NSLocalizedString(@"Pause Duration (ms)", nil)];
    NSArray<NSString *> *defaults = @[@"3", @"5", @"500", @"400"];
    for (NSUInteger index = 0; index < labels.count; index++) {
        [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
            field.placeholder = labels[index];
            field.text = defaults[index];
            field.keyboardType = UIKeyboardTypeNumberPad;
        }];
    }

    __weak typeof(self) weakSelf = self;
    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Apply", nil) style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        NSArray<UITextField *> *fields = weakAlert.textFields;
        NSInteger strength = 0, repeats = 0, duration = 0, pause = 0;
        CE_SyncVibrationConfigCmd *command = nil;
        if (fields.count == 4 &&
            ProtocolDemoReadInteger(fields[0], &strength) &&
            ProtocolDemoReadInteger(fields[1], &repeats) &&
            ProtocolDemoReadInteger(fields[2], &duration) &&
            ProtocolDemoReadInteger(fields[3], &pause)) {
            command = [[CE_SyncVibrationConfigCmd alloc] initWithStrengthLevel:strength repeatCount:repeats durationMs:duration pauseMs:pause];
        }
        if (!command) {
            [weakSelf appendLog:message direction:@"ERR"];
            return;
        }
        [weakSelf sendProtocolDemoCommand:command title:title];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)counterVibrationStatusChanged:(NSNotification *)note {
    if ([note.object integerValue] == ProductStatus_completed) { return; }
    self.resetModeRequest++;
    self.writingResetMode = NO;
    self.resetModeLabel = nil;
    self.resetModePending = NO;
    self.expectedResetMode = nil;
    [self.tableView reloadData];
    self.counterVibrationRequest++;
    self.writingCounterVibration = NO;
    self.awaitingCounterVibration = NO;
    self.expectedCounterInterval = nil;
    [self.counterVibrationAlert dismissViewControllerAnimated:YES completion:nil];
    self.counterVibrationAlert = nil;
}

- (BOOL)counterVibrationBusy {
    if (!self.awaitingCounterVibration && !self.writingCounterVibration) { return NO; }
    [self appendLog:NSLocalizedString(@"178 Waiting for the current operation to finish.", nil) direction:@"INFO"];
    return YES;
}

- (void)showCounterVibrationStatus:(NSString *)status {
    // 设备配置的流水号与查询可能不同。先等本轮读完，再允许提交新设置。
    for (UIAlertAction *action in self.counterVibrationAlert.actions) {
        if (action.style != UIAlertActionStyleCancel) {
            action.enabled = !self.awaitingCounterVibration;
        }
    }
    NSString *hint = NSLocalizedString(@"Default vibrates at 33, 66, 99 and 100 every 100 presses. Custom counts from the next press without resetting the counter.", nil);
    self.counterVibrationAlert.message = [NSString stringWithFormat:@"%@\n\n%@", status, hint];
}

- (void)counterVibrationError:(NSString *)message {
    self.awaitingCounterVibration = NO;
    self.expectedCounterInterval = nil;
    [self showCounterVibrationStatus:message];
    [self appendLog:message direction:@"ERR"];
}

- (void)readCounterVibrationExpecting:(NSNumber *)expected {
    if ([self counterVibrationBusy]) { return; }
    CEProductK6 *product = CEProductK6.shareInstance;
    if (product.status != ProductStatus_completed) {
        [self counterVibrationError:NSLocalizedString(@"Connect a device before sending the command.", nil)];
        return;
    }
    self.awaitingCounterVibration = YES;
    self.expectedCounterInterval = expected;
    NSUInteger request = ++self.counterVibrationRequest;
    [self recordCommandWithTitle:NSLocalizedString(@"Read Counter Vibration", nil)];
    [self showCounterVibrationStatus:NSLocalizedString(@"Reading device configuration…", nil)];
    __weak typeof(self) weakSelf = self;
    [product sendCmdToDevice:[CE_RequestCounterVibrationConfigCmd new] complete:^(NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.counterVibrationRequest != request || !weakSelf.awaitingCounterVibration) { return; }
            if (error) {
                [weakSelf counterVibrationError:error.localizedDescription];
                return;
            }
            // 34 B2 只表示设备已应答，真正的配置由 33 B2 另行返回。
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                if (weakSelf.counterVibrationRequest == request && weakSelf.awaitingCounterVibration) {
                    [weakSelf counterVibrationError:NSLocalizedString(@"178 No configuration received. Read again.", nil)];
                }
            });
        });
    }];
}

- (void)setCounterVibrationInterval:(NSInteger)interval {
    if ([self counterVibrationBusy]) { return; }
    CECounterVibrationMode mode = interval == 0 ? CECounterVibrationModeDefault : CECounterVibrationModeCustom;
    CE_SyncCounterVibrationConfigCmd *command = [[CE_SyncCounterVibrationConfigCmd alloc] initWithMode:mode interval:interval];
    CEProductK6 *product = CEProductK6.shareInstance;
    if (!command) {
        [self counterVibrationError:NSLocalizedString(@"178 Enter an interval of 1–99999 presses.", nil)];
        return;
    }
    if (product.status != ProductStatus_completed) {
        [self counterVibrationError:NSLocalizedString(@"Connect a device before sending the command.", nil)];
        return;
    }
    self.writingCounterVibration = YES;
    self.expectedCounterInterval = nil;
    NSUInteger request = ++self.counterVibrationRequest;
    [self recordCommandWithTitle:NSLocalizedString(@"Set Counter Vibration", nil)];
    __weak typeof(self) weakSelf = self;
    [product sendCmdToDevice:command complete:^(NSError *error) {
        // 让 SDK 完成当前发送队列的出队，再读回本次设置。
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.counterVibrationRequest != request) { return; }
            weakSelf.writingCounterVibration = NO;
            if (error) {
                [weakSelf counterVibrationError:error.localizedDescription];
                return;
            }
            [weakSelf readCounterVibrationExpecting:@(interval)];
        });
    }];
}

- (void)presentProtocolDemoCounterVibrationConfig:(NSString *)title {
    if ([self counterVibrationBusy]) { return; }
    if (CEProductK6.shareInstance.status != ProductStatus_completed) {
        [self appendLog:NSLocalizedString(@"Connect a device before sending the command.", nil) direction:@"ERR"];
        return;
    }
    UIAlertController *alert = [self protocolDemoAlert:title message:nil];
    self.counterVibrationAlert = alert;
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = NSLocalizedString(@"New interval (1–99999 presses)", nil);
        field.keyboardType = UIKeyboardTypeNumberPad;
    }];
    __weak typeof(self) weakSelf = self;
    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Default Mode", nil) style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [weakSelf setCounterVibrationInterval:0];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Custom Mode", nil) style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        NSInteger interval = 0;
        if (!ProtocolDemoReadInteger(weakAlert.textFields.firstObject, &interval) || interval < 1 || interval > 99999) {
            [weakSelf appendLog:NSLocalizedString(@"178 Enter an interval of 1–99999 presses.", nil) direction:@"ERR"];
            return;
        }
        [weakSelf setCounterVibrationInterval:interval];
    }]];
    // 回读结果只写入弹窗说明，不覆盖用户正在输入的新间隔。
    [self readCounterVibrationExpecting:nil];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)sendProtocolDemoCommand:(CE_Cmd *)command title:(NSString *)title {
    CEProductK6 *product = CEProductK6.shareInstance;
    if (product.status != ProductStatus_completed) {
        [self appendLog:NSLocalizedString(@"Connect a device before sending the command.", nil) direction:@"ERR"];
        return;
    }

    [self recordCommandWithTitle:title];
    __weak typeof(self) weakSelf = self;
    [product sendCmdToDevice:command complete:^(NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf appendLog:error ? error.localizedDescription : NSLocalizedString(@"Command acknowledged", nil) direction:error ? @"ERR" : @"DONE"];
        });
    }];
}

#pragma mark - Existing controls

- (void)swtAction:(UISwitch *)swt{
    
    NSInteger tag = swt.tag;
    FuncModel *model = self.data[tag];
    [self recordCommandWithTitle:[NSString stringWithFormat:@"%@ %@", model.title, swt.on ? NSLocalizedString(@"On", nil) : NSLocalizedString(@"Off", nil)]];
    if (3 == tag){
        YD_SyncSMSAlarmCmd *tSMSAlarmCmd = [[YD_SyncSMSAlarmCmd alloc] init];
        tSMSAlarmCmd.onoff = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:tSMSAlarmCmd complete:nil];
    }else if (4 == tag){
        YD_SyncCallAlarmCmd *tSMSAlarmCmd = [[YD_SyncCallAlarmCmd alloc] initWithOnoff:swt.on];
        [[CEProductK6 shareInstance] sendCmdToDevice:tSMSAlarmCmd complete:nil];
    }else if (5 == tag){
        CE_SyncLongSitRemindCmd *longSitCmd = [[CE_SyncLongSitRemindCmd alloc] init];
        longSitCmd.onoff = swt.on;
        longSitCmd.repeatDay = 0;
        longSitCmd.startTimeHour = 9;
        longSitCmd.startTimemin = 0;
        longSitCmd.endTimeHour = 20;
        longSitCmd.endTimeMin = 0;
        longSitCmd.noon_onoff = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:longSitCmd complete:nil];
    }else if (6 == tag) {
        YD_SyncFinishGoalCmd *tSMSAlarmCmd = [[YD_SyncFinishGoalCmd alloc] init];
        tSMSAlarmCmd.onoff = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:tSMSAlarmCmd complete:nil];
    }else if (7 == tag){
        YD_SyncDrinkAlarmCmd *drinkCmd = [[YD_SyncDrinkAlarmCmd alloc] init];
        drinkCmd.onoff = swt.on;
        drinkCmd.start_hour = 9;
        drinkCmd.start_min = 0;
        drinkCmd.end_hour = 20;
        drinkCmd.end_min = 59;
        drinkCmd.interval = 30;
        [[CEProductK6 shareInstance] sendCmdToDevice:drinkCmd complete:nil];
    }else if (8 == tag){
        DataManager.shared.date.format = swt.on;
        uint32_t absTime = [[NSDate date] timeIntervalSince1970];
        NSInteger offsetTime = (uint32_t)[NSTimeZone defaultTimeZone].secondsFromGMT;
        CE_SyncTimeCmd *timeCmd = [[CE_SyncTimeCmd alloc] initWithAbsTime:absTime
                                                                   offset:offsetTime
                                                                   format:DataManager.shared.date.format
                                                                 mdFormat:DataManager.shared.date.mdFormat];
        [[CEProductK6 shareInstance] sendCmdToDevice:timeCmd complete:nil];
    }else if (9 == tag){
        DataManager.shared.date.mdFormat = swt.on;
        uint32_t absTime = [[NSDate date] timeIntervalSince1970];
        NSInteger offsetTime = (uint32_t)[NSTimeZone defaultTimeZone].secondsFromGMT;
        CE_SyncTimeCmd *timeCmd = [[CE_SyncTimeCmd alloc] initWithAbsTime:absTime
                                                                   offset:offsetTime
                                                                   format:DataManager.shared.date.format
                                                                 mdFormat:DataManager.shared.date.mdFormat];
        [[CEProductK6 shareInstance] sendCmdToDevice:timeCmd complete:nil];
    }else if (11 == tag){
        CE_SyncDisturbCmd *disturbCmd = [[CE_SyncDisturbCmd alloc] init];
        NSMutableArray *disturbsArray = [NSMutableArray array];
        CE_DisturbItem *item = [[CE_DisturbItem alloc] init];
        item.start_time_hour = 9;
        item.start_time_min = 0;
        item.end_time_hour = 20;
        item.end_time_min = 59;
        [disturbsArray addObject:item];
        disturbCmd.disturbItems = disturbsArray;
        disturbCmd.switch_flag = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:disturbCmd complete:nil];
    }else if (12 == tag){
        YD_SyncUpBrightCmd *upBrightCmd = [[YD_SyncUpBrightCmd alloc] init];
        upBrightCmd.onoff = swt.on;
        upBrightCmd.start_hour = 9;
        upBrightCmd.start_min = 0;
        upBrightCmd.end_hour = 20;
        upBrightCmd.end_min = 59;
        [[CEProductK6 shareInstance] sendCmdToDevice:upBrightCmd complete:nil];
    }else if (13 == tag){
        YD_SyncAutoHeartCmd *autoHeartCmd = [[YD_SyncAutoHeartCmd alloc] init];
        autoHeartCmd.onoff = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:autoHeartCmd complete:nil];
    }else if (14 == tag){
        CE_SendPhotoCmd* photoCmd = [[CE_SendPhotoCmd alloc] init];
        photoCmd.onoff = swt.on;
        [[CEProductK6 shareInstance] sendCmdToDevice:photoCmd complete:nil];
    }else if (15 == tag){
        self.ppGswitch = !self.ppGswitch;
        CE_SyncHeartRatePPGCmd *cmd = [[CE_SyncHeartRatePPGCmd alloc] init];
        cmd.status = self.ppGswitch;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];
 
    } else if (16 == tag){
        self.gsensorswitch = !self.gsensorswitch;
        CE_SyncGsensorRawCmd *cmd = [[CE_SyncGsensorRawCmd alloc] init];
        cmd.status = self.gsensorswitch;
        [CEProductK6.shareInstance sendCmdToDevice:cmd complete:nil];
 
    }
}

- (void)sendWeather{
    CE_SyncWeatherCmd *weatherCmd = [[CE_SyncWeatherCmd alloc] init];
    weatherCmd.time = (uint32_t)[[NSDate date] timeIntervalSince1970];
    NSInteger index = 0;
    // weatherModel.forecasts 数组长度小于3数据会发送，设备侧不会处理
    for (int i=0; i<3; i++) {
        CE_WeatherItem *weatherItem = [[CE_WeatherItem alloc] init];
       
        // weatherType = 0，使用旧协议的天气类型
        weatherItem.weather = 0;
        if (index == 0) {
            weatherItem.low_temperature = 28;
            weatherItem.high_temperature = 31;
            weatherCmd.todyWeather = weatherItem;
        } else if (index == 1) {
            weatherItem.low_temperature = 27;
            weatherItem.high_temperature = 32;
            weatherCmd.tomorrowWeather = weatherItem;
        } else if (index == 2) {
            weatherItem.low_temperature = 29;
            weatherItem.high_temperature = 30;
            weatherCmd.dayAfterTomorrowWeather = weatherItem;
        }else {
            break;
        }
        index ++;
    }
    
    [[CEProductK6 shareInstance] sendCmdToDevice:weatherCmd complete:^(NSError *error) {
        if (error == nil){
            [self appendLog:NSLocalizedString(@"Weather sent successfully", nil) direction:@"DONE"];
        } else {
            [self appendLog:error.localizedDescription ?: NSLocalizedString(@"Failed to send weather", nil) direction:@"ERR"];
        }
    }];
}

- (void)updateCell:(ListSwtCell *)cell atIndexPath:(NSIndexPath *)indexPath{
    
    DataManager *shared = DataManager.shared;
    if (3 == indexPath.row){
        cell.swt.on = shared.smsSwt.onoff;
    }
    if (4 == indexPath.row){
        cell.swt.on = shared.callSwt.onoff;
    }
    if (5 == indexPath.row) {
        cell.swt.on = shared.longSit.isOpen;
    }
    if (6 == indexPath.row) {
        cell.swt.on = shared.targetSwt.onoff;
    }
    if (7 == indexPath.row){
        cell.swt.on = shared.waterSwt.isOpen;
    }
    if (8 == indexPath.row) {
        cell.swt.on = shared.date.format;
        cell.detailTextLabel.text = shared.date.format == 0 ? NSLocalizedString(@"12-hour", nil) : NSLocalizedString(@"24-hour", nil);
    }
    if (9 == indexPath.row) {
        cell.swt.on = shared.date.mdFormat;
        cell.detailTextLabel.text = shared.date.mdFormat == 0 ? NSLocalizedString(@"MM-DD", nil) : NSLocalizedString(@"DD-MM", nil);
    }
    if (11 == indexPath.row){
        cell.swt.on = shared.disturb.switch_flag;
    }
    if (12 == indexPath.row){
        cell.swt.on = shared.raiseSwt.onoff;
    }
    if (13 == indexPath.row){
        cell.swt.on = shared.autoHrSwt.onoff;
    }
    if (14 == indexPath.row){
        cell.swt.on = shared.takePhotoSwt.onoff;
    }
    
    if (15 == indexPath.row){
        cell.swt.on = self.ppGswitch;
    }
    
    if (16 == indexPath.row){
        cell.swt.on = self.gsensorswitch;
    }
    
}


@end
