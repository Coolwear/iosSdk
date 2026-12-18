//
//  DataReceiver.m
//  sdkdemo
//
//  Created by coolwear on 2022/9/21.
//

#import "DataReceiver.h"
#import "CounterHistoryStore.h"
#import "DeviceInfoModel.h"
#import <BluetoothLibrary/BluetoothLibrary.h>

static NSDictionary *CEReceivedDataWithoutDeviceLogs(NSDictionary *receiveData) {
    K6_DataFuncType dataType = [receiveData[@"DataType"] integerValue];
    if (dataType == DATA_TYPE_DLOG_DATA) {
        return nil;
    }

    NSArray<NSDictionary *> *items = receiveData[@"Data"];
    if (dataType != DATA_TYPE_DEV_SYNC || ![items isKindOfClass:NSArray.class]) {
        return receiveData;
    }

    NSMutableArray<NSDictionary *> *filteredItems = [NSMutableArray arrayWithCapacity:items.count];
    BOOL didFilterDeviceLogs = NO;
    for (NSDictionary *item in items) {
        NSDictionary *filteredItem = CEReceivedDataWithoutDeviceLogs(item);
        didFilterDeviceLogs = didFilterDeviceLogs || filteredItem != item;
        if (filteredItem) {
            [filteredItems addObject:filteredItem];
        }
    }

    if (!didFilterDeviceLogs) {
        return receiveData;
    }
    if (filteredItems.count == 0) {
        return nil;
    }

    NSMutableDictionary *filteredData = [receiveData mutableCopy];
    filteredData[@"Data"] = filteredItems;
    return filteredData;
}

// 同一台设备的同一请求写回同一文件，重发不会产生重复记录。
static BOOL CESaveCounterRequest(NSDictionary *data, NSString *deviceID, NSError **error) {
    if (!deviceID.length) { return NO; }
    NSURL *folder = [NSFileManager.defaultManager URLForDirectory:NSApplicationSupportDirectory
                                                       inDomain:NSUserDomainMask
                                              appropriateForURL:nil create:YES error:error];
    if (!folder) { return NO; }
    NSString *name = [NSString stringWithFormat:@"Counter-%@-%@-%@.plist",
                      deviceID, data[@"roundNumber"], data[@"requestNumber"]];
    return [data writeToURL:[folder URLByAppendingPathComponent:name] error:error];
}

static void CELogCounterResult(NSString *message, NSString *direction) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSNotificationCenter.defaultCenter postNotificationName:@"CEOriginalDataLog" object:nil
                                                       userInfo:@{@"direction": direction, @"data": message}];
    });
}

NSNotificationName const CECounterSavePendingDidChange = @"CECounterSavePendingDidChange";

@implementation DataReceiver {
    dispatch_queue_t _counterSaveQueue;
    NSDictionary *_counterSaveRequest;
    __weak CBPeripheral *_counterPeripheral;
    dispatch_queue_t _historyQueue;
    NSUInteger _historySession;
    __weak CBPeripheral *_historyPeripheral;
}

+ (instancetype)shared{
    static DataReceiver *single = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        single = [[DataReceiver alloc] _init];
    });
    return single;
}


- (instancetype)_init {
    if (self = [super init]) {
        _counterSaveQueue = dispatch_queue_create("com.coolwear.demo.counter-save", DISPATCH_QUEUE_SERIAL);
        _historyQueue = dispatch_queue_create("com.coolwear.demo.counter-history", DISPATCH_QUEUE_SERIAL);
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveBleData:) name:CEProductK6ReceiveDataNoticeKey object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(bluetoothStatusChanged:) name:ProductStatusChangeNoticeKey object:nil];
//        [self initSubject];
    }
    return self;
}

