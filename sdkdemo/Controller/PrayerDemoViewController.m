#import "PrayerDemoViewController.h"

// 与 CEPrayerMask 的低 5 位、180 回传的 minutes 下标一一对应。
static NSArray<NSString *> *PrayerNames(void) {
    return @[NSLocalizedString(@"Fajr", nil), NSLocalizedString(@"Dhuhr", nil),
             NSLocalizedString(@"Asr", nil), NSLocalizedString(@"Maghrib", nil), NSLocalizedString(@"Isha", nil)];
}

static NSString *PrayerDate(NSInteger year, NSInteger month, NSInteger day) {
    return [NSString stringWithFormat:@"%04ld-%02ld-%02ld", (long)year, (long)month, (long)day];
}

static NSString *PrayerTime(NSInteger minutes) {
    return [NSString stringWithFormat:@"%02ld:%02ld", (long)(minutes / 60), (long)(minutes % 60)];
}

@interface PrayerDemoViewController ()
@property (nonatomic, strong) UIDatePicker *dayPicker;
@property (nonatomic, copy) NSArray<UITableViewCell *> *rows;
@property (nonatomic, copy) NSArray<UISwitch *> *selections;
@property (nonatomic, copy) NSArray<UIDatePicker *> *times;
@property (nonatomic, copy) NSArray<UISegmentedControl *> *states;
@end

@implementation PrayerDemoViewController

- (UITableViewCell *)rowWithTitle:(NSString *)title control:(UIView *)control {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.textLabel.text = title;
    cell.textLabel.adjustsFontSizeToFitWidth = YES;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    // accessoryView 采用自身尺寸。先按按钮和紧凑时间选择器的实际宽度布局。
    CGSize size = [control systemLayoutSizeFittingSize:UILayoutFittingCompressedSize];
    control.frame = (CGRect){CGPointZero, size};
    cell.accessoryView = control;
    return cell;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.rowHeight = 56;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
    NSString *apply = self.action == PrayerDemoClearTimes ? NSLocalizedString(@"Clear Selected", nil) : NSLocalizedString(@"Apply", nil);
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:apply style:UIBarButtonItemStyleDone target:self action:@selector(apply)];
    self.navigationItem.rightBarButtonItem.enabled = NO;

    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    self.dayPicker = [UIDatePicker new];
    self.dayPicker.datePickerMode = UIDatePickerModeDate;
    self.dayPicker.preferredDatePickerStyle = UIDatePickerStyleCompact;
    self.dayPicker.calendar = calendar;
    self.dayPicker.minimumDate = [calendar dateWithEra:1 year:2000 month:1 day:1 hour:0 minute:0 second:0 nanosecond:0];
    self.dayPicker.maximumDate = [calendar dateWithEra:1 year:2099 month:12 day:31 hour:23 minute:59 second:59 nanosecond:0];
    self.dayPicker.date = self.selectedDate;
    NSMutableArray *rows = [NSMutableArray array];
    [rows addObject:[self rowWithTitle:NSLocalizedString(@"Prayer Date", nil) control:self.dayPicker]];

    BOOL switches = self.action == PrayerDemoSetSwitches;
    NSArray *choices = @[NSLocalizedString(@"Keep", nil), NSLocalizedString(@"On", nil), NSLocalizedString(@"Off", nil)];
    NSArray *allChoices = switches ? choices : @[NSLocalizedString(@"Select All", nil), NSLocalizedString(@"Deselect All", nil)];
    UISegmentedControl *all = [[UISegmentedControl alloc] initWithItems:allChoices];
    all.momentary = YES;
    [all addTarget:self action:@selector(changeAll:) forControlEvents:UIControlEventValueChanged];
    [rows addObject:[self rowWithTitle:NSLocalizedString(@"All Five", nil) control:all]];

    NSArray *names = PrayerNames();
    NSArray<NSNumber *> *examples = @[@330, @735, @940, @1085, @1175];
    NSMutableArray *selections = [NSMutableArray array], *times = [NSMutableArray array], *states = [NSMutableArray array];
    for (NSUInteger i = 0; i < names.count; i++) {
        if (switches) {
            UISegmentedControl *state = [[UISegmentedControl alloc] initWithItems:choices];
            state.selectedSegmentIndex = 0;
            state.accessibilityLabel = names[i];
            [state addTarget:self action:@selector(updateSelection) forControlEvents:UIControlEventValueChanged];
            [states addObject:state];
            [rows addObject:[self rowWithTitle:names[i] control:state]];
            continue;
        }
        UISwitch *selection = [UISwitch new];
        selection.accessibilityLabel = names[i];
        [selection addTarget:self action:@selector(updateSelection) forControlEvents:UIControlEventValueChanged];
        [selections addObject:selection];
        if (self.action == PrayerDemoClearTimes) {
            [rows addObject:[self rowWithTitle:names[i] control:selection]];
            continue;
        }
        UIDatePicker *time = [UIDatePicker new];
        time.datePickerMode = UIDatePickerModeTime;
        time.preferredDatePickerStyle = UIDatePickerStyleCompact;
        // 仅传表盘上选中的当地时分。使用固定参考日，不把时区偏移加到礼拜时间上。
        time.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
        time.date = [NSDate dateWithTimeIntervalSinceReferenceDate:examples[i].integerValue * 60];
        time.accessibilityLabel = names[i];
        time.tag = i;
        [time addTarget:self action:@selector(timeChanged:) forControlEvents:UIControlEventValueChanged];
        [times addObject:time];
        UIStackView *controls = [[UIStackView alloc] initWithArrangedSubviews:@[time, selection]];
        controls.alignment = UIStackViewAlignmentCenter;
        controls.spacing = 10;
        [rows addObject:[self rowWithTitle:names[i] control:controls]];
    }
    self.rows = rows;
    self.selections = selections;
    self.times = times;
    self.states = states;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.rows.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.rows[indexPath.row];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (self.action == PrayerDemoSetSwitches) {
        return NSLocalizedString(@"Keep leaves a prayer unchanged. Set its time with 180 before choosing On or Off. If any selected time is missing, the device rejects the whole change.", nil);
    }
    if (self.action == PrayerDemoClearTimes) {
        return NSLocalizedString(@"Select the prayers to remove. To pause reminders without deleting times, use 181.", nil);
    }
    return NSLocalizedString(@"These are example times. Select the prayers to write or edit a time to select it. New reminders are off until you enable them with 181.", nil);
}

