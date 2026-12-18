# iOS 蓝牙SDK使用指南

##	工程配置

1. 将`BluetoothLibrary.framework`拖入工程

2.  *Targets* ->  *General* -> *Frameworks,Libraries,and Embedded Content* 修改为 `Embed & Sign`

3. info.plist文件中添加蓝牙权限 `Privacy - Bluetooth Always Usage Description`

4.   在需要的地方导入头文件`#import <BluetoothLibrary/BluetoothLibrary.h>`

##	使用指南

### 数据接收
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveBleData:) name:CEProductK6ReceiveDataNoticeKey object:nil];

###	查找设备
	// 开始扫描
	[[CEProductK6 shareInstance] startScan];
	
	// 手动停止扫描
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
       [[CEProductK6 shareInstance] stopScan];
    });
 
 接收设备数据
 	
 	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receivePeripherals:) name:ScanPeripheralsNoticeKey object:nil];
 
### 设备的连接与解绑

 初始化单例 `CEProductK6.shareInstance`
 
 	// 连接设备
 	- (void)connect:(CBPeripheral *)peripheral;
 	
 	// 自动连接设备
 	1. 初次连接后调用 - (void)saveConnectedUUid; 方法保存蓝牙uuid
 	2. 自动连接调用 - (void)startAutoConnect; 方法
 
 	// 解绑
 	- (void)releaseBind;

Demo 在收到 `ProductStatus_completed` 后调用 `saveConnectedUUid`。设备意外断开时，SDK 使用保存的 UUID 尝试重连，恢复连接后继续使用当前设备功能页。点击功能页的 **返回**（**Back**）会调用 `releaseBind` 并清除绑定，下次连接时需重新选择设备。

### 扫码连接
	
扫描二维码获取字符串 `coolwear,[mac],[蓝牙名字],[customerId]`

验证前缀是否是`coolwear`, 是则可进行扫码连接,否则不是连接二维码

由于`<CoreBluetooth/CoreBluetooth.h>`无法直接通过mac地址连接蓝牙,app使用以下步骤进行连接
	
	1. 后台扫描设备2秒(具体多久自定义)获取到附近蓝牙设备
	2. 通过二维码扫描获取到的mac地址与第1步得到的设备进行比对查找到目标设备
	3. 调用连接设备方法


### 心率sensor相关的控制命令

`DATA_TYPE_HR_CONTROL`

	typedef enum{
		HR_ CONTROL_TYPE_NULL = 0,
		HR_ CONTROL_TYPE_HR,
		HR_ CONTROL_TYPE_BP,
		HR_ CONTROL_TYPE_O2,
		HR_ CONTROL_TYPE_ECG,
	}HR_CONTROL_TYPE;
	
	onoff:	//0关闭 1打开
	type:	//类型 HR_CONTROL_TYPE

### 心率

> CE_SyncHeartRateCmd

	参数列表
	status: 0关闭检测 1开始检测

数据类型	`DATA_TYPE_REAL_HEART`
	
	数据结构
	{
		"remainItemCount": 	//总共还有多少条数据
		"curItemCount":		//当前数据条目数量
		"heartInfos":	 {
			time: 		//检测时间
			heartNum:   //心率值	
		}
	}

	
### 血氧

> CE_SyncHeartO2Cmd
	
	参数列表
	status: 0关闭检测 1开始检测

数据类型 `DATA_TYPE_REAL_O2`
	
	数据结构
	{
		"remainItemCount": 	//总共还有多少条数据
		"curItemCount":		//当前数据条目数量
		"data":	 {
			time:	//检测时间
			O2:   	//心率值	
		}
	}

### 血压

> CE_SyncBloodPressureCmd
	
	参数列表
	status: 0关闭检测 1开始检测

数据类型 `DATA_TYPE_REAL_BP`
	
	数据结构
	{
		"remainItemCount": 	//总共还有多少条数据
		"curItemCount":		//当前数据条目数量
		"data":	 {
			time:			//检测时间
			systolic:   	//收缩压
			diastolic:   	//舒张压
		}
	}
	
	
### 睡眠
设备只要检测到睡眠情况就会进行数据发送,同一段数据只会发送一次.app需要将数据收集,再进行分析.

数据类型 `DATA_TYPE_SLEEP`

	数据结构
	{
		"remainItemCount": 	//总共还有多少条数据
		"curItemCount":		//当前数据条目数量
		"sleepInfos":	 {
			SleepStartTime:	//睡眠开始时间
			SleepType: 		//睡眠状态
		}
	}
	
	睡眠类型
	typedef enum
	{ 
		SLEEP_NONE = 0,
		SLEEP_START,	//睡眠开始
		SLEEP_DEEP,		//深睡
		SLEEP_LIGHT,	//浅睡
		SLEEP_WAKEUP	//苏醒
	} SLEEP_STATUS_TYPE;

备注: 一次完整的睡眠开始一定是`SLEEP_START` 结束一定是`SLEEP_WAKEUP`