- (void)loadSavedCountsForDeviceID:(NSString *)deviceID
                         completion:(void (^)(NSArray<NSDictionary *> *, NSError *))completion {
    // 与保存共用串行队列，确保刚收到的 177 已完成写入。
    dispatch_async(_counterSaveQueue, ^{
        NSFileManager *manager = NSFileManager.defaultManager;
        NSError *error = nil;
        NSURL *folder = [manager URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask
                                appropriateForURL:nil create:YES error:&error];
        NSArray *keys = @[NSURLContentModificationDateKey, NSURLIsRegularFileKey];
        NSArray<NSURL *> *files = folder ? [manager contentsOfDirectoryAtURL:folder includingPropertiesForKeys:keys
                                                                   options:NSDirectoryEnumerationSkipsHiddenFiles error:&error] : nil;
        NSString *prefix = [NSString stringWithFormat:@"Counter-%@-", deviceID];
        NSMutableArray<NSDictionary *> *records = [NSMutableArray array];
        for (NSURL *file in files) {
            if (![file.lastPathComponent hasPrefix:prefix] || ![file.pathExtension isEqualToString:@"plist"]) { continue; }
            NSDictionary *attributes = [file resourceValuesForKeys:keys error:nil];
            NSDate *date = attributes[NSURLContentModificationDateKey];
            if (!date || ![attributes[NSURLIsRegularFileKey] boolValue]) { continue; }
            [records addObject:@{@"file": file, @"date": date}];
        }
        [records sortUsingDescriptors:@[[NSSortDescriptor sortDescriptorWithKey:@"date" ascending:NO]]];
        NSMutableArray *recent = [NSMutableArray array];
        for (NSDictionary *record in records) {
            NSDictionary *data = [NSDictionary dictionaryWithContentsOfURL:record[@"file"] error:&error];
            if (![data[@"roundNumber"] isKindOfClass:NSNumber.class] ||
                ![data[@"requestNumber"] isKindOfClass:NSNumber.class] ||
                ![data[@"counterNum"] isKindOfClass:NSNumber.class]) { continue; }
            [recent addObject:@{@"date": record[@"date"], @"data": data}];
            if (recent.count == 10) { break; }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(recent, recent.count ? nil : error);
        });
    });
}

// 177 的接收确认由 SDK 发送。只有本地写入成功且用户点击后，Demo 才发 31 B1 的 01。
- (void)updatePendingCounterSave:(NSDictionary *)request {
    if (_pendingCounterSave == request) { return; }
    _pendingCounterSave = request;
    [NSNotificationCenter.defaultCenter postNotificationName:CECounterSavePendingDidChange object:self];
}

- (BOOL)canReplyToCounterSave:(NSDictionary *)request {
    CEProductK6 *product = CEProductK6.shareInstance;
    return request && request == _counterSaveRequest && _counterPeripheral &&
           _counterPeripheral == product.peripheral && product.status == ProductStatus_completed;
}

- (void)receiveCounterSaveRequest:(NSDictionary *)data {
    if (![data isKindOfClass:NSDictionary.class]) { return; }
    NSNumber *roundID = data[@"roundNumber"];
    NSNumber *requestID = data[@"requestNumber"];
    NSNumber *count = data[@"counterNum"];
    if (!roundID || !requestID || !count) { return; }

    CBPeripheral *peripheral = CEProductK6.shareInstance.peripheral;
    NSString *deviceID = peripheral.identifier.UUIDString;
    NSDictionary *request = @{@"roundNumber": roundID, @"requestNumber": requestID, @"counterNum": count};
    // K88 从发出请求起等待 3 秒，Demo 不限制发送时间。重发相同请求时不重复保存或再次开放已确认的按钮。
    if (_counterPeripheral == peripheral && [_counterSaveRequest isEqualToDictionary:request]) { return; }

    _counterSaveRequest = request;
    _counterPeripheral = peripheral;
    [self updatePendingCounterSave:nil];

    dispatch_async(_counterSaveQueue, ^{
        NSError *error = nil;
        BOOL saved = CESaveCounterRequest(request, deviceID, &error);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self->_counterSaveRequest != request) { return; }
            if (![self canReplyToCounterSave:request]) {
                CELogCounterResult(NSLocalizedString(@"177 Connection changed. No reply sent.", nil), @"ERR");
                return;
            }
            if (!saved) {
                self->_counterSaveRequest = nil;
                CELogCounterResult(error.localizedDescription ?: NSLocalizedString(@"Counter save failed (02)", nil), @"ERR");
                [self sendCounterSaveResult:request success:NO];
                return;
            }
            [self updatePendingCounterSave:request];
            CELogCounterResult(NSLocalizedString(@"177 Saved locally. Tap Send Save Success now. K88 waits 3 seconds after sending 177. A late reply will not reset the count.", nil), @"INFO");
        });
    });
}