- (void)changeAll:(UISegmentedControl *)control {
    for (UISwitch *item in self.selections) { item.on = control.selectedSegmentIndex == 0; }
    for (UISegmentedControl *item in self.states) { item.selectedSegmentIndex = control.selectedSegmentIndex; }
    [self updateSelection];
}

- (void)timeChanged:(UIDatePicker *)picker {
    self.selections[picker.tag].on = YES;
    [self updateSelection];
}

- (CEPrayerMask)selectedMask {
    CEPrayerMask mask = 0;
    for (NSUInteger i = 0; i < self.selections.count; i++) {
        if (self.selections[i].on) { mask |= 1 << i; }
    }
    for (NSUInteger i = 0; i < self.states.count; i++) {
        if (self.states[i].selectedSegmentIndex > 0) { mask |= 1 << i; }
    }
    return mask;
}

- (void)updateSelection {
    self.navigationItem.rightBarButtonItem.enabled = self.selectedMask != 0;
}

- (void)cancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)apply {
    CEPrayerMask mask = self.selectedMask;
    if (!mask) { return; }
    NSDate *date = self.dayPicker.date;
    NSDateComponents *day = [self.dayPicker.calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:date];
    NSArray *names = PrayerNames();
    NSMutableArray *details = [NSMutableArray array];
    NSMutableArray<NSNumber *> *minutes = [NSMutableArray array];
    CEPrayerMask enabled = 0;
    for (NSUInteger i = 0; i < names.count; i++) {
        if (!(mask & (1 << i))) { continue; }
        if (self.action == PrayerDemoSetTimes) {
            NSDateComponents *time = [self.dayPicker.calendar componentsInTimeZone:self.times[i].timeZone fromDate:self.times[i].date];
            NSInteger value = time.hour * 60 + time.minute;
            [minutes addObject:@(value)];
            [details addObject:[NSString stringWithFormat:@"%@ %@", names[i], PrayerTime(value)]];
        } else if (self.action == PrayerDemoSetSwitches) {
            BOOL on = self.states[i].selectedSegmentIndex == 1;
            if (on) { enabled |= 1 << i; }
            [details addObject:[NSString stringWithFormat:@"%@ %@", names[i], on ? NSLocalizedString(@"On", nil) : NSLocalizedString(@"Off", nil)]];
        } else {
            [details addObject:names[i]];
        }
    }
    CE_Cmd *command;
    if (self.action == PrayerDemoSetTimes) {
        command = [[CE_SyncPrayerTimeCmd alloc] initWithYear:day.year month:day.month day:day.day mask:mask minutes:minutes];
    } else if (self.action == PrayerDemoClearTimes) {
        command = [[CE_SyncPrayerTimeCmd alloc] initClearWithYear:day.year month:day.month day:day.day mask:mask];
    } else {
        command = [[CE_SyncPrayerSwitchCmd alloc] initWithYear:day.year month:day.month day:day.day mask:mask enabledMask:enabled];
    }
    if (!command) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Check the date and selected prayers.", nil) message:nil preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Close", nil) style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    NSString *summary = [NSString stringWithFormat:@"%@\n%@", PrayerDate(day.year, day.month, day.day), [details componentsJoinedByString:@" · "]];
    void (^send)(void) = ^{
        self.onApply(command, date, summary);
        [self dismissViewControllerAnimated:YES completion:nil];
    };
    if (self.action != PrayerDemoClearTimes) { send(); return; }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Delete these times and switches?", nil) message:summary preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Cancel", nil) style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Clear Selected", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        send();
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