主动读取睡眠记录的调用方式及回包结构见 [新增蓝牙命令](#新增蓝牙命令)。

### 用户信息设置
> CE_SyncUserInfoCmd
	
	userId:	//用户id
	sex:	//性别
	age:	//年龄
	height:	//身高
	weight:	//体重
	lrHand:	//用户左右手习惯  0:左手 ，1：右手

### 语言设置
> YD_SyncLanguageCmd
	
	0：英语
	1：中文
	2：Spanish(西班牙)
	3：Italian(意大利)
	4：Portuguese(葡萄牙)
	5：French(法语) 
	6：Japanese(日语)
	7：俄语 
	8：韩语
	9：德语 
	10：繁体中文
	11：阿拉伯语 
	12：印尼语 
	13：土耳其语 
	14：乌克兰语
	15：希伯来语 
	16：波兰语 
	17：印地语 
	18：克罗地亚语 
	19：希腊语
	20：泰语
	21：越南语 
	22：波斯语
	23：荷兰语
	24：罗马尼亚语
	25：加利西亚语(gallego)
	26：巴斯克语(euskera)
	27：加泰罗尼亚语(catalán)

### 闹钟设置

 > CE_SyncAlarmK6Cmd
 	
 	alarmItems: CE_AlarmItem对象数组
 
 > CE_AlarmItem
 
 	repeatDay:		//周重复设置WeekRepeatDay枚举,具体见SDK
 	isRepeatWeek:	//是否每周重复,设备返回时候直接判断repeatDay 的值即可
 	hour:			//闹钟提醒的小时
 	min: 			//闹钟提醒的分钟
 	status:			//闹钟提醒状态 0:关闭 1:打开
 
 > CE_RequestAlarmInfoCmd 闹钟数据获取

	数据类型 DATA_TYPE_ALARM
	
 	alarm_infos: {
 		alarmType:  //闹钟类型0普通闹钟 1智能闹钟(暂时未开放,默认0)
 		repeatDay:	//最高位表示是否重复,1表示重复,0表示不重复(等同repeatDay=127),当重复时接收到的数据需要减去128才是正确的repeatDay
 		hour:  		//闹钟提醒的小时
 		min:  		//闹钟提醒的分钟
 		status:		//闹钟提醒状态 0:关闭 1:打开
 		name:		//闹钟名字(暂时未开放)
 	}

### 同步时间到设备

> CE_SyncTimeCmd
	
	参数说明:
	absTime:	//时间戳，是相对于1970-1-1的时间 单位 秒
	offsetTime:	//是相对于伦敦0时区的偏移时区值 单位 秒
	format:		//0:12小时制, 1:24小时制.
	mdFormat; 	//日期格式 0: 月-日, 1: 日-月
	
### 设置第三方app通知信息 CE_SyncWatchMenuCmd
	
	设置指令 CE_SyncWatchMenuCmd
	数据同步 DATA_TYPE_MESSAGE_SWITCH
	参数说明
	allSwitch: Bool  //总开关
	email: Bool
	facebook: Bool
	instagram: Bool
	kakaoTalk: Bool
	line: Bool
	linkedIn: Bool
	other: Bool
	qq: Bool
	skype: Bool
	telegram: Bool
	twitter: Bool
	wechat: Bool
	whatsapp: Bool

### 来电提醒设置 	
	设置指令 YD_SyncCallAlarmCmd
	数据同步 DATA_TYPE_CALL_ALARM
	参数说明
	onoff: //0关闭 1开启
	
### 短信提醒设置
	设置指令: YD_SyncSMSAlarmCmd
	数据同步: DATA_TYPE_MESSAGE_ALARM
	参数说明
	onoff: //0关闭 1开启

### 达标提醒
	设置指令: YD_SyncFinishGoalCmd
	数据同步: DATA_TYPE_TARGET_ALARM
	参数说明
	onoff: //0关闭 1开启

### 喝水提醒
	设置指令: YD_SyncDrinkAlarmCmd
	参数说明:
	onoff:			//开关 0关闭 1开启
	start_hour:		//提醒开始时间(小时)
	start_min:		//提醒开始时间(分钟)
	end_hour:		//提醒结束时间(小时)
	end_min:		//提醒结束时间(分钟)
	interval:		//提醒间隔 0:30分钟 1:1小时 2:2小时 3:3小时
	
	数据同步: DATA_TYPE_DRINK_ALARM
	参数说明
	isOpen: 		//0关闭 1开启
	startHour:		//提醒开始时间(小时)
	startMin:		//提醒开始时间(分钟)
	endHour:		//提醒结束时间(小时)
	endMin:			//提醒结束时间(分钟)
	interval:		//提醒间隔 0:30分钟 1:1小时 2:2小时 3:3小时

### 抬腕亮屏设置
	设置指令: YD_SyncUpBrightCmd
	参数说明:
	onoff:			//开关 0关闭 1开启
	start_hour:		//提醒开始时间(小时)
	start_min:		//提醒开始时间(分钟)
	end_hour:		//提醒结束时间(小时)
	end_min:		//提醒结束时间(分钟)
	
	数据同步: DATA_TYPE_HAND_RISE_SWITCH
	参数说明
	onoff: 			//0关闭 1开启
	startHour:		//提醒开始时间(小时)
	startMin:		//提醒开始时间(分钟)
	endHour:		//提醒结束时间(小时)
	endMin:			//提醒结束时间(分钟)

### 自动心率检测设置

	设置指令: YD_SyncAutoHeartCmd
	数据同步: DATA_TYPE_HAND_RISE_SWITCH
	参数说明:
	onoff:			//自动心率,每10分钟检测一次, 0关闭 1开启
	hr24hOnoff:		//24小时心率测量

### 同步APP运动

> YD_SyncSportCmd
	
	参数说明:
	type:			//APP运动类型，跑步，骑行……
	status:			//APP运动的当前状态，详见：SPORT_STATUS_TYPE 
	time:			//APP运动的总时长,单位秒
	distance:		//APP运动的总距离,单位米
	
	typedef enum{
		SPORT_STATUS_STOP = 0, 		//停止
		SPORT_STATUS_START,			//开始
		SPORT_STATUS_PAUSE,			//暂停
		SPORT_STATUS_CONTINUE, 		//继续
		SPORT_STATUS_STOP_FORCE, 	//强制停止
		SPORT_STATUS_SYNC, 			//运动数据同步请求
	}SPORT_STATUS_TYPE;

### 运动数据

`DATA_TYPE_REAL_SPORT` 和 `DATA_TYPE_HISTORY_SPORT`
	
	{
		"remainItemCount": 	//总共还有多少条数据
		"curItemCount":		//当前数据条目数量
		"sportInfos":	 {
			startSecs: 		//距离1970的秒钟值
			walkSteps:		//运动的绝对步数	
			walkDistance:	//运动的绝对距离
			walkCalories:	//运动的卡路里
			walkDuration:	//持续的时间，单位秒
		}
	}
	

### 表盘

> 检查表盘传输是否支持高速通道
	
	1. 发送指令 CE_SyncWatchFaceStartCmd
	2. 监听 DATA_TYPE_WATCH_FACE_START 是否有回调,有则表示支持高速传输,否则不支持在指令发送完成回调中处理下一步任务

> CE_SyncCustomFaceCmd 同步表盘图片
	
	初始化方法:
	- (instancetype)initWithImage:(UIImage *)image 
							width:(CGFloat)width 
						   height:(CGFloat)height 
						imageType:(NSInteger)imageType 
						textColor:(UIColor *)textColor 
					 timePosition:(NSInteger)timePosition 
					timeAboveType:(NSInteger)timeAboveType 
					timeBelowType:(NSInteger)timeBelowType 
				   imageColorType:(NSInteger)imageColorType;
	
	image: 				//要传输的图片(需裁剪到表盘大小)
	width:  			//表盘宽度
	height: 			//表盘高度
	imageType:			//图片类型:0.不改变图片 1：默认的系统背景图片 2：自定义背景图片
	textColor:			//文本颜色
	timePosition:		//时间标签位置: 0：时间标签在上部，1：时间标签在下部
	timeAboveType:		//时间标签上方显示的元素 0：关闭，1：日期，2：睡眠时间，3：心率值，4：步数
	timeBelowType:		//时间标签下方显示的元素 类型同timeAboveType
	imageColorType:		//图像的颜色类型 0: RGB565, 1: RGB888
	isSupportAccelerate://是否支持加速传输, 默认为NO, 使用指令 CE_SyncWatchFaceStartCmd 检查设备是否支持加速
	syncProgress:		//图片传输进度

>**YD_SyncFaceIndexCmd** 选择表盘

	index: 表盘索引

>**CE_SyncPhotoDialCmd** 相册表盘(目前仅支持3张表盘图片)

	参数列表
	timeX:					//时间标签x坐标
	timeY:					//时间标签y坐标
	timeUp:					//时间标签上方显示的元素 0：关闭，1：日期，2：睡眠时间，3：心率值，4：步数
	timeDown:				//时间标签下方显示的元素 类型同timeUp
	model:					//图片切换模式 0: 点击屏幕切换 1: 自动切换
	timeInterval:			//图片切换间隔时间, model=1时有效
	imgs:					//要传输到表盘图片(大小需裁剪成表盘大小)
	imgNum:					//表盘数量
	width:					//表盘宽度
	height:					//表盘高度
	color:					//文本颜色
	isSupportAccelerate:	//是否支持加速传输, 默认为NO, 使用指令 CE_SyncWatchFaceStartCmd 检查设备是否支持加速
	syncProgress:			//图片传输进度
	
	方法:
	- (void)prepare; 		//初始化指令后,需调用此方法做准备工作,再开始发送指令

### APP功能控制

`DATA_TYPE_FUNCTION_CONTRO` 参数说明如下
	
	showBP:					//是否支持血压功能
	showO2:					//是否支持血氧功能
	showECG:				//是否支持ECG功能
	weatherType:			//天气类型：0表示旧协议5种天气，1表示新协议14种天气
	hasHR24h:				//是否支持24小时连续心率检测
	hasMenstrualCycle:		//是否支持女性生理周期功能
	hasContacts:			//是否支持通讯录功能
	hasRealtimeWeather:		//是否支持实时天气功能
	hasEDR:					//是否拥有EDR设备
	supportOneConnect:		//是否支持一次连接通话蓝牙功能
	hasQrPush:				//是否支持二维码推送功能
	manualHr:				//是否支持手动心率测量功能
	hasPhotoAlbum:			//是否支持相册表盘功能
	startLogo:				//是否支持开关机logo功能
	hasAlipay:				//是否支持支付宝功能
	
### 女性生理期设置
	
>**CE_SyncMenstrualCycleCmd**
	
	menstrualCycleType:			//类型,详见MenstrualCycleType
	startTime:					//月经或孕期开始时间
	duration:					//月经持续天数
	period:						//月经周期
	onOff:						//提醒总开关，0:关，1:开
	reminderMintue:				//提醒时间 分
	reminderHour:				//提醒时间 时
	menstrualNoticeAdvance:		//月经前一天提醒，0：关，1：开
	ovulationNoticeAdvance:		//排卵开始前一天提醒,0：关，1：开
	ovulationPeakNoticeAdvance:	//排卵日前一天提醒，0：关，1：开
	ovulationEndNoticeAdvance:	//排卵结束前一天提醒，0：关，1：开
	
	typedef NS_ENUM(uint8_t, MenstrualCycleType) {
		MenstrualCycleTypeNone = 0,		//未知
		MenstrualCycleTypeNonPregnancy,	//非孕期
		MenstrualCycleTypePregnancy 	//孕期
	};

### 硬件信息

硬件信息`DATA_TYPE_HARDWARE_INFO`

	width:	//手表宽度
	height:	//手表高度
	rgb:	//0: RGB_565, 1: RGB_888
	ota_pack_size:	//固件上报的 OTA 分包大小，单位字节
	device_type:	//0：戒指，1：手链，2：手表

音频蓝牙信息`DATA_TYPE_BTEDR_ADDR`
	
	name: //音频蓝牙名称

### 天气

实时天气同步`CE_WeatherCurrCmd`
	
	cond_code:	//天气图标
	tmp:		//温度
	wind_sc:	//风力
	hum:		//湿度

三天天气同步`CE_SyncWeatherCmd`

	time:						//第一天天气时间
	todyWeather:				//第一天天气,详见CE_WeatherItem
	tomorrowWeather:			//第二天天气,详见CE_WeatherItem
	dayAfterTomorrowWeather:	//第三天天气,详见CE_WeatherItem

单独一天天气`CE_WeatherItem`
	
	weather://旧协议类型:0. sunny, 1. cloudy, 2. partly_cloudy, 3. rain, 4. snow.
			//新协议类型: 10.晴，11.多云，12.阴天，13.阵雨，14.雷阵雨，15.小雨，16.中雨，17.大雨，18. 雨夹雪，19.小雪，20.中雪，21.大雪，22.雾霾，23.风沙
			//协议类型见 DATA_TYPE_FUNCTION_CONTRO
	low_temperature:	//当天的最低温度值。 数值单位为摄氏度.e
	high_temperature:	//当天的最高温度值。 数值单位为摄氏度。
	PM:					//空气质量值。 可以忽略这个值
	
### 推送二维码 
> **CE_SyncQRCmd**

	添加二维码方法
	+ (void)sendQrWithName:(NSString *)name
               	   content:(NSString *)content
                 	 qrIdx:(NSInteger)qrIdx
                    qrType:(QR_TYPE)qrType
                  complete:(CECmdErrorBlock)complete;
    name:		//二维码名字最大20个字节
    content:	//二维码内容
    qrIdx:		//二维码index
    qrType:		//二维码类型,详见QR_TYPE
    complete:	//完成回调
    
    删除二维码方法
    + (void)removeQrWithIdx:(NSInteger)idx;  
    idx: 		//二维码索引
    
    一次性清空所有二维码方法
    + (void)clearQr;
    
### 开关机自定义logo

> **CE_SyncOnoffScreenCmd**

	添加logo图片
	type:					//类型:0:添加 1:删除
	image:					//图片对象,需裁剪成表盘大小
	power_flag:				//0:开机logo 1: 关机logo
	width:					//图片宽度
	height:					//图片高度
	isSupportAccelerate:	//高速传输,详见CE_SyncWatchFaceStartCmd,默认YES
	
	- (void)prepare;		//传输指令前,调用该方法

	删除logo图片
	type: 		//类型:0:添加 1:删除
	power_flag:	//0:开机logo 1:关机logo
	
	
### 设备信息

`DATA_TYPE_DEVINFO`

	customer_id:	//客户 ID
	picture_id:		//图片版本号
	font_id:		//字库版本号
	code_id:		//代码版本号
	hardware_id:	//硬件版本号
	ID:				//与 customer_id 相同
	macAddr:		//mac地址
	version:		//软件版本号

### 电池电量
`DATA_TYPE_BATTERY_INFO`

	battery_capacity: //电量大小0到100
	
### IOS的App退出

指令`CE_AppExitCmd`

	+ (void)send; //app推出直接调用即可

### app设置sensor数据的发送开启状态
	
指令`CE_SensorCmd`

	onoff: //设置数据开关的状态，0：关闭，1：打开
	
	直接调用
	+ (void)open;	//打开
	+ (void)close;	//关闭

### 混合数据类型参数信息

`CE_SyncHybridCmd`
	
	infoItems: //可组合数据包, 
	//用户信息,详见CE_SyncUserInfoCmd
	//语言设置,详见YD_SyncLanguageCmd
	//时间同步,详见CE_SyncTimeCmd
	//天气信息,详见天气模块
	//闹钟信息,详见闹钟模块
	//目标值,详见CE_SyncGoalCmd

### 发现手环
`YD_SyncFindDevCmd`

	onOff: //0: 关闭, 1: 开启
	
### 同步目标值
指令`CE_SyncGoalCmd`
	
	step:		//步数目标
	distance:	//距离目标, 单位:  米
	calories:	//卡路里目标, 单位:  卡路里
	sleep:		//睡眠目标, 单位:  分钟
	sportTime:	//运动时长, 单位：分钟

### 拍照
	CE_SendPhotoCmd
	onOff: //0: 关闭, 1: 开启

### 久坐提醒
	
	数据类型 DATA_TYPE_SITTING_REMIND
	主动获取 CE_RequestLongSitCmd
	
	

## 新增蓝牙命令

### 连接、发指令和收数据

在 iPhone 真机上打开 Demo，连接并配对设备。进入设备功能页，在「清空计数器」下方找到各条指令。读写后在「响应数据」查看结果。指令和上报是否可用取决于设备型号和固件版本。

把下面的方法加到已接入 SDK 的控制器。导入 <BluetoothLibrary/BluetoothLibrary.h>。页面开始接收数据时调用 observeNewCommandData，离开页面时调用 stopObservingNewCommandData。对照表中的“—”表示该方向没有对应字段。通知字段从 `notification.userInfo[@"Data"]` 读取。下文的 `sendNewCommand:` 是示例封装，内部调用 SDK 的 `sendCmdToDevice:complete:`。177 和 183 可能在页面打开前主动上报，请像 Demo 的 DataReceiver 一样，在 App 启动时就注册通知，并在连接期间保持监听。每条保存请求只由一个接收者处理。

```objc
- (void)sendNewCommand:(CE_Cmd *)cmd {
    CEProductK6 *device = [CEProductK6 shareInstance];
    if (device.status != ProductStatus_completed) {
        NSLog(@"Device is not ready");
        return;
    }
    [device sendCmdToDevice:cmd complete:^(NSError *error) {
        if (error) {
            NSLog(@"Command failed: %@", error.localizedDescription);
            return;
        }
        NSLog(@"Command acknowledged");
    }];
}
```

```objc
- (void)observeNewCommandData {
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self
               selector:@selector(receiveNewCommandData:)
                   name:CEProductK6ReceiveDataNoticeKey
                 object:nil];
}

- (void)stopObservingNewCommandData {
    [[NSNotificationCenter defaultCenter] removeObserver:self
        name:CEProductK6ReceiveDataNoticeKey object:nil];
}

- (void)receiveNewCommandData:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    id type = info[@"DataType"];
    id data = info[@"Data"];
    NSLog(@"DataType = %@, Data = %@", type, data);
}
```

complete 的 NSError 为 nil 时，表示设备已确认指令。读取结果和设备主动上报走 CEProductK6ReceiveDataNoticeKey。先看 userInfo 的 DataType，再按指令说明读取 Data。设置成功后如需核对设备的实际值，请按各节说明处理上报或发起读回。

### 主动读取设备睡眠记录

**SDK 接口**　`CE_RequestSleepCmd` (6 / 0x06)

**用途**　用户打开睡眠页或手动刷新时，向设备请求已记录的睡眠数据。命令类型为 DATA_TYPE_SLEEP（6 / 0x06）。

**参数**　直接创建 CE_RequestSleepCmd，无需传日期、起止时间或分页参数。

**调用示例**

```objc
- (void)readSleepRecords {
    [self sendNewCommand:[CE_RequestSleepCmd new]];
}

- (void)handleSleepResponse:(NSDictionary *)info {
    if ([info[@"DataType"] integerValue] != DATA_TYPE_SLEEP) return;
    id groups = info[@"Data"];
    if (![groups isKindOfClass:NSArray.class]) return;
    for (NSDictionary *group in groups) {
        for (NSDictionary *segment in group[@"sleepInfos"]) {
            NSLog(@"Sleep segment %@, stage %@",
                  segment[@"SleepStartTime"], segment[@"SleepType"]);
        }
    }
}
```

**结果怎么看**　收到 DATA_TYPE_SLEEP 通知后，从 userInfo 的 Data 读取数组。数组中的每一组包含 remainItemCount、curItemCount 和 sleepInfos。前两个字段是设备上报的记录计数，curItemCount 为当批组数。

遍历每一组的 sleepInfos。每段的 SleepStartTime 是该段开始时间，SleepType 是设备上报的睡眠阶段编号。按实际收到的批次合并记录。

示例的 handleSleepResponse: 接收数据通知的 userInfo。complete 回调成功后，继续等待通知再更新睡眠页面。

**Demo 操作**　点「Read Sleep」（读取睡眠），在响应数据中找到 DataType 6，展开 Data 数组里的 sleepInfos。

### 在 App 回到前台时通知设备同步睡眠

**SDK 接口**　`CE_RequestSleepAppOpenCmd` (165 / 0xA5)

**用途**　当业务需要在 App 真正回到前台时触发睡眠同步，用 DATA_TYPE_APP_OPENING（165 / 0xA5）通知已连接的设备。这个动作可能中断设备正在记录的睡眠。

**参数**　直接创建 CE_RequestSleepAppOpenCmd，无需业务参数。

在实际的前台生命周期回调中调用示例方法，前提是设备已完成配对。后台自动重连时只恢复连接。页面上的手动读取使用 CE_RequestSleepCmd。

**调用示例**

```objc
- (void)notifyDeviceOfForegroundEntry {
    [self sendNewCommand:[CE_RequestSleepAppOpenCmd new]];
}
```

**结果怎么看**　查看 complete 的发送结果。设备如上报了睡眠记录，按 DATA_TYPE_SLEEP（6 / 0x06）通知处理，取 Data 里的 sleepInfos。

**Demo 操作**　在 App 的前台生命周期回调里测试此命令。Demo 的「读取睡眠」使用 CE_RequestSleepCmd。

### 读取新版闹钟列表

**SDK 接口**　`CE_RequestNewAlarmInfoCmd` (166 / 0xA6)

**用途**　进入新版闹钟管理界面时读取设备的闹钟记录（DATA_TYPE_NEW_ALARM_DATA，166 / 0xA6），定位要修改的槽位并显示当前设置。

**参数**　直接创建 CE_RequestNewAlarmInfoCmd。此命令无需传槽位，设备逐条返回记录。

**调用示例**

```objc
- (void)readNewAlarms {
    [self sendNewCommand:[CE_RequestNewAlarmInfoCmd new]];
}

- (void)handleNewAlarmRecord:(NSDictionary *)info {
    if ([info[@"DataType"] integerValue] !=
        DATA_TYPE_NEW_ALARM_DATA) return;
    id data = info[@"Data"];
    if (![data isKindOfClass:NSDictionary.class]) return;
    id alarm = data[@"new_alarm_info"];
    if (![alarm isKindOfClass:NSDictionary.class]) return;
    NSLog(@"Slot %@, hour %@, minute %@, status %@",
          alarm[@"idx"], alarm[@"hour"], alarm[@"min"], alarm[@"status"]);
}
```

**结果怎么看**　每条 DATA_TYPE_NEW_ALARM_DATA 通知的 Data.new_alarm_info 是一条记录。Data.new_alarm_infos 也是该条记录组成的单元素数组。

按 idx 更新对应槽位。hour 和 min 是时间，status 为 0 删除、1 关闭、2 开启。其余字段为 type、week_repeat、reminder_count、reminder_interval、reminder_dur 和 label_name。

将数据通知的 userInfo 传给示例中的 handleNewAlarmRecord:。收到一条时更新一个槽位。

**Demo 操作**　点「Read New Alarms」（读取新版闹钟），逐条查看 DataType 166 下的 new_alarm_info。

### 新增、修改或删除一个新版闹钟槽位

**SDK 接口**　`CE_SyncNewAlarmCmd` (166 / 0xA6)

**用途**　写入一个指定槽位的完整闹钟配置（DATA_TYPE_NEW_ALARM_DATA，166 / 0xA6）。新增和修改使用相同写法，区别是选用空槽位还是已有槽位。

**参数**　idx 为 1–16。type 为保留字段，示例传 0。status 传 2 启用、1 关闭、0 删除。

hour 为 0–23，min 为 0–59。weekRepeat 传 0x7F 表示单次，重复时设置最高位 0x80，低七位从周日到周六。例如周一至周五重复为 0xBE。

reminderCount 可传 0、1、3、5、7、9。reminderInterval 以分钟计，范围 0–30。reminderDur 以秒计，范围 0–60。labelName 最多 30 个 UTF-8 字节。

每次只把一个 CE_NewAlarmItem 放进 alarmItems。SDK 只编码数组第一项，多条闹钟要逐条发送。示例 status 传 2 写入单次 08:00 闹钟，传 0 删除该槽位。

**调用示例**

```objc
- (void)writeNewAlarmSlot:(NSInteger)slot status:(NSInteger)status {
    if (slot < 1 || slot > 16 || status < 0 || status > 2) return;
    CE_NewAlarmItem *item = [[CE_NewAlarmItem alloc]
        initWithIdx:slot type:0 status:status weekRepeat:0x7F
        hour:8 min:0 reminderCount:0 reminderInterval:0 reminderDur:0
        labelName:@"Morning"];
    CE_SyncNewAlarmCmd *cmd = [[CE_SyncNewAlarmCmd alloc]
        initWithItems:@[item]];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先查看 complete 的应答结果。需要核对设备上保存的设置时，再发 CE_RequestNewAlarmInfoCmd，按 idx 检查新返回的记录。

**Demo 操作**　点「Set New Alarm」（设置新版闹钟），输入槽位，确认后写入一条关闭状态的单次 08:00 闹钟，名称为 Demo。

<a id="fields-166"></a>

**166 参数对照**　用 CE_RequestNewAlarmInfoCmd 查询。每条 166 通知只含一个槽位，按 idx 匹配写入的 CE_NewAlarmItem。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `idx` | `new_alarm_info.idx` | 按槽位 1–16 匹配。 |
| `type` | `new_alarm_info.type` | 保留字段，传 0。 |
| `status` | `new_alarm_info.status` | 0 删除，1 关闭，2 开启。Demo 写入 1。 |
| `weekRepeat` | `new_alarm_info.week_repeat` | 0x7F 表示单次。 |
| `hour` | `new_alarm_info.hour` | 08:00 的小时为 8。 |
| `min` | `new_alarm_info.min` | 08:00 的分钟为 0。 |
| `reminderCount` | `new_alarm_info.reminder_count` | 提醒次数，示例传 0。 |
| `reminderInterval` | `new_alarm_info.reminder_interval` | 间隔，单位为分钟。 |
| `reminderDur` | `new_alarm_info.reminder_dur` | 时长，单位为秒。 |
| `labelName` | `new_alarm_info.label_name` | 代码示例为 Morning，Demo 写入 Demo。 |

### 读取新版闹钟全局配置

**SDK 接口**　`CE_RequestNewAlarmSettingCmd` (169 / 0xA9)

**用途**　进入闹钟设置页时，通过 DATA_TYPE_NEW_ALARM_SETTING（169 / 0xA9）读取手势动作、来电提醒和闹钟提醒的当前设置。这些选项作用于全局。

**参数**　直接创建 CE_RequestNewAlarmSettingCmd，不传闹钟槽位或其他参数。

**调用示例**

```objc
- (void)readAlarmSettings {
    [self sendNewCommand:[CE_RequestNewAlarmSettingCmd new]];
}

- (void)handleAlarmSettings:(NSDictionary *)info {
    if ([info[@"DataType"] integerValue] !=
        DATA_TYPE_NEW_ALARM_SETTING) return;
    id data = info[@"Data"];
    if (![data isKindOfClass:NSDictionary.class]) return;
    id options = data[@"new_alarm_setting"];
    if (![options isKindOfClass:NSDictionary.class]) return;
    NSLog(@"Gesture %@, action %@, call %@, alarm %@",
          options[@"gesture_support"], options[@"action"],
          options[@"call"], options[@"alarm"]);
}
```

**结果怎么看**　从 DATA_TYPE_NEW_ALARM_SETTING 通知的 Data.new_alarm_setting 取 gesture_support、action、call 和 alarm。

gesture_support、call 和 alarm 为 0 关闭、1 开启。action 为 0 稍后提醒、1 停止响铃。修改其中一项前先读取这些现值。

将数据通知的 userInfo 传给示例中的 handleAlarmSettings:，收到配置后再更新界面。

**Demo 操作**　点「Read Alarm Settings」（读取闹钟配置），在响应数据中查看 DataType 169 的 new_alarm_setting。

### 设置新版闹钟全局配置

**SDK 接口**　`CE_NewAlarmSettingCmd` (169 / 0xA9)

**用途**　用 DATA_TYPE_NEW_ALARM_SETTING（169 / 0xA9）写入全局手势、手势触发后的动作、来电提醒和闹钟提醒。

**参数**　gestureSupport、call 和 alarm 分别控制手势、来电提醒和闹钟提醒。传 YES 开启，NO 关闭。

action 传 CE_NewAlarmGestureActionReminderLater（0）表示稍后提醒，传 CE_NewAlarmGestureActionReminderTerminal（1）表示停止响铃。

一次写入四项配置。只修改一项时，先读取现值，并将其他项连同新值一起发送。

**调用示例**

```objc
- (void)setExampleAlarmSettings {
    CE_NewAlarmSettingCmd *cmd = [[CE_NewAlarmSettingCmd alloc]
        initWithGestureSupport:YES
        action:CE_NewAlarmGestureActionReminderLater
        call:YES alarm:YES];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先检查 complete。需要确认保存值时，发送 CE_RequestNewAlarmSettingCmd，从 169 通知的 Data.new_alarm_setting 核对。

**Demo 操作**　点「Set Alarm Settings」（设置闹钟配置）并确认。Demo 开启手势、来电和闹钟提醒，手势动作设为稍后提醒。

<a id="fields-169"></a>

**169 参数对照**　用 CE_RequestNewAlarmSettingCmd 查询，在 169 通知中核对四项设置。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `gestureSupport` | `new_alarm_setting.gesture_support` | 手势开启，YES 对应 1。 |
| `action` | `new_alarm_setting.action` | 0 稍后提醒，1 停止。 |
| `call` | `new_alarm_setting.call` | 来电提醒开启，返回 1。 |
| `alarm` | `new_alarm_setting.alarm` | 闹钟提醒开启，返回 1。 |

### 对正在响铃的新版闹钟执行稍后提醒或停止

**SDK 接口**　`CE_NewAlarmCommandCmd` (168 / 0xA8)

**用途**　响铃时，允许用户对该次响铃选择稍后提醒或停止。发送类型为 DATA_TYPE_NEW_ALARM_COMMAND（168 / 0xA8）。

**参数**　idx 取自 DATA_TYPE_NEW_ALARM_REMINDER（167 / 0xA7）通知的 Data.new_alarm_reminder.idx，必须为 1–16。

action 为 0 稍后提醒、1 停止响铃。收到 167 时记录该次响铃和槽位，等用户选择后再发命令。示例从上报的 userInfo 中提取槽位。

**调用示例**

```objc
- (void)handleRingingAlarm:(NSDictionary *)info snooze:(BOOL)snooze {
    if ([info[@"DataType"] integerValue] !=
        DATA_TYPE_NEW_ALARM_REMINDER) return;
    id data = info[@"Data"];
    if (![data isKindOfClass:NSDictionary.class]) return;
    id ringing = data[@"new_alarm_reminder"];
    if (![ringing isKindOfClass:NSDictionary.class]) return;
    id idx = ringing[@"idx"];
    if (![idx isKindOfClass:NSNumber.class]) return;
    NSInteger slot = [idx integerValue];
    if (slot < 1 || slot > 16) return;
    CE_NewAlarmCommandCmd *cmd = [[CE_NewAlarmCommandCmd alloc]
        initWithIdx:slot action:(snooze ? 0 : 1)];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　在 complete 中查看设备是否应答，再通过设备实际响铃表现核验。167 是响铃事件，168 是 App 发送的控制命令。

**Demo 操作**　闹钟响铃后，在响应数据里找到 167 的槽位。点「Control Ringing Alarm」（控制响铃），输入该槽位并选择「Snooze」或「Stop」。

<a id="fields-168"></a>

**168 响铃控制参数**　先接收 167 响铃通知，再发送 168。通过 complete 查看应答，168 不返回配置。

| 指令入参 | 取值来源 | 处理方式 |
| --- | --- | --- |
| `idx` | `new_alarm_reminder.idx` | 从 167 取当前响铃槽位，原样传给 168。 |
| `action` | — | 0 稍后提醒，1 停止。 |

### 读取设备上的服药提醒

**SDK 接口**　`CE_RequestDrugUseAlarmInfoCmd` (164 / 0xA4)

**用途**　打开提醒设置页或保存后核对时，读取设备已经保存的开关、日期和提醒时刻。

**参数**　无业务参数。先订阅数据通知，再发送请求。

**调用示例**

```objc
- (void)readMedicationReminder {
    CE_RequestDrugUseAlarmInfoCmd *cmd =
        [CE_RequestDrugUseAlarmInfoCmd new];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　监听 DATA_TYPE_DRUG_USE_ALARM（164 / 0xA4）。Data.onoff 为开关，0 关闭、1 开启。Data.startTimestamp 是开始日期 UTC 零点的 Unix 秒数，Data.numOfDays 是持续天数。

Data.clockNum 是时刻条数。遍历 Data.clocks，每项的 hour 和 min 是时、分，例如 9 和 0 显示为 09:00。收到数据后再更新设置页。

SDK 遇到过短的提醒数据时会返回零值和空的 clocks。只有零值时，结合实际设备配置复核，避免覆盖用户保存在 App 中的计划。

**Demo 操作**　选择「读取服药提醒」，在「响应数据」中查看 164 的接收记录。

### 设置设备上的服药提醒

**SDK 接口**　`YD_SyncDrugUseAlarmCmd` (164 / 0xA4)

**用途**　把开关、开始日期、持续天数和每天的提醒时刻作为一份完整配置写入设备。示例从今天（UTC 日期）开始，持续一天，在 09:00 和 18:00 提醒。

**参数**　onoff 为 0 关闭、1 开启。startTimestamp 传所选日历日期在 UTC 时区 00:00:00 对应的 Unix 秒数，类型为 uint32_t。

numOfDays 传持续天数。字段占一个字节，选择目标固件支持的天数。

timeStrings 最多传 5 个 HH:mm 字符串，小时 00–23，分钟 00–59。提交前校验输入，并传完整的时刻列表。

**调用示例**

```objc
- (void)writeMedicationReminder {
    NSCalendar *calendar =
        [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    calendar.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
    NSDate *start = [calendar startOfDayForDate:[NSDate date]];
    uint32_t startTimestamp = (uint32_t)start.timeIntervalSince1970;
    YD_SyncDrugUseAlarmCmd *cmd = [[YD_SyncDrugUseAlarmCmd alloc]
        initWithOnoff:1 startTimestamp:startTimestamp
        numOfDays:1 timeStrings:@[@"09:00", @"18:00"]];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先看 complete 的 NSError。需要核对设备保存的计划时，成功后发送 CE_RequestDrugUseAlarmInfoCmd，再从 DATA_TYPE_DRUG_USE_ALARM（164 / 0xA4）的 Data 遍历 clocks 并核对开关和日期。

**Demo 操作**　选择「设置服药提醒」，核对弹窗内容，再点「应用示例设置」。它会替换设备原有的服药提醒配置。

<a id="fields-164"></a>

**164 参数对照**　用 CE_RequestDrugUseAlarmInfoCmd 查询。164 通知把每个时刻拆成小时和分钟。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `onoff` | `onoff` | 1 开启，0 关闭。 |
| `startTimestamp` | `startTimestamp` | 开始日期 UTC 零点的 Unix 秒数。 |
| `numOfDays` | `numOfDays` | 示例为 1 天。 |
| `timeStrings` | `clockNum` | 传两个时刻，返回 2。 |
| `timeStrings[i]` | `clocks[i].hour` | 09:00 和 18:00 分别返回 9 和 18。 |
| `timeStrings[i]` | `clocks[i].min` | 两个时刻均返回 0。 |

### 读取设备上的祈祷提醒

**SDK 接口**　`YD_RequestMuslimPrayerAlarmCmd` (172 / 0xAC)

**用途**　在设置页显示设备已保存的祈祷提醒开关、时间段、提醒间隔和重复日期。

**参数**　无业务参数。先订阅数据通知，再发送请求。

**调用示例**

```objc
- (void)readPrayerReminder {
    YD_RequestMuslimPrayerAlarmCmd *cmd =
        [YD_RequestMuslimPrayerAlarmCmd new];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　监听 DATA_TYPE_MUSLIM_PRAYER_ALARM（172 / 0xAC）。读取 Data.isOpen（0 关、1 开），用 startHour、startMin、endHour、endMin 组成起止时刻。

Data.interval 的 0、1、2、3 分别表示 30 分钟、1 小时、2 小时和 3 小时。Data.weekRepeat 的位 0–6 为周日至周六，例如 0x7F 表示每天。

收到 172 且字段齐全时再刷新配置。祈祷提醒触发事件使用 173，事件的配置字段可能不完整。

**Demo 操作**　选择「读取祈祷提醒」，在「响应数据」中查看 172 的接收记录。

### 设置设备上的祈祷提醒

**SDK 接口**　`YD_SyncMuslimPrayerAlarmCmd` (172 / 0xAC)

**用途**　设置每天在哪个时间段、按什么间隔、每周哪几天启用祈祷提醒。示例为每天 10:00–12:00，每隔 1 小时提醒。

**参数**　onoff 为 0 关闭、1 开启。用 startHour、startMinute、endHour、endMinute 传起止时刻，使用 24 小时制。

intervalLevel 的 0、1、2、3 分别为 30 分钟、1 小时、2 小时和 3 小时。

weekRepeat 的位 0–6 为周日至周六。每天传 0x7F，周一至周五传 0x3E。修改单个字段时，一并传入需要保留的其他配置。

**调用示例**

```objc
- (void)writePrayerReminder {
    YD_SyncMuslimPrayerAlarmCmd *cmd = [[YD_SyncMuslimPrayerAlarmCmd alloc]
        initWithOnoff:1 startHour:10 startMinute:0 endHour:12 endMinute:0
        intervalLevel:1 weekRepeat:0x7F];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先查看 complete。成功后可用 YD_RequestMuslimPrayerAlarmCmd 读回，比较 DATA_TYPE_MUSLIM_PRAYER_ALARM（172 / 0xAC）中的 isOpen、起止时刻、interval 和 weekRepeat。

**Demo 操作**　选择「设置祈祷提醒」，核对弹窗后点「应用示例设置」。它会替换设备原有的祈祷提醒配置。

<a id="fields-172"></a>

**172 参数对照**　用 YD_RequestMuslimPrayerAlarmCmd 查询。用 172 核对完整配置，173 只表示提醒已触发。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `onoff` | `isOpen` | 1 开启，0 关闭。 |
| `startHour` | `startHour` | 10:00 的小时为 10。 |
| `startMinute` | `startMin` | 10:00 的分钟为 0。 |
| `endHour` | `endHour` | 12:00 的小时为 12。 |
| `endMinute` | `endMin` | 12:00 的分钟为 0。 |
| `intervalLevel` | `interval` | 返回档位 1，表示每小时提醒。 |
| `weekRepeat` | `weekRepeat` | 0x7F 表示每天。 |

### 设置夜间模式和生效时间

**SDK 接口**　`CE_SyncNightModeCmd` (160 / 0xA0)

**用途**　启用或停用设备的夜间模式，同时写入它的生效时段。示例采用 Demo 的 22:00–次日 07:00。

**参数**　onoff 为 0 停用、1 启用。起止小时和分钟分别传 startHour、startMintue、endHour、endMinute。

按 24 小时制填起止时间，分钟传 0–59。初始化方法里的 startMintue 保留 SDK 的原拼写。

**调用示例**

```objc
- (void)enableNightMode {
    CE_SyncNightModeCmd *cmd = [[CE_SyncNightModeCmd alloc]
        initWithOnoff:1 startHour:22 startMintue:0 endHour:7 endMinute:0];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　用 complete 查看命令应答。如果设备上报 DATA_TYPE_NIGHT_MODE（160 / 0xA0），检查 Data.isOpen 和 startHour、startMin、endHour、endMin。按示例写入时，上报值应为启用并对应 22:00–07:00。

**Demo 操作**　选择「设置夜间模式」，在 22:00–07:00 的弹窗中选择「启用」或「停用」。

<a id="fields-160"></a>

**160 参数对照**　通过 complete 查看应答。若设备上报 160，可核对夜间模式时段。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `onoff` | `isOpen` | 1 开启，0 关闭。 |
| `startHour` | `startHour` | 22:00 的小时为 22。 |
| `startMintue` | `startMin` | 按 SDK 原拼写传入，示例为 0。 |
| `endHour` | `endHour` | 次日 07:00 的小时为 7。 |
| `endMinute` | `endMin` | 07:00 的分钟为 0。 |

### 设置设备屏幕亮度

**SDK 接口**　`CE_SyncScreenBrightnessCmd` (161 / 0xA1)

**用途**　把有屏幕的设备设为高、中、低三个亮度档位之一。示例选择中档。

**参数**　lightLevel 传对应的档位值，1 高、2 中、3 低。

**调用示例**

```objc
- (void)setMediumScreenBrightness {
    CE_SyncScreenBrightnessCmd *cmd = [CE_SyncScreenBrightnessCmd new];
    cmd.lightLevel = 2;
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先用 complete 查看命令应答。如果设备上报 DATA_TYPE_SCREEN_BRIGHTNESS（161 / 0xA1），从 Data.data 读档位。示例设为中档，上报值应为 2。

**Demo 操作**　选择「设置屏幕亮度」，点「高」「中」或「低」。

<a id="fields-161"></a>

**161 参数对照**　通过 complete 查看应答。若设备上报 161，从 Data.data 读取亮度档位。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `lightLevel` | `data` | 设置中档 2，返回 2。 |

### 切换设备触控模式

**SDK 接口**　`CE_TouchControlCmd` (59 / 0x3B)

**用途**　让支持触控的设备切换到指定操作场景。示例选择音乐模式。

**参数**　type 使用 TouchControl_type。Touch_CTRL_TYPE_NONE 为关闭（0），Touch_CTRL_TYPE_TIKTOK 为短视频（1），Touch_CTRL_TYPE_MUSIC 为音乐（2）。

Touch_CTRL_TYPE_READER 为阅读（3），Touch_CTRL_TYPE_PHOTO 为拍照（4），Touch_CTRL_TYPE_TELEPHONE 为电话（5）。

**调用示例**

```objc
- (void)setMusicTouchControl {
    CE_TouchControlCmd *cmd = [CE_TouchControlCmd new];
    cmd.type = Touch_CTRL_TYPE_MUSIC;
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　先用 complete 查看命令应答。如果设备上报 DATA_TYPE_TOUCH_CONTROL（59 / 0x3B），从 Data.data 读取模式值。音乐模式对应 2。

**Demo 操作**　选择「设置触控模式」，例如点「音乐」。

<a id="fields-59"></a>

**59 参数对照**　通过 complete 查看应答。若设备上报 59，从 Data.data 读取触控模式。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `type` | `data` | Touch_CTRL_TYPE_MUSIC 对应 2。 |

### 设置首次连接振动或低电量振动

**SDK 接口**　`CE_SyncVibrateCmd` (170 / 0xAA)

**用途**　给设备发送首次连接振动开关或低电量提醒振动选项。示例开启首次连接振动。马达的强弱档位由 CE_SyncMotorVibrationStrengthCmd 设置。

**参数**　用 initWith: 传 onoff。0 关闭首次连接振动，1 开启首次连接振动，2 用于低电量提醒振动。

**调用示例**

```objc
- (void)enableConnectionVibration {
    CE_SyncVibrateCmd *cmd = [[CE_SyncVibrateCmd alloc] initWith:1];
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　从 complete 判断 DATA_TYPE_VIBRATE_CMD（170 / 0xAA）的命令应答。当前 SDK 为这项命令提供应答处理，实际振动需在支持此功能的设备上验证。

**Demo 操作**　选择「设置连接振动」，点「启用」「停用」或「低电量振动」。

<a id="fields-170"></a>

**170 振动控制参数**　通过 complete 查看 170 的应答。SDK 不提供对应的配置回读字段。

| 指令入参 | 取值来源 | 处理方式 |
| --- | --- | --- |
| `onoff` | — | 0 关闭首次连接振动，1 开启，2 用于低电量提醒。 |

### 设置马达振动强度

**SDK 接口**　`CE_SyncMotorVibrationStrengthCmd` (171 / 0xAB)

**用途**　把支持此功能的设备马达设为弱、中、强三档之一。示例选择中档。

**参数**　strengthLevel 为 1 弱、2 中、3 强。

**调用示例**

```objc
- (void)setMediumMotorVibration {
    CE_SyncMotorVibrationStrengthCmd *cmd =
        [CE_SyncMotorVibrationStrengthCmd new];
    cmd.strengthLevel = 2;
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　用 complete 查看命令应答。如果设备上报 DATA_TYPE_MOTOR_VIBRATION_STRENGTH（171 / 0xAB），从通知的 Data.data 读取实际档位。中档应上报 2。

**Demo 操作**　选择「设置振动等级」，例如点「中」。若固件上报档位，在「响应数据」中查看 171 的 Data.data。

<a id="fields-171"></a>

**171 参数对照**　通过 complete 查看应答。若设备上报 171，从 Data.data 读取马达档位。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `strengthLevel` | `data` | 设置中档 2，返回 2。 |

### 主动测量皮肤温度

**SDK 接口**　`CE_SyncBodyTempCmd` (46 / 0x2E)

**参数**　`onoff` 占 1 字节，1（0x01）开始，0（0x00）停止。

```objc
- (void)setManualSkinTemperatureEnabled:(BOOL)enabled {
    CE_SyncBodyTempCmd *cmd = [CE_SyncBodyTempCmd new];
    cmd.onoff = enabled ? 1 : 0;
    [self sendNewCommand:cmd];
}
```

**结果怎么看**　用 `complete` 查看命令应答。监听 `CEProductK6ReceiveDataNoticeKey`，筛选 `DataType` 46（0x2E）获取实时读数。

**Demo 操作**　在设备功能页开始皮肤温度测量，在「响应数据」查看 46 的上报，结束时停止测量。

<a id="fields-46"></a>

**46 参数对照**　通过 complete 查看启停应答。46 通知返回测量样本，不回传 onoff。

| 控制参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `onoff` | — | 1 开始，0 停止。 |
| — | `tempInfos[i].time` | 采样时间，单位为 Unix 秒。 |
| — | `tempInfos[i].tempNum` | 温度已换算为摄氏度，如 36.5。 |
| — | `curItemCount` | 当前包的样本数。 |
| — | `remainItemCount` | 设备上报的剩余条数。 |

### 设置振动参数

**SDK 接口**　`CE_SyncVibrationConfigCmd` (174 / 0xAE)

**用途**　分别设置计数振动和提醒振动，每次设置一类。同一类的场景共用一组参数。只需调整马达强弱时也可用 171。

| `vibrationType` | 使用场景 | 调节建议 |
| --- | --- | --- |
| `CEVibrationTypeCounter`（1）计数振动 | 有效触摸计数反馈，以及 178 设置的组合计数、自定义计数等提醒 | 选用轻柔、短促的振动，便于连续计数 |
| `CEVibrationTypeReminder`（2）提醒振动 | 175 久未计数提醒（30、60、90、120 分钟），以及 180 设置时间、181 控制开关的每日五次礼拜提醒 | 可提高强度并延长单次振动时长，便于察觉 |

**参数**　两类振动使用相同的取值范围。参数无效时初始化方法返回 `nil`。

| 参数 | 含义 | 取值 |
| --- | --- | --- |
| `strengthLevel` | 振动强度 | 1 弱、2 中、3 强 |
| `repeatCount` | 每次触发后振动几下 | 1–20 次 |
| `durationMs` | 每一下持续多久 | 150–10000 毫秒 |
| `pauseMs` | 两下之间停顿多久 | 0–1000 毫秒 |

**设置计数振动**　弱档，振动 1 下，持续 150 毫秒。

```objc
- (void)setCounterVibrationEffect {
    CE_SyncVibrationConfigCmd *cmd = [[CE_SyncVibrationConfigCmd alloc]
        initWithVibrationType:CEVibrationTypeCounter
        strengthLevel:1 repeatCount:1 durationMs:150 pauseMs:0];
    if (cmd) [self sendNewCommand:cmd];
}
```

**设置提醒振动**　强档，振动 5 下，每下持续 500 毫秒，间隔 400 毫秒。

```objc
- (void)setReminderVibrationEffect {
    CE_SyncVibrationConfigCmd *cmd = [[CE_SyncVibrationConfigCmd alloc]
        initWithVibrationType:CEVibrationTypeReminder
        strengthLevel:3 repeatCount:5 durationMs:500 pauseMs:400];
    if (cmd) [self sendNewCommand:cmd];
}
```

**兼容旧固件**　旧接口只设置强度、重复次数、振动时长和停顿时长，不区分振动类型。

```objc
- (void)setVibrationConfig {
    CE_SyncVibrationConfigCmd *cmd = [[CE_SyncVibrationConfigCmd alloc]
        initWithStrengthLevel:3 repeatCount:5 durationMs:500 pauseMs:400];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　用 `complete` 查看设置结果。需要核对设备保存的参数时，再发送 174 查询。

**Demo 操作**　点「设置振动参数」，选择「计数振动」或「提醒振动」，依次填写强度、重复次数、振动时长和停顿时长，点「应用」。预填值与上面的示例一致，可按需修改。

<a id="fields-174"></a>

**174 参数对照**　以下以提醒振动为例。设置后查询 174，核对同一类型的振动参数。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `vibrationType` | `vibrationType` | 1 计数，2 提醒。示例为 2。旧版共用配置没有此字段。 |
| `strengthLevel` | `strengthLevel` | 1 弱、2 中、3 强。示例为 3。 |
| `repeatCount` | `repeatCount` | 1–20 次。示例为 5 次。 |
| `durationMs` | `durationMs` | 每次振动 150–10000 毫秒。示例为 500。 |
| `pauseMs` | `pauseMs` | 两次之间停顿 0–1000 毫秒。示例为 400。 |

### 读取振动参数

**SDK 接口**　`CE_RequestVibrationConfigCmd` (174 / 0xAE)

**用途**　每次读取一组。核对设置时，请选择与设置时相同的振动类型。

**参数**　计数振动传 `CEVibrationTypeCounter`，提醒振动传 `CEVibrationTypeReminder`。无参调用 `[CE_RequestVibrationConfigCmd new]` 仅读取旧版共用配置。

**调用示例**

```objc
- (void)readCountingPattern {
    CE_RequestVibrationConfigCmd *cmd = [[CE_RequestVibrationConfigCmd alloc]
        initWithVibrationType:CEVibrationTypeCounter];
    if (cmd) [self sendNewCommand:cmd];
}

- (void)readReminderPattern {
    CE_RequestVibrationConfigCmd *cmd = [[CE_RequestVibrationConfigCmd alloc]
        initWithVibrationType:CEVibrationTypeReminder];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　`complete` 成功仅表示设备已受理查询。收到 174 通知后，先核对 `Data.vibrationType`（1 计数，2 提醒），再比对强度、次数和时长。字段和示例见下文「DataType 174 振动参数」。

**Demo 操作**　点「读取振动参数」（Read Vibration Configuration），选择「计数振动」或「提醒振动」，在「响应数据」核对结果。

### 设置周期振动提醒

**SDK 接口**　`CE_SyncPeriodicVibrationReminderCmd` (175 / 0xAF)

**用途**　设置久未计数提醒的时间间隔。提醒时使用 174 的提醒振动参数，与五次礼拜提醒共用。关闭提醒时，设备仍会保存本次传入的间隔。

**参数**　`isOpen` 传 `YES` 开启、`NO` 关闭。`intervalMinutes` 只接受 30、60、90 或 120 分钟，其他值会让初始化方法返回 `nil`。设备默认关闭，间隔 30 分钟。

**调用示例**

```objc
- (void)setPeriodicVibrationEnabled:(BOOL)enabled {
    CE_SyncPeriodicVibrationReminderCmd *cmd =
        [[CE_SyncPeriodicVibrationReminderCmd alloc]
            initWithIsOpen:enabled intervalMinutes:60];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　调用 `[self setPeriodicVibrationEnabled:YES]` 后读回 175，预期 `isOpen = 1`、`intervalMinutes = 60`。改传 `NO` 后，开关变为 0，间隔仍为 60 分钟。

**Demo 操作**　点「设置周期振动提醒」（Set Periodic Vibration Reminder），选择「开启（60 分钟）」或「关闭（保留 60 分钟）」。

<a id="fields-175"></a>

**175 参数对照**　设置成功后查询 175，在同一条通知中核对开关和间隔。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `isOpen` | `isOpen` | YES 读回 1，NO 读回 0。示例为 1。 |
| `intervalMinutes` | `intervalMinutes` | 30、60、90 或 120 分钟。示例为 60，关闭时仍保留。 |

### 读取周期振动提醒

**SDK 接口**　`CE_RequestPeriodicVibrationReminderCmd` (175 / 0xAF)

**用途**　查看周期提醒是否开启，以及设备保存的时间间隔。

**参数**　无需参数。

**调用示例**

```objc
- (void)readPeriodicVibrationReminder {
    [self sendNewCommand:[CE_RequestPeriodicVibrationReminderCmd new]];
}
```

**结果怎么看**　从 DataType 175 通知的 `Data.isOpen` 读取开关，从 `Data.intervalMinutes` 读取分钟数。解析见下文「DataType 175 周期振动提醒」。

**Demo 操作**　点「读取周期振动提醒」（Read Periodic Vibration Reminder），在「响应数据」查看 175。

### 读取当前计数（163）

**用途**　读取戒指屏幕上的当前值。当前值会因清零或显示回绕而变化，不能把每次上报的值都加进历史累计。

```objc
- (void)readCurrentCount {
    [self sendNewCommand:[CE_RequestCounterInfoCmd new]];
}
```

**Demo 操作**　点「计数器」（Counter）。收到 `DATA_TYPE_COUNTER` 通知后读取 `Data.counterNum`。举例来说，清零前计了 500 次，清零后又计了 200 次，当前值为 200，历史新增为 700。

### 用手机清零（163）

**用途**　用户确认清零后，调用一次 `CE_SyncClearCounterCmd`。请先保留重要计数。

```objc
- (void)clearCurrentCountAfterConfirmation {
    [self sendNewCommand:[[CE_SyncClearCounterCmd alloc] initWithOnoff:1]];
}
```

**Demo 操作**　点「清空计数器」（Clear Counter）。指令受理后，以后续 163 的当前值为准。模式 01 还需完成 177。超时先回查 163，避免重复清掉后续的计数。清零不删除已保存的 183 历史。

### 设置计数器重置模式

**SDK 接口**　`CE_SyncCounterResetModeCmd` (176 / 0xB0)

**用途**　决定谁能清零。出厂默认模式为 2，掉电保留。切换模式本身不会清零。

| 模式 | 戒指长按 5 秒 | 手机通过 163 清零 |
| --- | --- | --- |
| `01` 需要 App · `CECounterResetModeWithApp` | 需连接并开启通知，等待 177 保存成功 | 同样需要 177 保存成功 |
| `02` 无需 App · `CECounterResetModeWithoutApp` | 连接或离线都能清零 | 直接请求清零，无需 177 |
| `03` 仅手机清零 · `CECounterResetModeAppOnly` | 禁止长按清零，短按计数正常 | 直接请求清零，无需 177 |

**兼容旧固件**　可以直接设置模式 03，无需先同步 183。头文件中先接收 183 的提示用于兼容旧固件。设置后查询 176，读到 `Data.resetMode = 3` 即可确认。若旧固件不支持 03，请保留原模式。支持 183 的设备会保留离线历史，重新连接后补传。

**调用示例**　SDK 接受以上三种模式，其他参数返回 `nil`。

```objc
- (void)selectAppOnly {
    CE_SyncCounterResetModeCmd *cmd = [[CE_SyncCounterResetModeCmd alloc]
        initWithMode:CECounterResetModeAppOnly];
    if (cmd) [self sendNewCommand:cmd];
}
```

**Demo 操作**　为方便测试，连接后可直接打开「设置计数器重置模式」，选择「3 · 仅手机清零」，无需先同步 183。Demo 收到设置成功应答后自动回查。读到 `resetMode = 3` 即可确认设备已接受，无需清零。

<a id="fields-176"></a>

**176 参数对照**　查询 176。设置时传 mode，收到通知后读 resetMode。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `mode` | `resetMode` | 传 3（仅手机清零），读回 resetMode = 3。 |

### 读取计数器重置模式

**SDK 接口**　`CE_RequestCounterResetModeCmd` (176 / 0xB0)

**用途**　查询设备保存的清零权限。查询无需传参，收到应答后继续等待配置通知。

**参数**　无需参数。

**调用示例**

```objc
- (void)readCounterResetMode {
    [self sendNewCommand:[CE_RequestCounterResetModeCmd new]];
}
```

**结果怎么看**　从 DataType 176 通知读取 `Data.resetMode`。1 表示需要 App，2 表示戒指或手机都可清零，3 表示仅手机能清零。解析见下文「DataType 176 计数器重置模式」。

**Demo 操作**　点「读取计数器重置模式」（Read Counter Reset Mode），在「响应数据」查看 176。

### 回复计数保存结果

**SDK 接口**　`CE_SyncCounterSaveResultCmd` (177 / 0xB1)

**用途**　K88 仅在 176 为 01 时上报 177，长按和手机发起的清零都可能触发。该条保存清零前的快照，历史累计只使用 183。App 保存快照后，调用此接口将实际保存结果告知设备。177 没有查询命令。

**参数**　将设备上报的 `roundNumber` 和 `requestNumber` 原样传回。`success` 按实际写入结果传值，保存成功传 `YES`，保存失败传 `NO`。

**调用示例**　由下文「DataType 177 计数保存请求」的 `handleReport177:` 在写入完成后调用。

```objc
- (void)replyToCounterSave:(uint32_t)roundNumber
             requestNumber:(uint16_t)requestNumber
                     saved:(BOOL)saved {
    CE_SyncCounterSaveResultCmd *cmd = [[CE_SyncCounterSaveResultCmd alloc]
        initWithRoundNumber:roundNumber requestNumber:requestNumber success:saved];
    [[CEProductK6 shareInstance] sendCmdToDevice:cmd complete:^(NSError *error) {
        if (error) {
            NSLog(@"第 %u 轮请求 %u 的保存结果发送失败，%@",
                  roundNumber, (unsigned)requestNumber, error.localizedDescription);
            return;
        }
        NSLog(@"设备已确认保存结果，%@", saved ? @"保存成功" : @"保存失败");
    }];
}
```

**结果怎么看**　`saved` 表示 App 的写入结果。`complete` 的 `error` 表示回复指令是否发送成功。若文件已保存但回复失败，保留本地记录，收到同一请求时核对记录后再回复。

**回复时限**　K88 从发出 177 保存请求起等待 **3 秒**，保存和蓝牙传输都占用这段时间。SDK 不会代 App 回复保存结果。

**Demo 操作**　Demo 将计数写入 Application Support 后，请立即点击「发送保存成功（177）」或响应区的蓝色按钮，回复保存成功。设备在 3 秒内收到保存成功的回复才会清零。保存失败或超时，设备保留原计数。超时后仍可点击，SDK 不拦截迟到的回复。请以 163 上报的计数 `0` 确认清零。

写入失败时 Demo 自动回复保存失败。新请求会替换上一次待回复的请求。已回复、无待回复请求或断开连接时，点击不会发送成功回复。「查看已保存计数（177）」只读清零前的本地快照，不计入 183 历史总数。

<a id="fields-177"></a>

**177 上报与回复**　177 由设备发起。App 保存快照后回复保存结果。设备从发出请求起等待 3 秒。

| Data 中的字段 | App 回复参数 | 处理方式 |
| --- | --- | --- |
| `roundNumber` | `roundNumber` | 原样回传轮次编号。示例为 1。 |
| `requestNumber` | `requestNumber` | 原样回传请求编号。示例为 2。 |
| `counterNum` | — | 保存清零前的计数 88，回复中省略。 |
| — | `success` | 保存成功传 `YES`，失败传 `NO`。 |

### 设置计数振动

**SDK 接口**　`CE_SyncCounterVibrationConfigCmd` (178 / 0xB2)

**用途**　178 决定计数达到多少次时触发振动，174 的计数振动参数决定触发后振动几下。例如，178 设自定义间隔 5 次，174 设 `repeatCount = 2`，则每累计 5 次振动 2 下。设备负责触发振动和掉电保存配置，App 无需额外控制马达。切换模式时保留当前计数，自定义间隔从设置成功后的下一次按键开始累计。按分钟提醒请使用 175。

**参数**　仅自定义模式（1）允许设置 `interval`，范围为 1–99999 次。其他模式必须填 0。可用 `[CE_SyncCounterVibrationConfigCmd isValidMode:mode interval:interval]` 预先校验。模式或间隔无效时，初始化方法返回 `nil`。

| mode | 模式 | 设备何时振动 | `interval` 示例（次） |
| --- | --- | --- | --- |
| 0 | 组合振动（原默认） | 每 100 次循环，在第 33、66、99、100 次触发振动 | 0 |
| 1 | 自定义振动 | 每累计指定次数触发振动。右例为每 5 次 | 5 |
| 2 | 末两位振动 | 末两位为 33、66、99 时振动，例如 33、66、99、133、166、199 | 0 |
| 3 | 每 100 次振动 | 在 100、200、300 等整百次数振动 | 0 |
| 4 | 固定计数振动 | 仅在 33、66、99 时振动，之后不循环 | 0 |
| 5 | 关闭计数振动 | 继续计数，计数时不触发振动 | 0 |

**调用示例**　下面的方法设置一种模式。设备确认成功后，再查询实际保存的配置。

```objc
- (void)setCounterVibrationMode:(CECounterVibrationMode)mode interval:(NSInteger)interval {
    CE_SyncCounterVibrationConfigCmd *cmd = [[CE_SyncCounterVibrationConfigCmd alloc]
        initWithMode:mode interval:interval];
    if (!cmd) {
        NSLog(@"请检查计数振动模式和间隔");
        return;
    }
    [[CEProductK6 shareInstance] sendCmdToDevice:cmd complete:^(NSError *error) {
        if (error) {
            if ([error.userInfo[@"status"] integerValue] == 0x07) {
                NSLog(@"设备返回参数错误 07，请检查固件是否支持此模式");
            } else {
                NSLog(@"178 设置失败 %@", error.localizedDescription);
            }
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self readCounterVibrationConfig];
        });
    }];
}
```

下例选择每 100 次振动。测试其他模式时，替换这行调用即可。`readCounterVibrationConfig` 的实现见「读取计数振动」。

```objc
// [self setCounterVibrationMode:CECounterVibrationModeDefault interval:0];       // 组合振动
[self setCounterVibrationMode:CECounterVibrationModeCustom interval:33];        // 每累计 33 次
// [self setCounterVibrationMode:CECounterVibrationModeLastTwoDigits interval:0]; // 末两位
// [self setCounterVibrationMode:CECounterVibrationModeEveryHundred interval:0];     // 每 100 次
// [self setCounterVibrationMode:CECounterVibrationModeFixed interval:0];         // 仅 33、66、99
// [self setCounterVibrationMode:CECounterVibrationModeOff interval:0];           // 关闭计数振动
```

**结果怎么看**　设置成功后应读回相同的 `mode` 和 `interval`。上例应读到 `mode = 1`、`interval = 33`。若选择模式 3，应读到 `3` 和 `0`。旧固件不支持新增模式 2–5 时，设备会返回参数错误 `07`，回调中的 `error.code` 为 `0x07`，`error.userInfo[@"status"]` 为 `@7`。此时请保留原配置显示。

**Demo 操作**　点「设置计数振动」（Set Counter Vibration），等 Demo 读回当前模式再选择目标模式。只有选择自定义振动时才会弹出间隔输入框。设置成功后 Demo 自动读回，核对模式和间隔。

<a id="fields-178"></a>

**178 参数对照**　查询 178。收到配置通知后同时核对模式和计数间隔。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `mode` | `mode` | 自定义模式读回 1。支持 0–5。 |
| `interval` | `interval` | 示例为 33 次。模式 1 可设 1–99999 次，其他模式填 0。 |

### 读取计数振动

**SDK 接口**　`CE_RequestCounterVibrationConfigCmd` (178 / 0xB2)

**用途**　读取设备当前的振动触发模式和计数间隔。

**参数**　无需参数。

**调用示例**

```objc
- (void)readCounterVibrationConfig {
    [self sendNewCommand:[CE_RequestCounterVibrationConfigCmd new]];
}
```

**结果怎么看**　`complete` 成功仅表示设备已受理查询。请从 178 通知读取 `Data.mode` 和 `Data.interval`。模式 0、2、3、4、5 的间隔都为 0，请按 `mode` 显示当前选项。解析见下文「DataType 178 计数振动」。

**Demo 操作**　点「读取计数振动」（Read Counter Vibration），在「响应数据」查看 178。

### 设置时间显示模式

**SDK 接口**　`CE_SyncTimeDisplayModeCmd` (179 / 0xB3)

**用途**　决定戒指亮屏时显示时间还是计数。设备掉电后保留设置。

**参数**　仅需传入 `mode`。无效模式会使初始化返回 `nil`。

| mode | 枚举 | 亮屏时的显示内容 |
| --- | --- | --- |
| 1 | `CETimeDisplayModeAlways` | 每次都显示时间（默认） |
| 2 | `CETimeDisplayModeCountOnly` | 直接显示计数 |
| 3 | `CETimeDisplayModeAfterTenMinutes` | 连续熄屏满 10 分钟后显示时间，否则显示计数 |

**调用示例**

```objc
- (void)setTimeDisplayMode {
    CE_SyncTimeDisplayModeCmd *cmd = [[CE_SyncTimeDisplayModeCmd alloc]
        initWithMode:CETimeDisplayModeAfterTenMinutes];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　上例设置 `mode = 3`，设备自行计算熄屏时长。设置成功后可主动查询核对。

**Demo 操作**　点「设置时间显示模式（179）」（Set Time Display Mode），选择一种模式。

<a id="fields-179"></a>

**179 参数对照**　查询 179。只需核对模式，10 分钟由设备计时。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `mode` | `mode` | 模式 3 读回 3，熄屏满 10 分钟后亮屏显示时间。 |

### 读取时间显示模式

**SDK 接口**　`CE_RequestTimeDisplayModeCmd` (179 / 0xB3)

**用途**　查询设备保存的时间显示模式。

**参数**　无需参数。

**调用示例**

```objc
- (void)readTimeDisplayMode {
    [self sendNewCommand:[CE_RequestTimeDisplayModeCmd new]];
}
```

**结果怎么看**　命令应答表示查询已受理。等配置通知到达后读取 `Data.mode`，解析见下文「DataType 179 时间显示模式」。

**Demo 操作**　点「读取时间显示模式（179）」（Read Time Display Mode），在「响应数据」查看模式编号和含义。

### K88 五次礼拜提醒

先校时，再按当地公历日期写入时间。设备最多保存 30 个日期，每天 5 场。新场次默认关闭，首次录入时先等 180 写入成功，再用 181 开启。重新上电后需要再次校时。普通断连不影响已校时设备的提醒。

以下示例使用 2027 年 1 月 5 日，实际测试请使用设备当地的未来日期。180、181 单独发送，不能放入 `CE_SyncHybridCmd`。日期、时间或掩码不合法时，设置命令初始化返回 `nil`。

#### 180 设置或修改礼拜时间

**Demo 操作**　点「设置礼拜时间（180）」，选择同一天的晨礼和宵礼，输入时间后点「应用」。

`mask` 从低到高依次选择晨、晌、晡、昏、宵礼。写入时，`minutes` 只传选中场次的时间，按这个顺序排列。每项为从当地午夜起算的分钟数，范围 0–1439。示例写入晨礼 05:30 和宵礼 19:35。

```objc
CE_SyncPrayerTimeCmd *times = [[CE_SyncPrayerTimeCmd alloc]
    initWithYear:2027 month:1 day:5 mask:CEPrayerMaskFajr | CEPrayerMaskIsha
    minutes:@[@330, @1175]];
if (times) {
    [CEProductK6.shareInstance sendCmdToDevice:times complete:^(NSError *error) {
        if (error) NSLog(@"%@", error.localizedDescription);
    }];
}
```

如果只改晡礼，可传 `mask:CEPrayerMaskAsr minutes:@[@945]`。一次写入全部五场时，传 `mask:CEPrayerMaskAll minutes:@[@330, @735, @940, @1085, @1175]`。修改已有时间会保留原开关。

<a id="fields-180"></a>

**180 参数对照**　示例日期为 2027-01-05，假设当天原来没有记录。设置成功后查询 180，在每组 `Data.records` 中按年月日找这一天。下表用 `row` 表示找到的记录。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `year, month, day` | `row.year, row.month, row.day` | 按 2027、1、5 匹配，不用组号或数组下标定位日期。 |
| `mask = 0x11` | — | 本次只修改晨礼和宵礼，设备不回传 mask。 |
| — | `row.validMask` | 返回全天已设时间的场次。本例为 0x11。 |
| `minutes[0] = 330` | `row.minutes[0]` | 晨礼为 05:30。写入数组只含选中的场次。 |
| `minutes[1] = 1175` | `row.minutes[4]` | 宵礼为 19:35。读回数组固定五项，未设置的位置填 NSNull。 |
| — | `row.enabledMask` | 新设场次默认关闭，读回 0x00。修改已有时间时保留原开关。 |

本例第一次读回的 row.minutes 为 `[330, NSNull, NSNull, NSNull, 1175]`。0 表示午夜。要开启晨礼，请接着设置 181。

#### 180 清除礼拜时间

**Demo 操作**　点「清除礼拜时间（180）」，只选择要删除的日期和场次，核对后再确认。

清除请单独测试。继续测试 181 时，请保留或重新设置晨礼和宵礼的时间。清除会同时移除选中场次的时间和开关。传 `CEPrayerMaskAll` 可清除整天的记录。仅暂停提醒时使用 181。

```objc
CE_SyncPrayerTimeCmd *clear = [[CE_SyncPrayerTimeCmd alloc]
    initClearWithYear:2027 month:1 day:5 mask:CEPrayerMaskIsha];
[CEProductK6.shareInstance sendCmdToDevice:clear complete:^(NSError *error) {
    if (error) { NSLog(@"%@", error.localizedDescription); }
}];
```

清除宵礼后重查 180。若原来只有晨礼和宵礼，`validMask` 从 `0x11` 变为 `0x01`，`minutes[4]` 为 `NSNull`，`enabledMask` 的宵礼位清零。清除最后一场后，设备不再返回该日期。

#### 181 设置独立开关

**Demo 操作**　点「设置礼拜开关（181）」，选择日期并逐场选择「开启」「关闭」或「不改」。

`mask` 选择要修改的场次，`enabledMask` 指定其中要开启的场次。以下示例开启晨礼、关闭宵礼，其他三场不变。任一选中场次缺少时间，整条设置失败，`error.code` 为 `0x20`。

```objc
CE_SyncPrayerSwitchCmd *switches = [[CE_SyncPrayerSwitchCmd alloc]
    initWithYear:2027 month:1 day:5 mask:CEPrayerMaskFajr | CEPrayerMaskIsha
    enabledMask:CEPrayerMaskFajr];
[CEProductK6.shareInstance sendCmdToDevice:switches complete:^(NSError *error) {
    if (error) { NSLog(@"%@", error.localizedDescription); }
}];
```

<a id="fields-181"></a>

**181 参数对照**　沿用上例，先保留晨礼和宵礼的时间，再只开启晨礼。查询 181，在 `Data.records` 中按年月日找到同一条 `row`。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `year, month, day` | `row.year, row.month, row.day` | 与 180 相同，按 2027、1、5 查找。 |
| `mask = 0x11` | — | 本次只修改晨礼和宵礼，设备不回传 mask。 |
| — | `row.validMask` | 开关不改变已设时间的场次，本例仍为 0x11。 |
| `enabledMask = 0x01` | `row.enabledMask` | 晨礼开、宵礼关。读回值包含当天全部开关，未选场次不变。 |

本例读回 enabledMask = 0x01。只比较 mask 选中的位，忽略其他场次。要核对具体时间，请再查 180。

#### 180 查询时间和开关

**Demo 操作**　点「读取礼拜时间和开关（180）」，查看设备返回的全部日期。

```objc
[CEProductK6.shareInstance sendCmdToDevice:[CE_RequestPrayerTimeCmd new]
    complete:^(NSError *error) {
        if (error) { NSLog(@"%@", error.localizedDescription); }
    }];
```

监听 `CEProductK6ReceiveDataNoticeKey` 并匹配 `DATA_TYPE_PRAYER_TIME`。设备分 6 组返回，每组 5 个日期槽位。每组对应一条通知。`Data.groupIndex` 从 1 到 6，`Data.groupCount` 为 6。`Data.records` 只含本组已使用的日期。每项包含 `year`、`month`、`day`、`validMask`、`enabledMask` 和五项 `minutes`。未设时间的位置是 `NSNull`，数字 `0` 表示 00:00。

#### 181 仅查询开关

**Demo 操作**　点「读取礼拜开关（181）」。只返回场次是否已设置、是否开启。

```objc
[CEProductK6.shareInstance sendCmdToDevice:[CE_RequestPrayerSwitchCmd new]
    complete:^(NSError *error) {
        if (error) { NSLog(@"%@", error.localizedDescription); }
    }];
```

匹配 `DATA_TYPE_PRAYER_SWITCH`。设备分 3 组返回，每组 10 个日期槽位。SDK 每收到一组有效数据就通知一次。`Data.groupIndex` 从 1 到 3，`Data.groupCount` 为 3。每条记录包含与 180 相同的日期和掩码，不含 `minutes`。两个掩码的低五位依次对应晨、晌、晡、昏、宵。`validMask` 表示已设时间的场次，`enabledMask` 表示已开启的场次。

两种查询的命令回调只表示设备是否受理。请在发送前监听通知，从 `userInfo[@"Data"]` 读取本组数据。空组的 `records` 为 `[]`，仍占一个组号。

如需整表，每次查询单独汇总。按指令号、`tableVersion` 和 `groupIndex` 去重，收齐同一版本的全部组号后按组号合并。重查或断开时清空临时分组，未收齐时保留原表。源码 Demo 的 `receivePrayerGroup:type:` 提供了示例。

#### 180 存储维护

`status` 按位读取，`0x01` 表示已校时，`0x02` 表示需整理，`0x04` 表示需恢复。只有设备返回 `0x23`、`0x24` 或提示整理、恢复时才考虑维护。`0x21` 表示日期已满，应先校时或清除旧日期。

先完成 180 全表查询，持久保存可信备份。若需恢复，禁止用异常表覆盖已有备份。确认已有可恢复数据后，在同一连接中紧接着调用 `initMaintenanceWithTableVersion:`，传入这次 180 返回的表版本。维护可能擦除数据，App 需自行确认备份、设备状态和表版本。SDK 不缓存整表，也不自动触发或重试维护。成功、超时或断线重连后都要先重新查询并核对，再按需从备份恢复仍未过期的场次。

### 设置自动熄屏时间（182）

**SDK 接口**　`CE_SyncAutoScreenOffTimeCmd` (182 / 0xB6)

**用途**　设置戒指在最后一次有效触摸计数后保持亮屏的时间。每次有效计数都会重新计时，连续计数时保持亮屏。设备保存设置，断开蓝牙或重新上电后仍生效。

**参数**　`seconds` 仅支持 10、20、30、40、50、60 秒，默认 10 秒。其他值会使初始化返回 `nil`。

**调用示例**

```objc
- (void)setAutoScreenOffTime {
    CE_SyncAutoScreenOffTimeCmd *cmd = [[CE_SyncAutoScreenOffTimeCmd alloc] initWithSeconds:30];
    [CEProductK6.shareInstance sendCmdToDevice:cmd complete:^(NSError *error) {
        if (error) NSLog(@"%@", error.localizedDescription);
    }];
}
```

**Demo 操作**　点「设置自动熄屏时间（182）」，选择「30 秒」。收到成功应答后，可用下方读取指令核对。

<a id="fields-182"></a>

**182 参数对照**　设置成功后查询 182，收到配置通知时核对秒数。

| 设置参数 | Data 中的字段 | 如何核对 |
| --- | --- | --- |
| `seconds = 30` | `seconds` | 读回数字 30，单位为秒。 |

### 读取自动熄屏时间（182）

**SDK 接口**　`CE_RequestAutoScreenOffTimeCmd` (182 / 0xB6)

**用途**　查询设备当前保存的自动熄屏时间，无需参数。

**调用示例**

```objc
- (void)readAutoScreenOffTime {
    [CEProductK6.shareInstance sendCmdToDevice:[CE_RequestAutoScreenOffTimeCmd new]
        complete:^(NSError *error) {
            if (error) NSLog(@"%@", error.localizedDescription);
        }];
}
```

**结果怎么看**　查询应答只表示设备已受理请求。请等待配置通知，按下文「DataType 182 自动熄屏时间」读取 `Data.seconds`。

**Demo 操作**　点「读取自动熄屏时间（182）」，在「响应数据」中查看设备返回的秒数。

### 查询待同步的历史计数（183）

**SDK 接口**　`CE_RequestCounterHistoryCmd` (183 / 0xB7)

**用途**　读取戒指中尚未由手机确认保存的增量记录。三种清零模式都支持历史同步。已确认的记录可能被设备回收，在 App 里查看历史时应查询本地数据库。

**调用示例**　提前监听 `CEProductK6ReceiveDataNoticeKey`。等连接就绪后，单独发送 `CE_RequestCounterHistoryCmd`，无需传参。不要加入 `CE_SyncHybridCmd`。

```objc
- (void)requestCounterHistory {
    [self sendNewCommand:[CE_RequestCounterHistoryCmd new]];
}
```

**结果怎么看**　`complete` 成功仅表示设备已受理查询。随后通过 183 通知逐条接收记录，直到 `Data.isEnd` 为 `YES`。设备也会在重连订阅、清零或停手约 3 秒后尝试主动上报。主动上报和查询返回使用同一条接收路径，详见「DataType 183 历史计数」。

**Demo 操作**　点「同步历史计数（183）」（Sync Count History）。若没有待同步记录，仍可收到 `isEnd = YES` 的通知。若只收到查询应答，可稍后重查。

### 回复单条历史计数的保存结果（183）

**SDK 接口**　`CE_SyncCounterHistoryResultCmd` (183 / 0xB7)

**用途**　App 先将本条记录持久保存，再用此接口回复保存结果。SDK 不会自动回复保存成功。同一设备同一编号的相同记录再次到达时，核对已存内容后仍回复成功。相同编号但时间或次数不同则保留冲突信息，回复失败。

| 回复参数 | 取值 |
| --- | --- |
| `recordId` | 本条通知的 `Data.recordId`，原记录编号 |
| `count` | 本条通知的 `Data.count`，本段新增次数 |
| `success` | 保存成功传 `YES`，失败传 `NO` |

```objc
- (void)replyToCounterHistory:(NSDictionary *)record saved:(BOOL)saved {
    if (!record[@"isEnd"] || [record[@"isEnd"] boolValue]) return;
    CE_SyncCounterHistoryResultCmd *result = [[CE_SyncCounterHistoryResultCmd alloc]
        initWithRecordId:[record[@"recordId"] unsignedIntValue]
        count:[record[@"count"] unsignedShortValue] success:saved];
    if (result) [self sendNewCommand:result];
}
```

**示例**　收到 `recordId = 1`、`count = 500` 时，先保存这条新增 500 次的记录。回复时传入 `recordId` 1 和 `count` 500，按保存结果传入 `success`。

**重试与恢复**　设备收到成功结果才继续上传。即使 `success` 传 `NO`，`complete` 也可能成功，这仅表示设备收到了回复。未收到结果时设备约每 5 秒重发，最多重试 2 次。失败、超时或断连时记录会保留。设备最多缓存 127 段待确认记录，请尽快完成本地保存，后续可重新查询或重连补传。

**Demo 操作**　Demo 在 `DataReceiver.m` 中自动处理 183，用户无需点击 177 的保存按钮。收到 `isEnd = YES` 的通知时不保存、不回复。

<a id="fields-183"></a>

**183 上报与回复**　设备主动补传或 App 查询 183 后，先检查 `isEnd`。有效记录逐条保存并回复保存结果。

| Data 中的字段 | App 回复参数 | 处理方式 |
| --- | --- | --- |
| `isEnd` | — | YES 表示本批结束，不保存、不回复。 |
| `recordId` | `recordId` | 原样回传记录编号。示例为 1。 |
| `timestamp` | — | 保存设备本地秒数，回复中省略。0 表示日期未知。 |
| `count` | `count` | 原样回传本段新增次数。示例为 500。 |
| — | `success` | 保存成功或已存相同记录传 `YES`，失败传 `NO`。 |

设备标识从 `notification.userInfo[@"deviceID"]` 读取。与 `Data.recordId` 一起用于去重，不写入回复。

### 怎么看新增设备上报

在 Demo 的「响应数据」里先看 DataType，再按下面的小节找同一个编号。应用从 CEProductK6ReceiveDataNoticeKey 的通知中读取 userInfo。外层的 Data 是业务字典，文中的 Data.data 是这个字典里的 data 字段。

部分 Objective-C 示例使用指南中定义的辅助函数 `K6ReportData`，SDK 未提供该函数。把它放在控制器 .m 文件的 @implementation 之前。各节的 handleReport 方法放在 @implementation 内，在已有的接收通知方法里调用需要的处理方法。例如收到亮屏状态时调用 [self handleReport49:notification]。

```objc
static NSDictionary *K6ReportData(NSNotification *note,
                                  NSInteger expectedType) {
    NSDictionary *info = note.userInfo;
    NSNumber *type = info[@"DataType"];
    if (![type isKindOfClass:NSNumber.class] ||
        type.integerValue != expectedType) {
        return nil;
    }

    id payload = info[@"Data"];
    return [payload isKindOfClass:NSDictionary.class] ? payload : nil;
}
```

#### DataType 46  主动皮肤温度

**协议类型**　`DATA_TYPE_REAL_TEMP` (46 / 0x2E)

`Data.remainItemCount` 和 `Data.curItemCount` 分别是包头的剩余条目数和本包条目数。`Data.tempInfos` 中每条包含 `time`（Unix 时间戳，秒）和 `tempNum`（摄氏度）。SDK 将有符号原始值除以 10，限制在 −40 至 100°C，并保留一位小数。历史皮肤温度使用 `DATA_TYPE_HISTORY_TEMP`（47 / 0x2F）。

```json
{
  "remainItemCount": 1,
  "curItemCount": 1,
  "tempInfos": [{"time": 1700000000, "tempNum": 36.5}]
}
```

#### DataType 49  设备亮屏状态

**协议类型**　`DATA_TYPE_IS_LIGHTEN` (49 / 0x31)

**用途**　更新设备页显示的屏幕状态。

**字段说明**

- `Data.data` 是设备报告的数值，SDK 返回为 `NSNumber`。显示亮屏或熄屏之前，按对应固件的状态取值处理。

**解析示例**

```objc
- (void)handleReport49:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_IS_LIGHTEN);
    if (!data) return;

    NSNumber *screenState = data[@"data"];
    if ([screenState isKindOfClass:NSNumber.class]) {
        NSLog(@"Reported screen state: %@", screenState);
    }
}
```

**示例结果**　示例先输出收到的状态值，便于对照设备的实际屏幕状态。

#### DataType 54  蓝牙名称

**协议类型**　`DATA_TYPE_BLE_NAME` (54 / 0x36)

**用途**　显示已连接设备报告的蓝牙名称。

**字段说明**

- `Data.data` 是解码后的 `NSString`。收到非空字符串时，可以更新设备页的名称。

**解析示例**

```objc
- (void)handleReport54:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_BLE_NAME);
    if (!data) return;

    NSString *name = data[@"data"];
    if ([name isKindOfClass:NSString.class] && name.length > 0) {
        NSLog(@"Device name: %@", name);
    }
}
```

**示例结果**　例如收到字符串 `CoolWear`，设备页可以显示 CoolWear。

#### DataType 50  新版运动实时数据

**协议类型**　`DATA_TYPE_SPORT_NEW_DATA_REAL` (50 / 0x32)

**用途**　更新运动中的界面，例如刷新当前步数、距离、热量和心率。每次从本次通知的 `Data` 字典取值。

**字段说明**

- `steps` 是步数，`distance` 是距离（米），`calories` 以 0.1 千卡为单位，`heartNum` 是心率。
- `type` 的低七位是运动类型，最高位是 GPS 标志。使用 `type & 0x7F` 读取运动类型，使用 `(type & 0x80) != 0` 读 GPS 标志。
- `body_temp` 是设备上报的体温原值，按对应固件的规则换算。
- `time` 是 SDK 收到本包时记录的 Unix 秒数。`start_time` 是设备上报的运动开始时间，单位为秒。

**解析示例**

```objc
- (void)handleReport50:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_SPORT_NEW_DATA_REAL);
    if (!data) return;

    NSNumber *steps = data[@"steps"];
    NSNumber *metres = data[@"distance"];
    NSNumber *calories = data[@"calories"];
    if (steps && metres && calories) {
        NSLog(@"%@ steps, %@ m, %.1f kcal", steps, metres,
              calories.doubleValue / 10.0);
    }
}
```

**示例结果**　如果 `steps` 为 420、`distance` 为 305、`calories` 为 253，可显示 420 步、305 米、25.3 千卡。

#### DataType 51  新版运动分钟记录

**协议类型**　`DATA_TYPE_SPORT_NEW_DATA_RECORD` (51 / 0x33)

**用途**　保存设备上报的每分钟运动明细，例如绘制运动后的平均心率趋势。每条通知返回一批分钟样本。

**字段说明**

- `curr_time` 是本批记录的起始时间，`sn` 是序号。`dlt_count` 是设备报告的条数。处理时遍历实际返回的 `dlt_data`，SDK 单批最多解析 15 项。
- `type` 的低七位是运动类型，最高位是 GPS 标志。
- `dlt_data` 每项是一分钟的记录。`steps`、`distance` 和 `calories` 分别对应步数、距离和热量。SDK 原样返回字段值，展示时按对应固件约定换算。
- `body_temp_max` 和 `body_temp_avl` 分别是体温最高值和平均值。`heart_rate_max` 和 `heart_rate_avl` 分别是心率最高值和平均值。

**解析示例**

```objc
- (void)handleReport51:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_SPORT_NEW_DATA_RECORD);
    if (!data) return;

    id minutes = data[@"dlt_data"];
    if ([minutes isKindOfClass:NSArray.class]) {
        for (NSDictionary *sample in minutes) {
            NSLog(@"Average heart rate %@", sample[@"heart_rate_avl"]);
        }
    }
}
```

**示例结果**　如果 `dlt_data` 实际有 3 项，就处理 3 个分钟样本。每项取 `heart_rate_avl`，按数组顺序保存。

#### DataType 52  身体恢复实时数据

**协议类型**　`DATA_TYPE_BODY_RECOVERY_DATA` (52 / 0x34)

**用途**　刷新当日身体恢复概览中的活动和训练指标。从本次通知的 `Data` 字典读取当前值。

**字段说明**

- `lam_minutes` 是当日轻度和中等强度的活动分钟数。`hourly_active_count` 是有活动的自然小时数，`last_active_hour` 是最近一次有活动的小时。
- `training_minutes` 是当日训练分钟数。`training_timestamp` 是设备为本条数据提供的时间戳。
- `continuous_state` 的 0、1、2 分别表示空闲、活跃、训练。`continuous_minutes` 是连续分钟数，`current_hour_steps` 是当前小时步数。

**解析示例**

```objc
- (void)handleReport52:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_BODY_RECOVERY_DATA);
    if (!data) return;

    NSNumber *active = data[@"lam_minutes"];
    NSNumber *training = data[@"training_minutes"];
    if (active && training) {
        NSLog(@"Active %@ min, training %@ min", active, training);
    }
}
```

**示例结果**　如果 `lam_minutes` 为 28、`training_minutes` 为 12，概览分别显示 28 分钟轻中强度活动和 12 分钟训练。

#### DataType 53  身体恢复历史记录

**协议类型**　`DATA_TYPE_BODY_RECOVERY_DATA_RECORD` (53 / 0x35)

**用途**　将设备补传的恢复记录保存到历史列表。收到一条通知时，从 `Data` 读取一条记录，用设备上报的 `training_timestamp` 标记记录时间。

**字段说明**

- `training_timestamp` 是本条历史记录的设备时间戳。`training_minutes` 是记录中的当日训练分钟数。
- `lam_minutes` 是记录中的当日轻中强度活动分钟数。`hourly_active_count` 是有活动的自然小时数，`last_active_hour` 是最近一次有活动的小时。
- `continuous_state` 的 0、1、2 分别表示空闲、活跃、训练。`continuous_minutes` 是连续分钟数，`current_hour_steps` 是记录对应小时的步数。

**解析示例**

```objc
- (void)handleReport53:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_BODY_RECOVERY_DATA_RECORD);
    if (!data) return;

    NSNumber *recordTime = data[@"training_timestamp"];
    NSNumber *active = data[@"lam_minutes"];
    NSNumber *training = data[@"training_minutes"];
    if (recordTime && active && training) {
        NSLog(@"Record %@, active %@ min, training %@ min",
              recordTime, active, training);
    }
}
```

**示例结果**　收到一条 `lam_minutes` 为 35 的历史记录时，把 35 分钟及这条记录的 `training_timestamp` 一起保存。

#### DataType 63  通用提醒事件

**协议类型**　`DATA_TYPE_REMINDER_EVENT` (63 / 0x3F)

**用途**　根据设备报告的提醒类别和时间生成一条提醒记录。

**字段说明**

- `Data.type` 的 1、2、3、4 分别表示久坐、饮水、服药和闹钟。
- `Data.timestamp` 是从 Unix 纪元起算的秒数。可用 `NSDate` 读取，再按用户所在时区显示。

**解析示例**

```objc
- (void)handleReport63:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_REMINDER_EVENT);
    if (!data) return;

    NSNumber *type = data[@"type"];
    NSNumber *timestamp = data[@"timestamp"];
    if (type && timestamp) {
        NSDate *eventTime = [NSDate dateWithTimeIntervalSince1970:
                             timestamp.doubleValue];
        NSLog(@"Reminder %@ at %@", type, eventTime);
    }
}
```

**示例结果**　例如 `type` 为 2 时，显示一条饮水提醒，并附上转换后的本地时间。

#### DataType 59  触控模式

**协议类型**　`DATA_TYPE_TOUCH_CONTROL` (59 / 0x3B)

**用途**　设备报告当前触控模式时，用这条通知更新触控设置页。 [查看设置与返回字段对照](#fields-59)

**字段说明**

- `Data.data` 是数字。0 关闭、1 短视频、2 音乐、3 阅读、4 拍照、5 电话。

**解析示例**

```objc
- (void)handleReport59:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_TOUCH_CONTROL);
    if (!data) return;

    NSNumber *mode = data[@"data"];
    if ([mode isKindOfClass:NSNumber.class]) {
        NSLog(@"Touch mode = %@", mode);
    }
}
```

**示例结果**　收到 2 时，设置页显示「音乐」。

#### DataType 161  屏幕亮度

**协议类型**　`DATA_TYPE_SCREEN_BRIGHTNESS` (161 / 0xA1)

**用途**　设备上报亮度档位时，用这条通知更新亮度设置页。 [查看设置与返回字段对照](#fields-161)

**字段说明**

- `Data.data` 是亮度档位，1 高、2 中、3 低。

**解析示例**

```objc
- (void)handleReport161:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_SCREEN_BRIGHTNESS);
    if (!data) return;

    NSNumber *level = data[@"data"];
    if ([level isKindOfClass:NSNumber.class]) {
        NSLog(@"Screen brightness = %@", level);
    }
}
```

**示例结果**　收到 2 时，设置页显示「中」。

#### DataType 171  马达振动强度

**协议类型**　`DATA_TYPE_MOTOR_VIBRATION_STRENGTH` (171 / 0xAB)

**用途**　设备上报马达振动档位时，用这条通知更新设置页。 [查看设置与返回字段对照](#fields-171)

**字段说明**

- `Data.data` 是振动强度档位，1 弱、2 中、3 强。

**解析示例**

```objc
- (void)handleReport171:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_MOTOR_VIBRATION_STRENGTH);
    if (!data) return;

    NSNumber *strength = data[@"data"];
    if ([strength isKindOfClass:NSNumber.class]) {
        NSLog(@"Vibration strength = %@", strength);
    }
}
```

**示例结果**　收到 3 时，设置页显示「强」。

#### DataType 160  夜间模式

**协议类型**　`DATA_TYPE_NIGHT_MODE` (160 / 0xA0)

**用途**　设备上报夜间模式设置时，用这条通知同步开关和时间段。 [查看设置与返回字段对照](#fields-160)

**字段说明**

- `Data.isOpen` 是开关，0 关闭、1 开启。
- `startHour` 和 `startMin` 是开始时刻，`endHour` 和 `endMin` 是结束时刻。

**解析示例**

```objc
- (void)handleReport160:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_NIGHT_MODE);
    if (!data) return;

    NSNumber *isOpen = data[@"isOpen"];
    NSNumber *startHour = data[@"startHour"];
    NSNumber *startMin = data[@"startMin"];
    NSNumber *endHour = data[@"endHour"];
    NSNumber *endMin = data[@"endMin"];
    if (isOpen && startHour && startMin && endHour && endMin) {
        NSLog(@"Night mode %@, %02ld:%02ld to %02ld:%02ld", isOpen,
              (long)startHour.integerValue, (long)startMin.integerValue,
              (long)endHour.integerValue, (long)endMin.integerValue);
    }
}
```

**示例结果**　开关为 1，开始为 22:00、结束为 07:00 时，可显示「开启，22:00 至次日 07:00」。

#### DataType 164  服药提醒配置

**协议类型**　`DATA_TYPE_DRUG_USE_ALARM` (164 / 0xA4)

**用途**　发送 `CE_RequestDrugUseAlarmInfoCmd` 后，从这条通知读取设备当前保存的服药计划。 [查看设置与返回字段对照](#fields-164)

**字段说明**

- `Data.onoff` 为 0 关闭、1 开启。`startTimestamp` 是开始日期 UTC 零点的 Unix 秒数，`numOfDays` 是持续天数。
- `clockNum` 是 SDK 解析到的时刻条数。遍历 `clocks`，每项的 `hour` 和 `min` 分别是时、分。
- 过短的载荷会解析为零值和空数组。更新已保存的计划前，请核对收到的数据。

**解析示例**

```objc
- (void)handleReport164:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_DRUG_USE_ALARM);
    if (!data) return;

    NSArray *clocks = data[@"clocks"];
    NSLog(@"Enabled %@, starts %@, days %@",
          data[@"onoff"], data[@"startTimestamp"], data[@"numOfDays"]);
    if ([clocks isKindOfClass:NSArray.class]) {
        for (NSDictionary *clock in clocks) {
            NSLog(@"%02ld:%02ld", (long)[clock[@"hour"] integerValue],
                  (long)[clock[@"min"] integerValue]);
        }
    }
}
```

**示例结果**　一项 `hour = 9`、`min = 0` 的时刻显示为 09:00。

#### DataType 166  新版闹钟记录

**协议类型**　`DATA_TYPE_NEW_ALARM_DATA` (166 / 0xA6)

**用途**　发送 `CE_RequestNewAlarmInfoCmd` 后，逐条接收设备闹钟。每收到一条，就按槽位更新对应记录。 [查看设置与返回字段对照](#fields-166)

**字段说明**

- `Data.new_alarm_info` 是本次通知里的一条闹钟。`Data.new_alarm_infos` 是只包含同一条记录的数组。
- `idx` 是槽位，`hour` 和 `min` 是响铃时间，`label_name` 是标签。
- `status` 的 0、1、2 分别表示删除、关闭、启用。`week_repeat` 是重复规则，`type` 是保留字段。
- `reminder_count` 是提醒次数，`reminder_interval` 以分钟为单位，`reminder_dur` 以秒为单位。

**解析示例**

```objc
- (void)handleReport166:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_NEW_ALARM_DATA);
    if (!data) return;

    NSDictionary *alarm = data[@"new_alarm_info"];
    if ([alarm isKindOfClass:NSDictionary.class]) {
        NSNumber *slot = alarm[@"idx"];
        NSLog(@"Alarm slot %@, status %@, label %@",
              slot, alarm[@"status"], alarm[@"label_name"]);
    }
}
```

**示例结果**　收到槽位 3 时，只更新列表中的槽位 3。

#### DataType 167  新版闹钟响铃事件

**协议类型**　`DATA_TYPE_NEW_ALARM_REMINDER` (167 / 0xA7)

**用途**　展示当前正在响铃的闹钟。 [查看响铃事件与 168 控制参数](#fields-168)

**字段说明**

- `Data.new_alarm_reminder` 是一条响铃记录。用 `hour`、`min` 和 `label_name` 显示时间和名称。
- `idx` 是设备返回的槽位。用户点稍后提醒或停止时，把这个槽位传给 `CE_NewAlarmCommandCmd`。
- 记录还包含 `type`、`status`、`week_repeat`、`reminder_count`、`reminder_interval` 和 `reminder_dur`。

**解析示例**

```objc
- (void)handleReport167:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_NEW_ALARM_REMINDER);
    if (!data) return;

    NSDictionary *alarm = data[@"new_alarm_reminder"];
    NSNumber *slot = alarm[@"idx"];
    if (slot) {
        NSLog(@"Ringing slot %@ at %02ld:%02ld", slot,
              (long)[alarm[@"hour"] integerValue],
              (long)[alarm[@"min"] integerValue]);
    }
}
```

**示例结果**　例如 `idx` 为 3、`hour` 为 7、`min` 为 30，表示槽位 3 的 07:30 闹钟正在响铃。

#### DataType 169  新版闹钟全局配置

**协议类型**　`DATA_TYPE_NEW_ALARM_SETTING` (169 / 0xA9)

**用途**　发送 `CE_RequestNewAlarmSettingCmd` 后，用这条通知刷新设备的全局提醒设置。 [查看设置与返回字段对照](#fields-169)

**字段说明**

- 从 `Data.new_alarm_setting` 读取 `gesture_support`、`call` 和 `alarm`。它们分别控制手势、来电和闹钟提醒，0 关闭、1 开启。
- `action` 是手势触发后的动作，0 稍后提醒、1 停止响铃。

**解析示例**

```objc
- (void)handleReport169:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_NEW_ALARM_SETTING);
    if (!data) return;

    NSDictionary *setting = data[@"new_alarm_setting"];
    if ([setting isKindOfClass:NSDictionary.class]) {
        NSLog(@"Gesture %@, action %@, call %@, alarm %@",
              setting[@"gesture_support"], setting[@"action"],
              setting[@"call"], setting[@"alarm"]);
    }
}
```

**示例结果**　手势开关为 1 且动作值为 0 时，显示「手势已开启，动作是稍后提醒」。

#### DataType 172  祈祷提醒配置

**协议类型**　`DATA_TYPE_MUSLIM_PRAYER_ALARM` (172 / 0xAC)

**用途**　发送 `YD_RequestMuslimPrayerAlarmCmd` 后，用这条通知读取完整配置。提醒触发事件由 DataType 173 上报。 [查看设置与返回字段对照](#fields-172)

**字段说明**

- `Data.isOpen` 为 0 关闭、1 开启。`startHour`、`startMin` 和 `endHour`、`endMin` 是提醒时间段。
- `interval` 的 0、1、2、3 分别表示 30 分钟、1 小时、2 小时、3 小时。`weekRepeat` 的位 0 至 6 依次对应周日至周六。

**解析示例**

```objc
- (void)handleReport172:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_MUSLIM_PRAYER_ALARM);
    if (!data) return;

    NSNumber *interval = data[@"interval"];
    NSNumber *days = data[@"weekRepeat"];
    if (interval && days) {
        NSLog(@"Prayer interval %@, repeat days mask %@", interval, days);
    }
}
```

**示例结果**　间隔为 1 且重复掩码为 `0x7F` 时，显示「每天，每 1 小时提醒」。

#### DataType 173  祈祷提醒触发事件

**协议类型**　`DATA_TYPE_MUSLIM_PRAYER_ALARM_REMINDER` (173 / 0xAD)

**用途**　提示用户祈祷提醒已触发。

**字段说明**

- 收到此通知表示祈祷提醒已触发。此时 `Data.isOpen` 为 1。
- 事件可能附带 `startHour`、`startMin`、`endHour`、`endMin`、`interval` 和 `weekRepeat`。用实际收到的字段展示内容。读取完整设置时使用 `YD_RequestMuslimPrayerAlarmCmd`，处理 172 上报。

**解析示例**

```objc
- (void)handleReport173:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_MUSLIM_PRAYER_ALARM_REMINDER);
    if (!data) return;

    NSNumber *hour = data[@"startHour"];
    NSNumber *minute = data[@"startMin"];
    if (hour && minute) {
        NSLog(@"Prayer reminder window starts at %02ld:%02ld",
              (long)hour.integerValue, (long)minute.integerValue);
    } else {
        NSLog(@"Prayer reminder triggered");
    }
}
```

**示例结果**　例如只收到 `isOpen`，可以显示“祈祷提醒”；同时收到 `startHour` 和 `startMin` 时，可以展示提醒时段的开始时间。

#### DataType 174  振动参数

**协议类型**　`DATA_TYPE_VIBRATION_CONFIG` (174 / 0xAE)

**用途**　发送 `CE_RequestVibrationConfigCmd` 后，用设备返回的参数更新振动设置页。 [查看设置与返回字段对照](#fields-174)

**字段说明**

- `Data.vibrationType` 为 1 表示计数振动，2 表示提醒振动。旧版共用配置没有此字段，此时只读取以下四项参数。
- `Data.strengthLevel` 为 1 弱、2 中、3 强。`Data.repeatCount` 为重复次数，范围 1–20。
- `Data.durationMs` 为每次振动时长，`Data.pauseMs` 为停顿时长，单位均为毫秒。

**解析示例**

```objc
- (void)handleReport174:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_VIBRATION_CONFIG);
    if (!data) return;
    if (data[@"vibrationType"]) {
        NSInteger type = [data[@"vibrationType"] integerValue];
        if (type == CEVibrationTypeCounter) NSLog(@"计数振动");
        if (type == CEVibrationTypeReminder) NSLog(@"提醒振动");
    }
    NSLog(@"强度 %@，重复 %@ 次，振动 %@ ms，停顿 %@ ms",
          data[@"strengthLevel"], data[@"repeatCount"],
          data[@"durationMs"], data[@"pauseMs"]);
}
```

**示例结果**　上面的提醒振动示例应读到 `vibrationType = 2`、`strengthLevel = 3`、`repeatCount = 5`、`durationMs = 500`、`pauseMs = 400`，即强档，重复 5 次，每次振动 500 毫秒，两次之间停顿 400 毫秒。

#### DataType 175  周期振动提醒

**协议类型**　`DATA_TYPE_PERIODIC_VIBRATION_REMINDER` (175 / 0xAF)

**用途**　发送 `CE_RequestPeriodicVibrationReminderCmd` 后，刷新提醒开关和已保存的时间间隔。 [查看设置与返回字段对照](#fields-175)

**字段说明**

- `Data.isOpen` 为 0 关闭、1 开启。
- `Data.intervalMinutes` 为 30、60、90 或 120 分钟，关闭提醒时也会返回。

**解析示例**

```objc
- (void)handleReport175:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_PERIODIC_VIBRATION_REMINDER);
    if (!data[@"isOpen"] || !data[@"intervalMinutes"]) return;
    NSString *state = [data[@"isOpen"] boolValue] ? @"开启" : @"关闭";
    NSLog(@"%@，间隔 %@ 分钟", state, data[@"intervalMinutes"]);
}
```

**示例结果**　开启 60 分钟提醒后，`isOpen = 1`、`intervalMinutes = 60`。关闭后再读，`isOpen = 0`，间隔仍为 60。

#### DataType 176  计数器重置模式

**协议类型**　`DATA_TYPE_COUNTER_RESET_MODE` (176 / 0xB0)

**用途**　发送 `CE_RequestCounterResetModeCmd` 后，按设备返回的值显示当前清零权限。 [查看设置与返回字段对照](#fields-176)

**字段说明**

- `Data.resetMode` 为 1 时需要 App 保存快照，2 时允许离线长按，3 时仅允许手机通过 163 清零。

**解析示例**

```objc
- (void)handleReport176:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(notification, DATA_TYPE_COUNTER_RESET_MODE);
    NSNumber *mode = data[@"resetMode"];
    if (!mode) return;
    switch (mode.integerValue) {
        case CECounterResetModeWithApp:    NSLog(@"需要 App 保存"); break;
        case CECounterResetModeWithoutApp: NSLog(@"戒指或手机清零"); break;
        case CECounterResetModeAppOnly:    NSLog(@"仅手机清零"); break;
        default: return;
    }
}
```

**示例结果**　读到 `Data.resetMode = 3` 时显示「仅手机清零」。设备禁止长按清零，不触发 177。

#### DataType 177  计数保存请求

**协议类型**　`DATA_TYPE_COUNTER_SAVE_REQUEST` (177 / 0xB1)

**用途**　将 176 设为「需要 App」后，保持 K88 连接，长按设备 5 秒或从手机发起清零，设备主动上报清零前的计数。App 必须先保存计数，再用 `CE_SyncCounterSaveResultCmd` 回复实际保存结果。 [查看上报与回复参数](#fields-177)

**接入时机**　在连接期间持续监听 `CEProductK6ReceiveDataNoticeKey`，避免关闭设置页后漏收请求。在前文的 `receiveNewCommandData:` 中调用 `[self handleReport177:notification]`。已有 Demo 接收逻辑时，避免重复注册处理同一请求。

**字段说明**　以下字段均为 `NSNumber`。

- `Data.roundNumber` 为轮次编号，32 位无符号整数。
- `Data.requestNumber` 为请求编号，16 位无符号整数。
- `Data.counterNum` 为清零前的计数，32 位无符号整数，范围 0–99999，0 也是有效值。

**解析示例**　将记录写入 Application Support，再调用前文「回复计数保存结果」中的方法。目录创建或文件写入失败时，同样回复设备，并将 `saved` 设为 `NO`。

```objc
- (void)handleReport177:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_COUNTER_SAVE_REQUEST);
    NSNumber *roundNumber = data[@"roundNumber"];
    NSNumber *requestNumber = data[@"requestNumber"];
    NSNumber *count = data[@"counterNum"];
    if (!roundNumber || !requestNumber || !count) return;

    NSError *error = nil;
    NSURL *dir = [NSFileManager.defaultManager URLForDirectory:NSApplicationSupportDirectory
                                                    inDomain:NSUserDomainMask
                                           appropriateForURL:nil
                                                      create:YES
                                                       error:&error];
    NSString *deviceID = [CEProductK6 shareInstance].peripheral.identifier.UUIDString;
    NSString *name = [NSString stringWithFormat:@"counter-%@-%@-%@.plist",
                      deviceID, roundNumber, requestNumber];
    NSURL *file = [dir URLByAppendingPathComponent:name];
    BOOL saved = deviceID.length > 0 && file && [data writeToURL:file error:&error];
    if (!saved) NSLog(@"计数保存失败，%@", error.localizedDescription ?: @"缺少设备标识");

    [self replyToCounterSave:roundNumber.unsignedIntValue
               requestNumber:requestNumber.unsignedShortValue
                       saved:saved];
}
```

**示例结果**　收到 `roundNumber = 1`、`requestNumber = 2`、`counterNum = 88` 时，保存第 1 轮第 2 次请求的计数 88。回复时原样传入轮次和请求编号，保存成功传 `success:YES`，失败传 `success:NO`。

**Demo 操作**　用可丢弃的计数测试。将 176 设为「需要 App」并保持连接，长按设备 5 秒。K88 发出 177 后只等 **3 秒**。看到本地保存提示后立即点击「发送保存成功（177）」。若不点击，设备超时后保留原计数，Demo 也保留本地记录。

#### DataType 178  计数振动

**协议类型**　`DATA_TYPE_COUNTER_VIBRATION_CONFIG` (178 / 0xB2)

**用途**　发送 `CE_RequestCounterVibrationConfigCmd` 后，确认当前使用的计数振动规则。 [查看设置与返回字段对照](#fields-178)

**字段说明**

- `Data.mode` 取值 0–5，对应「设置计数振动」中的六种模式。
- `Data.interval` 为计数间隔，单位为次。模式 1 返回 1–99999，其他模式返回 0。按分钟提醒的间隔请读取 175 的 `Data.intervalMinutes`。

**解析示例**

```objc
- (void)handleReport178:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_COUNTER_VIBRATION_CONFIG);
    if (!data[@"mode"] || !data[@"interval"]) return;
    CECounterVibrationMode mode = [data[@"mode"] integerValue];
    switch (mode) {
        case CECounterVibrationModeDefault:
            NSLog(@"组合振动，每 100 次循环"); break;
        case CECounterVibrationModeCustom:
            NSLog(@"自定义振动，每累计 %@ 次触发振动", data[@"interval"]); break;
        case CECounterVibrationModeLastTwoDigits:
            NSLog(@"末两位为 33、66、99 时振动"); break;
        case CECounterVibrationModeEveryHundred:
            NSLog(@"每 100 次振动"); break;
        case CECounterVibrationModeFixed:
            NSLog(@"仅在 33、66、99 时振动"); break;
        case CECounterVibrationModeOff:
            NSLog(@"已关闭计数振动，继续计数"); break;
        default:
            NSLog(@"未知振动模式 %@", data[@"mode"]); break;
    }
}
```

**示例结果**　上例自定义模式返回 `mode = 1`、`interval = 33`。`mode = 2` 表示末两位振动，计数到 133 时仍会振动。`mode = 4` 表示固定计数振动，计数到 133 时不会振动。

#### DataType 179  时间显示模式

**协议类型**　`DATA_TYPE_TIME_DISPLAY_MODE` (179 / 0xB3)

**用途**　在 `CEProductK6ReceiveDataNoticeKey` 通知中读取设备当前配置。 [查看设置与返回字段对照](#fields-179)

```objc
- (void)handleReport179:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(notification, DATA_TYPE_TIME_DISPLAY_MODE);
    if (!data[@"mode"]) return;
    switch ([data[@"mode"] integerValue]) {
        case CETimeDisplayModeAlways: NSLog(@"每次亮屏显示时间"); break;
        case CETimeDisplayModeCountOnly: NSLog(@"直接显示计数"); break;
        case CETimeDisplayModeAfterTenMinutes: NSLog(@"熄屏满 10 分钟后显示时间"); break;
    }
}
```

**示例结果**　若读到 `mode = 3`，连续熄屏 9 分钟后亮屏显示计数，连续熄屏满 10 分钟后亮屏显示时间。

#### DataType 180  五次礼拜时间和开关

**协议类型**　`DATA_TYPE_PRAYER_TIME` (180 / 0xB4)

**用途**　读取礼拜时间和开关。设备把 30 个日期槽位分成 6 组，每组 5 个。SDK 每收到一组有效数据就发送一次 `CEProductK6ReceiveDataNoticeKey` 通知。Demo 在 `receivePrayerGroup:type:` 中收齐同一版本的 6 组后展示完整日程。 [查看设置与返回字段对照](#fields-180)

**返回字段**　从 `notification.userInfo[@"Data"]` 取出当前组。`groupIndex` 为 1–6，`groupCount` 为 6，`tableVersion` 是表版本，`status` 表示校时和存储状态。`records` 只包含本组已使用的日期，空数组也算收到一组。

```objc
- (void)handleReport180:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    if ([info[@"DataType"] integerValue] != DATA_TYPE_PRAYER_TIME) return;
    NSDictionary *group = info[@"Data"];
    if (!group[@"records"]) return;
    NSLog(@"表版本 %@，第 %@/%@ 组", group[@"tableVersion"], group[@"groupIndex"], group[@"groupCount"]);
    for (NSDictionary *day in group[@"records"]) {
        NSArray *minutes = day[@"minutes"];
        if (minutes.count != 5 || minutes[0] == NSNull.null) continue;
        NSInteger fajr = [minutes[0] integerValue];
        BOOL on = ([day[@"enabledMask"] integerValue] & CEPrayerMaskFajr) != 0;
        NSLog(@"%@-%@-%@ 晨礼 %02ld:%02ld %@", day[@"year"], day[@"month"],
              day[@"day"], (long)(fajr / 60), (long)(fajr % 60), on ? @"已开启" : @"已关闭");
    }
}
```

**示例结果**　本例的 `minutes[0] = 330`、`minutes[4] = 1175` 分别表示晨礼 05:30 和宵礼 19:35。新建当天的 `enabledMask = 0x00`。用 181 开启晨礼后，再查 180，`enabledMask = 0x01`。

#### DataType 181  五次礼拜开关

**协议类型**　`DATA_TYPE_PRAYER_SWITCH` (181 / 0xB5)

**用途**　读取每日开关。设备把 30 个日期槽位分成 3 组，每组 10 个。SDK 每收到一组有效数据就发送一次 `CEProductK6ReceiveDataNoticeKey` 通知。Demo 收齐同一版本的 3 组后展示完整开关列表。 [查看设置与返回字段对照](#fields-181)

**返回字段**　从 `notification.userInfo[@"Data"]` 读取 `groupIndex`（1–3）、`groupCount`（3）、`tableVersion`、`status` 和 `records`。空数组也算收到一组。每条记录含年月日、已设时间的场次 `validMask` 和已开启的场次 `enabledMask`。低五位依次对应晨、晌、晡、昏、宵礼，不含 `minutes`。

```objc
- (void)handleReport181:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    if ([info[@"DataType"] integerValue] != DATA_TYPE_PRAYER_SWITCH) return;
    NSDictionary *group = info[@"Data"];
    if (!group[@"records"]) return;
    NSLog(@"表版本 %@，第 %@/%@ 组", group[@"tableVersion"], group[@"groupIndex"], group[@"groupCount"]);
    for (NSDictionary *day in group[@"records"]) {
        BOOL valid = ([day[@"validMask"] integerValue] & CEPrayerMaskIsha) != 0;
        BOOL enabled = ([day[@"enabledMask"] integerValue] & CEPrayerMaskIsha) != 0;
        NSLog(@"宵礼 %@", !valid ? @"未设置" : (enabled ? @"已开启" : @"已关闭"));
    }
}
```

**示例结果**　晨礼与宵礼均已设置时间，`validMask = 0x11`。仅开启晨礼时，`enabledMask = 0x01`，示例中的宵礼显示为已关闭。

#### DataType 182  自动熄屏时间

**协议类型**　`DATA_TYPE_AUTO_SCREEN_OFF_TIME` (182 / 0xB6)

**用途**　在 `CEProductK6ReceiveDataNoticeKey` 通知中读取设备保存的秒数。 [查看设置与返回字段对照](#fields-182)

```objc
- (void)handleReport182:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    if ([info[@"DataType"] integerValue] != DATA_TYPE_AUTO_SCREEN_OFF_TIME) return;
    NSDictionary *data = info[@"Data"];
    NSNumber *seconds = data[@"seconds"];
    if (seconds) NSLog(@"自动熄屏时间 %@ 秒", seconds);
}
```

**示例结果**　`seconds = 30` 表示最后一次有效触摸计数后，设备等待 30 秒再熄屏。

#### DataType 183  历史计数

**协议类型**　`DATA_TYPE_COUNTER_HISTORY` (183 / 0xB7)

**用途**　接收每段新增次数并按记录发生时间统计。查询和重连补传都会进入此通知。请在连接前注册，关闭功能页后仍要处理。 [查看上报与回复参数](#fields-183)

| 通知字段 | 含义 | 处理方式 |
| --- | --- | --- |
| `userInfo[@"deviceID"]` | 当前外设的 Core Bluetooth UUID 字符串 | 在本机与记录编号组成唯一键，用于去重 |
| `Data.isEnd` | `YES` 表示本批结束 | 结束时不保存、不回复 |
| `Data.recordId` | 无符号 32 位，正常记录非零 | 保留完整编号，不转为有符号 32 位 |
| `Data.timestamp` | 无符号 32 位，从 1970 年当地零点起的秒数 | 已含时区，按零偏移取年月日。0 表示日期未知 |
| `Data.count` | 无符号 16 位，1–65535 | 只累加本段新增次数，同一轮清零可能有多段 |

**解析示例**　以下使用 Demo 的 `CounterHistoryStore.h`。连接会话的标识及保存队列由 App 管理。示例中的 `session` 是接收时的连接代次，每次断开时递增。请参考 Demo 的 `DataReceiver.m`，避免在下一次连接中回复旧请求。

```objc
- (void)handleReport183:(NSNotification *)notification {
    NSDictionary *record = K6ReportData(notification, DATA_TYPE_COUNTER_HISTORY);
    NSString *deviceID = notification.userInfo[@"deviceID"];
    CEProductK6 *device = CEProductK6.shareInstance;
    if (!record[@"isEnd"] || device.status != ProductStatus_completed ||
        ![device.peripheral.identifier.UUIDString isEqualToString:deviceID]) return;
    // 此处可标记本次连接支持历史同步，包括只收到结束通知的情况。
    if ([record[@"isEnd"] boolValue]) return;

    NSUInteger session = self.historySession;
    dispatch_async(self.historyQueue, ^{
        CounterHistorySaveResult status =
            [CounterHistoryStore saveRecord:record forDeviceID:deviceID];
        BOOL saved = status == CounterHistorySaved || status == CounterHistoryDuplicate;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.historySession != session || device.status != ProductStatus_completed ||
                ![device.peripheral.identifier.UUIDString isEqualToString:deviceID]) return;
            [self replyToCounterHistory:record saved:saved];
        });
    });
}
```

**存储与统计**　Demo 在 Application Support 的 `CounterHistory.sqlite` 中用设备标识和记录编号去重。新记录和待上传标记在同一事务中提交，失败时回滚。同编号、不同内容的记录另存到 `conflicts`。Demo 只演示本地保存。接入云端时，使用可跨手机识别同一戒指的稳定设备标识，并在服务端对该标识与记录编号再次去重。

**Demo 操作**　点「查看历史统计（183）」（View History Statistics）。页面展示最近 7 个有记录的日、周、月时段，周一为每周第一天，累计包含所有时段。时间戳为 0 的记录单列「日期未知」，只加入总数。不要使用手机收到补传的时间替代发生时间。

**核对示例**　离线计 500 次，按模式 02 清零，再计 200 次。重连后，163 当前值为 200，183 新增累计 700。重复补传仍为 700。跨日、显示从 99999 回到 0、清零或重启都不能删除既有历史。177 只保留清零前快照。升级前若用 177 做过统计，请保留旧基数并核对交接时间，两套编号不能直接对应。

#### DataType 250  设备固件日志

**协议类型**　`DATA_TYPE_DLOG_DATA` (250 / 0xFA)

**用途**　按收到的包读取固件日志，供问题排查。

**字段说明**

- `Data.logInfos` 是字符串数组。每项有 16 个大写十六进制字符，按原顺序表示一条 8 字节记录。保存字符串时保留前导零。
- `Data.curItemCount` 是当前包的记录数，`Data.remainItemCount` 是固件上报的剩余记录数。遍历本包实际收到的 `logInfos`。

**解析示例**

```objc
- (void)handleReport250:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_DLOG_DATA);
    if (!data) return;

    NSArray<NSString *> *items = data[@"logInfos"];
    for (NSString *record in items) {
        NSLog(@"Log record: %@", record);
    }
}
```

**示例结果**　例如 `0001020304050607` 是一条完整的 8 字节记录。

#### DataType 23  硬件信息

**协议类型**　`DATA_TYPE_HARDWARE_INFO` (23 / 0x17)

**用途**　查看固件报告的设备类别和 OTA 分包大小。

**字段说明**

- `Data.ota_pack_size` 是固件报告的 OTA 分包大小，单位为字节。大于 0 表示固件提供了此值。
- `Data.device_type` 的 0、1、2 分别表示戒指、手链和手表。旧固件省略该字段时 SDK 也会返回 0，识别时结合设备型号。

**解析示例**

```objc
- (void)handleReport23:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_HARDWARE_INFO);
    if (!data) return;

    NSNumber *packetSize = data[@"ota_pack_size"];
    NSNumber *deviceType = data[@"device_type"];
    if (packetSize.unsignedIntegerValue > 0) {
        NSLog(@"OTA packet size: %@ bytes", packetSize);
    }
    NSLog(@"Reported device type: %@", deviceType);
}
```

**示例结果**　例如 `ota_pack_size` 为 1024，表示固件报告的 OTA 分包大小为 1024 字节。