- (BOOL)sendCounterSaveSuccessForRequest:(NSDictionary *)request {
    if (!request || request != self.pendingCounterSave) { return NO; }
    [self updatePendingCounterSave:nil];
    if (![self canReplyToCounterSave:request]) { return NO; }
    [self sendCounterSaveResult:request success:YES];
    return YES;
}

- (void)sendCounterSaveResult:(NSDictionary *)request success:(BOOL)success {
    CE_SyncCounterSaveResultCmd *reply = [[CE_SyncCounterSaveResultCmd alloc]
        initWithRoundNumber:[request[@"roundNumber"] unsignedIntValue]
        requestNumber:[request[@"requestNumber"] unsignedShortValue] success:success];
    [CEProductK6.shareInstance sendCmdToDevice:reply complete:^(NSError *sendError) {
        // 发送失败后允许设备重发，旧回调不能影响后来收到的请求。
        if (sendError && self->_counterSaveRequest == request) {
            self->_counterSaveRequest = nil;
        }
        NSString *message = sendError
            ? [NSString stringWithFormat:NSLocalizedString(@"177 reply failed (%@)", nil), sendError.localizedDescription]
            : NSLocalizedString(@"177 Reply sent. Check report 163 for a count of 0 to confirm the reset.", nil);
        CELogCounterResult(message, sendError ? @"ERR" : @"DONE");
    }];
}

- (BOOL)supportsCounterHistory {
    CEProductK6 *product = CEProductK6.shareInstance;
    return _historyPeripheral && _historyPeripheral == product.peripheral && product.status == ProductStatus_completed;
}

- (void)loadHistoryStatisticsForDeviceID:(NSString *)deviceID completion:(void (^)(NSDictionary *))completion {
    dispatch_async(_historyQueue, ^{
        NSDictionary *statistics = [CounterHistoryStore statisticsForDeviceID:deviceID];
        dispatch_async(dispatch_get_main_queue(), ^{ completion(statistics); });
    });
}

// App 启动时注册接收通知。主动补传和查询返回均走此处，不依赖功能页是否已打开。
- (void)receiveCounterHistory:(NSDictionary *)info {
    CEProductK6 *product = CEProductK6.shareInstance;
    CBPeripheral *peripheral = product.peripheral;
    NSString *deviceID = info[@"deviceID"];
    NSDictionary *data = info[@"Data"];
    if (product.status != ProductStatus_completed || ![peripheral.identifier.UUIDString isEqualToString:deviceID] ||
        ![data isKindOfClass:NSDictionary.class] || !data[@"isEnd"]) { return; }

    // SDK 仅对合法的 31 B7 发布通知。查询应答 34 B7 不会进入此分支。
    _historyPeripheral = peripheral;
    if ([data[@"isEnd"] boolValue]) {
        [NSNotificationCenter.defaultCenter postNotificationName:@"DataReceivceFinish" object:nil userInfo:info];
        return;
    }
    NSUInteger session = _historySession;
    dispatch_async(_historyQueue, ^{
        CounterHistorySaveResult result = [CounterHistoryStore saveRecord:data forDeviceID:deviceID];
        dispatch_async(dispatch_get_main_queue(), ^{
            // 写盘期间断开或切换设备时，保留落盘记录，等本条重传后再确认。
            if (session != self->_historySession || peripheral != product.peripheral || !self.supportsCounterHistory) { return; }
            BOOL saved = result == CounterHistorySaved || result == CounterHistoryDuplicate;
            CE_SyncCounterHistoryResultCmd *reply = [[CE_SyncCounterHistoryResultCmd alloc]
                initWithRecordId:[data[@"recordId"] unsignedIntValue] count:[data[@"count"] unsignedShortValue] success:saved];
            if (!reply) { return; }
            [product sendCmdToDevice:reply complete:^(NSError *error) {
                if (error && session == self->_historySession) {
                    CELogCounterResult([NSString stringWithFormat:NSLocalizedString(@"183 Reply failed. Sync again. %@", nil),
                                        error.localizedDescription], @"ERR");
                }
            }];
            NSString *status = nil;
            switch (result) {
                case CounterHistorySaved: status = NSLocalizedString(@"Saved (01)", nil); break;
                case CounterHistoryDuplicate: status = NSLocalizedString(@"Already saved, counted once (01)", nil); break;
                case CounterHistoryConflict: status = NSLocalizedString(@"Record ID conflict (02)", nil); break;
                case CounterHistorySaveFailed: status = NSLocalizedString(@"Save failed (02)", nil); break;
            }
            CELogCounterResult([NSString stringWithFormat:NSLocalizedString(@"183 Record %@ · %@ counts · %@", nil),
                                data[@"recordId"], data[@"count"], status], saved ? @"INFO" : @"ERR");
        });
    });
}