+ (NSString *)summaryForTable:(NSDictionary *)table type:(K6_DataFuncType)type {
    NSUInteger status = [table[@"status"] unsignedIntegerValue];
    NSArray *records = table[@"records"];
    NSMutableString *text = [NSMutableString stringWithFormat:NSLocalizedString(@"%ld · Version %@ · %lu dates", nil),
                             (long)type, table[@"tableVersion"], (unsigned long)records.count];
    [text appendFormat:@"\n%@", (status & 1) ? NSLocalizedString(@"Clock synced", nil) : NSLocalizedString(@"Sync the device clock to enable reminders.", nil)];
    if (status & 2) { [text appendFormat:@"\n%@", NSLocalizedString(@"Storage needs maintenance.", nil)]; }
    if (status & 4) { [text appendFormat:@"\n%@", NSLocalizedString(@"Recovery required. Keep your last good backup.", nil)]; }
    if (records.count == 0) { [text appendFormat:@"\n%@", NSLocalizedString(@"No prayer times stored.", nil)]; }
    NSArray *names = PrayerNames();
    for (NSDictionary *row in records) {
        [text appendFormat:@"\n\n%@", PrayerDate([row[@"year"] integerValue], [row[@"month"] integerValue], [row[@"day"] integerValue])];
        NSUInteger valid = [row[@"validMask"] unsignedIntegerValue], enabled = [row[@"enabledMask"] unsignedIntegerValue];
        NSArray *minutes = row[@"minutes"];
        for (NSUInteger i = 0; i < names.count; i++) {
            [text appendFormat:@"\n%@  ", names[i]];
            if (!(valid & (1 << i))) {
                [text appendString:NSLocalizedString(@"Not set", nil)];
                continue;
            }
            if (type == DATA_TYPE_PRAYER_TIME && i < minutes.count && [minutes[i] isKindOfClass:NSNumber.class]) {
                [text appendFormat:@"%@  ", PrayerTime([minutes[i] integerValue])];
            }
            [text appendString:(enabled & (1 << i)) ? NSLocalizedString(@"On", nil) : NSLocalizedString(@"Off", nil)];
        }
    }
    return text;
}

@end