- (void)receiveBleData:(NSNotification *)noti{
    
    NSDictionary *receiveData = CEReceivedDataWithoutDeviceLogs(noti.userInfo);
    NSDictionary *data = receiveData[@"Data"];
    if (!data) {
        // 异常的 176 / 178 回包没有 Data，通知界面显示错误，不写入数据模型。
        NSInteger type = [receiveData[@"DataType"] integerValue];
        if (type == DATA_TYPE_COUNTER_RESET_MODE || type == DATA_TYPE_COUNTER_VIBRATION_CONFIG) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:@"DataReceivceFinish" object:nil userInfo:receiveData];
            });
        }
        return;
    }
    
    K6_DataFuncType dataFuncType = [receiveData[@"DataType"] integerValue];
    switch (dataFuncType) {
        case DATA_TYPE_COUNTER_HISTORY:
            [self receiveCounterHistory:receiveData];
            return;
        case DATA_TYPE_SLEEP: {
 //            [self parseSleepData:(NSArray *)data];
            break;
        }
            
        case DATA_TYPE_USER_CHANGE:
            // 在配对完成后处理
            break;
        case DATA_TYPE_DEVINFO:
        case DATA_TYPE_BATTERY_INFO:
        case DATA_TYPE_OTA_STATUS:
        case DATA_TYPE_ALARM:
        case DATA_TYPE_MESSAGE_NOTICE:
        case DATA_TYPE_SITTING_REMIND:
        case DATA_TYPE_FORGET_DISTURB:
        case DATA_TYPE_CALL_ALARM:
        case DATA_TYPE_MESSAGE_ALARM:
        case DATA_TYPE_HAND_RISE_SWITCH:
        case DATA_TYPE_HEART_AUTO_SWITCH:
        case DATA_TYPE_DRINK_ALARM:
        case DATA_TYPE_TARGET_ALARM:
        case DATA_TYPE_TIME:
        case DATA_TYPE_USERINFO: {
//            [self saveReceiveData:data type:dataFuncType];
            break;
        }
         
        case DATA_TYPE_REAL_SPORT:
        case DATA_TYPE_HISTORY_SPORT: {
//                            [self analysisSportData:data];
            break;
        }
        
        case DATA_TYPE_REAL_HEART:
        case DATA_TYPE_EXERCISE_HEART:
        case DATA_TYPE_HISTORY_HEART:{
//            [self parseHeartData:data funType:dataFuncType];
            break;
        }
        
        case DATA_TYPE_MIX_SPORT: {
//            [self parseMixSportData:data];
            break;
        }
    
        case DATA_TYPE_DEV_SYNC: {
            // 强制校正设备类型，从设备里面选择连接设备已经指定了设备类型（列表里面是按照名称过滤，在测试时可能会出现与实际类型不符合）
            // 接收到设备数据时会包含实际设备类型
//            [YDUserDataManager saveDeviceType:[CEProductK6 shareInstance].pid];
//            
//            // 收到混杂数据（数组） 循环解析数据, 需要 重新保存到app本地
//            for (NSDictionary *subDic in data) {
//                K6_DataFuncType subType = [subDic[@"DataType"] intValue];
//                NSDictionary *subData = subDic[@"Data"];
//                [self saveReceiveData:subData type:subType];
//            }
            break;
        }
        
        case DATA_TYPE_FIND_PHONE_OR_DEVICE: {
            
            break;
        }
            
        case DATA_TYPE_PHOTOGRAPH_ONOFF:{
            //拍照 不带 有效数据
        
            break;
        }
            
        case DATA_TYPE_APP_SPORT: {
//            [self.sportingStatusSubject sendNext:receiveData];
        }
            break;
            
        case DATA_TYPE_REAL_BP: {
            NSArray *bpDictionaryArray = data[@"data"];
            NSMutableArray *bpArray = [NSMutableArray array];
//            for (NSDictionary *dic in bpDictionaryArray) {
//                YDBloodPressureModel *bp = [YDBloodPressureModel mj_objectWithKeyValues:dic];
//                [bpArray addObject:bp];
//            }
//            [YDBloodPressureModel saveArrayToDB:bpArray complete:^{
//                DLog(@"血压数据存储到数据库");
//            }];
//            [self.bloodPressureSubject sendNext:bpArray];
        }
            break;
        case DATA_TYPE_REAL_O2: {
            NSArray *o2DictionaryArray = data[@"data"];
            NSMutableArray *o2Array = [NSMutableArray array];
//            for (NSDictionary *dic in o2DictionaryArray) {
//                YDBloodOxygenModel *model = [YDBloodOxygenModel modelWithDict:dic];
//                if (model.time > 0) {
//                    [o2Array addObject:model];
//                }
//            }
//            [YDBloodOxygenModel saveArrayToDB:o2Array complete:nil];
//            [self.bloodOxygenSubject sendNext:o2Array];
        }
            break;

        case DATA_TYPE_HR_CONTROL: {
            // app没有用到所以删除了
            
//            NSInteger onoff = integerFromObject(data, @"onoff");
//            [self.controlStatusSubject sendNext:[NSNumber numberWithInteger:onoff]];
        }
            break;

        case DATA_TYPE_WATCH_FACE_INFO: {
           
        }
            break;
            
        case DATA_TYPE_WATCH_FACE_START: {
            
        }
            break;
        case DATA_TYPE_CONTACT_SYNC: {
         
        }
            break;
        case DATA_TYPE_ALIPAY_RAW_DATA:{
        
        }
            break;

        case DATA_TYPE_MOTION_DATA: {

        }
            break;
        case DATA_TYPE_COUNTER_SAVE_REQUEST:
            [self receiveCounterSaveRequest:data];
            break;
        case DATA_TYPE_COUNTER: {

        }
            break;

        default:
            break;
    }
    BaseModel *model = [BaseModel mj_objectWithKeyValues:receiveData];
    if (model) {
        [DataManager.shared storage:model];
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSNotificationCenter.defaultCenter postNotificationName:@"DataReceivceFinish" object:nil userInfo:receiveData];
    });
}

/// 保存数据
- (void)saveReceiveData:(NSDictionary *)dicData type:(K6_DataFuncType)type{
    NSLog(@"saveReceiveData %@ type: %zi", dicData, type);
    switch (type) {
        case DATA_TYPE_DEVINFO:{
//            CEDeviceInfoModel* model = [CEDeviceInfoModel mj_objectWithKeyValues:dicData];
//
//            [WatchK6.requester bind:YES];
//            [WatchK6.informant bind:model];
//            [WatchK6.connector snycDialInfo];
//
//            [OTAInspector.shared syncData:model];
//            [self.deviceInfoSubject sendNext:model];

//            DLog(@"接收到设备信息：customerID=%i", model.customer_id);
        }
            break;
        case DATA_TYPE_BATTERY_INFO:{
//            NSInteger electricity = [dicData[@"battery_capacity"] integerValue];
//            WatchK6.informant.electricity = electricity;
        }
            break;
        case DATA_TYPE_OTA_STATUS:{
            // 处理 OTA 在 YDOTAManager
        }
            break;
        case DATA_TYPE_ALARM:{
//            [AlarmStore store:dicData];
        }
            break;
        case DATA_TYPE_SET_TARGET:{
        }
            break;
        case DATA_TYPE_MESSAGE_NOTICE:{
            
        }
            break;
        case DATA_TYPE_SITTING_REMIND:{
    
        }
            break;
        case DATA_TYPE_FORGET_DISTURB:{

        }
            break;
        case DATA_TYPE_USERINFO:{
  
        }
            break;
            
        case DATA_TYPE_UNIT_SETTING:{
//            [UnitStore store:dicData];
        }
            break;
            
        case DATA_TYPE_CALL_ALARM: {

        }
            break;
            
        case DATA_TYPE_MESSAGE_ALARM: {
           
        }
            break;
            
        case DATA_TYPE_HAND_RISE_SWITCH: {
          
        }
            break;
            
        case DATA_TYPE_HEART_AUTO_SWITCH: {
           
        }
            break;
            
        case DATA_TYPE_DRINK_ALARM: {
          
        }
            break;
            
        case DATA_TYPE_TARGET_ALARM: {
//            BOOL onoff = [dicData[@"onoff"] boolValue];
//            [ReachGoalStorage store:onoff];
        }
            break;
            
        case DATA_TYPE_TIME: {
//            CETimeFormatModel *model = [CETimeFormatModel mj_objectWithKeyValues:dicData];
//            [model saveToDB:nil];
        }
            break;
        
        case DATA_TYPE_MESSAGE_SWITCH: {
            
        }
            break;
            
        case DATA_TYPE_FUNCTION_CONTROL: {
            
        }
            break;
        
        case DATA_TYPE_WOMAN_STAGE_INFO: {
        
        }
            break;
            
        case DATA_TYPE_HARDWARE_INFO: {
        
        }
            break;
        case DATA_TYPE_BTEDR_ADDR:{

        }
            break;
        default: {
        }
            break;
    }
}

- (void)bluetoothStatusChanged:(NSNotification *)noti {
    
//    [self stopTimer];
    NSInteger status = [noti.object intValue];
    // 设备快速重连时可能复用原来的 CBPeripheral，旧请求不能跨连接回复。
    if (status != ProductStatus_completed) {
        _historySession++;
        _historyPeripheral = nil;
        _counterSaveRequest = nil;
        _counterPeripheral = nil;
        [self updatePendingCounterSave:nil];
    }
    if ([[noti object] intValue] < ProductStatus_connected) {
//        [self findPhoneForOnoff:NO];
    }
    
    if (status == ProductStatus_completed) {
        CEProductK6 *product = CEProductK6.shareInstance;
        NSString *uuid = product.peripheral.identifier.UUIDString;
        if (uuid.length > 0 && ![uuid isEqualToString:product.lastConnectUUId]) {
            [product saveConnectedUUid];
        }
        [self syncData];
//        [WeatherManager.shared update];
    }
    
    //如果断开蓝牙设备了，就10秒轮询自动连接一次
    if (status == ProductStatus_powerOff ||
        status == ProductStatus_disconnected) {
//        [self startTimer];
    }
    
//    WatchK6.informant.name = CEProductK6.shareInstance.peripheral.name;
//    [self.connectionStatusSubject sendNext:@(status)];
}

- (void)syncData {

    CE_SyncHybridCmd *tHybridCmd = [[CE_SyncHybridCmd alloc] init];
    
    CE_SyncUserInfoCmd *infoCmd = [self userInfoCmd];
    
    CE_SyncGoalCmd *gCmd = [self goalCmd];
    
    YD_SyncLanguageCmd *lCmd = [[YD_SyncLanguageCmd alloc] initWithLanguage:0];
    
    CE_SyncTimeCmd *tCmd = [self timeCmd];
    
    CE_SensorCmd *sensorCmd = [[CE_SensorCmd alloc] init];
    sensorCmd.onoff = 1;

    CE_SyncPairOKCmd *tPairOkCmd = [[CE_SyncPairOKCmd alloc] init];
    tPairOkCmd.firstPairStatus = 0;

    tHybridCmd.infoItems = @[infoCmd, gCmd, lCmd, tCmd, sensorCmd, tPairOkCmd];
    [[CEProductK6 shareInstance] sendCmdToDevice:tHybridCmd complete:nil];
}

- (CE_SyncUserInfoCmd *)userInfoCmd{
    CE_SyncUserInfoCmd *cmd = [[CE_SyncUserInfoCmd alloc] init];
    cmd.userId = 0;
    cmd.sex = 0;
    cmd.age = 18;
    cmd.height = 170;
    cmd.weight = 60;
    cmd.lrHand = 1;
    return cmd;
}

- (CE_SyncGoalCmd *)goalCmd{
    CE_SyncGoalCmd *cmd = [[CE_SyncGoalCmd alloc] init];
    cmd.sleep = 480;
    cmd.step = 2000;
    cmd.distance = 5000;
    cmd.calories = 1200;
    cmd.sportTime = 30;
    return cmd;
}
- (CE_SyncTimeCmd *)timeCmd{
    CE_SyncTimeCmd *timeCmd = [[CE_SyncTimeCmd alloc] init];
    timeCmd.absTime = [[NSDate date] timeIntervalSince1970];
    timeCmd.offsetTime = (uint32_t)[NSTimeZone defaultTimeZone].secondsFromGMT;
    timeCmd.format = 1;
    timeCmd.mdFormat = 1;
    return timeCmd;
}
@end
