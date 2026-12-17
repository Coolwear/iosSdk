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
	hight:	//身高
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

	items:			//内部字段
	customer_id:	//内部字段
	customer_id_h:	//内部字段
	picture_id:		//内部字段
	font_id:		//内部字段
	code_id:		//内部字段
	hardware_id:	//内部字段
	ID:				//客户id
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

把下面的方法加到已接入 SDK 的控制器。导入 <BluetoothLibrary/BluetoothLibrary.h>。页面开始接收数据时调用 observeNewCommandData，离开页面时调用 stopObservingNewCommandData。每个指令示例都在同一个控制器里调用 sendNewCommand:。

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

### 设置振动参数

**SDK 接口**　`CE_SyncVibrationConfigCmd` (174 / 0xAE)

**用途**　一次设置振动强度、重复次数、每次振动时长和两次振动之间的停顿。只需调整马达强弱时可用 171。

**参数**

- `strengthLevel` 为 1 弱、2 中、3 强。`repeatCount` 为 1–20 次。
- `durationMs` 为 150–10000 毫秒，`pauseMs` 为 0–1000 毫秒。任一参数越界时，初始化方法返回 `nil`。

**调用示例**

```objc
- (void)setVibrationConfig {
    CE_SyncVibrationConfigCmd *cmd = [[CE_SyncVibrationConfigCmd alloc]
        initWithStrengthLevel:3 repeatCount:5 durationMs:500 pauseMs:400];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　`complete` 成功后读取 174，核对设备是否已保存强档、重复 5 次、每次振动 500 毫秒、停顿 400 毫秒。

**Demo 操作**　点「设置振动参数」（Set Vibration Configuration），依次填入 3、5、500、400，点「应用」。

### 读取振动参数

**SDK 接口**　`CE_RequestVibrationConfigCmd` (174 / 0xAE)

**用途**　进入振动设置页时，读取设备当前保存的振动参数。

**参数**　无需参数。SDK 自动处理产品编号和命令包头。

**调用示例**

```objc
- (void)readVibrationConfig {
    [self sendNewCommand:[CE_RequestVibrationConfigCmd new]];
}
```

**结果怎么看**　从 DataType 174 通知的 `Data` 读取 `version`、`strengthLevel`、`repeatCount`、`durationMs` 和 `pauseMs`。解析见下文「DataType 174 振动参数」。

**Demo 操作**　点「读取振动参数」（Read Vibration Configuration），在「响应数据」查看 174。

### 设置周期振动提醒

**SDK 接口**　`CE_SyncPeriodicVibrationReminderCmd` (175 / 0xAF)

**用途**　按固定的时间间隔提醒用户。关闭提醒时，设备仍会保存本次传入的间隔。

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

### 设置计数器重置模式

**SDK 接口**　`CE_SyncCounterResetModeCmd` (176 / 0xB0)

**用途**　选择念珠计数器长按 5 秒清零时是否需要连接 App。设置模式本身不会清零。

**参数**　`mode` 仅接受以下两种枚举值，其他值会让初始化方法返回 `nil`。

- `CECounterResetModeWithApp`（1，需要 App）仅在连接 App 时允许长按清零。请先接入下文「DataType 177 计数保存请求」，保存清零前的计数。
- `CECounterResetModeWithoutApp`（2，无需 App，默认）允许直接长按清零。未同步的计数会丢失。

**调用示例**

```objc
- (void)requireAppForCounterReset {
    CE_SyncCounterResetModeCmd *cmd = [[CE_SyncCounterResetModeCmd alloc]
        initWithMode:CECounterResetModeWithApp];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　`complete` 成功后读回 176，示例应返回 `Data.resetMode = 1`。长按时的计数保存请求由设备另行上报 177。

**Demo 操作**　点「设置计数器重置模式」（Set Counter Reset Mode），选择「需要 App」（With App）。只验证模式时，直接读回即可，无需长按设备。

### 读取计数器重置模式

**SDK 接口**　`CE_RequestCounterResetModeCmd` (176 / 0xB0)

**用途**　确认当前是否允许用户在断开 App 连接时长按清零。

**参数**　无需参数。

**调用示例**

```objc
- (void)readCounterResetMode {
    [self sendNewCommand:[CE_RequestCounterResetModeCmd new]];
}
```

**结果怎么看**　从 DataType 176 通知读取 `Data.resetMode`。1 表示需要 App，2 表示无需 App。解析见下文「DataType 176 计数器重置模式」。

**Demo 操作**　点「读取计数器重置模式」（Read Counter Reset Mode），在「响应数据」查看 176。

### 回复计数保存结果

**SDK 接口**　`CE_SyncCounterSaveResultCmd` (177 / 0xB1)

**用途**　K88 在清零前上报 177。SDK 自动发送的 `34 B1` 只确认收到请求。App 处理完本次存储后，还要发送 `31 B1` 告知设备保存结果。177 没有查询命令。

**参数**　将设备上报的 `roundNumber` 和 `requestNumber` 原样传回。`success` 按实际写入结果传值，保存成功传 `YES`，保存失败传 `NO`。SDK 生成 7 字节数据，前 4 字节为轮次编号、随后 2 字节为请求编号，均为小端序。末字节 `01` 表示成功，`02` 表示失败。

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

**回复时限**　K88 从发出 177 保存请求起等待 **3 秒**，保存和蓝牙传输都占用这段时间。SDK 自动发送的 `34 B1` 只确认收包，不会代 App 回复保存结果。

**Demo 操作**　Demo 将计数写入 Application Support 后，请立即点击「发送保存成功（177）」或响应区的蓝色按钮，发送 7 字节的 `31 B1` 成功回复。设备在 3 秒内收到 `01` 才会清零。收到 `02` 或超时，设备保留原计数。超时后仍可点击，SDK 不拦截迟到的回复。请以 163 上报的计数 `0` 确认清零。

写入失败时 Demo 自动回复失败（`02`）。新请求会替换上一次待回复的请求。已回复、无待回复请求或断开连接时，点击不会发送成功回复。「查看已保存计数（177）」只读本地历史记录。

### 设置计数振动

**SDK 接口**　`CE_SyncCounterVibrationConfigCmd` (178 / 0xB2)

**用途**　按累计次数触发振动。178 的间隔按次数计算，需要按分钟提醒时请使用 175。切换模式时保留当前计数，自定义间隔从设置成功后的下一次按键开始累计。

**参数**　用 `mode` 选择模式，`interval` 的单位为次。模式与间隔不匹配时，初始化方法返回 `nil`。

- `CECounterVibrationModeDefault`（0）搭配 `interval = 0`。每 100 次循环，在第 33、66、99、100 次各振动 3 次。
- `CECounterVibrationModeCustom`（1）搭配 1–99999 次的间隔。每累计指定次数，设备振动 3 次。

**调用示例**

```objc
- (void)setCustomCounterVibration {
    CE_SyncCounterVibrationConfigCmd *cmd =
        [[CE_SyncCounterVibrationConfigCmd alloc]
            initWithMode:CECounterVibrationModeCustom interval:33];
    if (cmd) [self sendNewCommand:cmd];
}

- (void)restoreDefaultCounterVibration {
    CE_SyncCounterVibrationConfigCmd *cmd =
        [[CE_SyncCounterVibrationConfigCmd alloc]
            initWithMode:CECounterVibrationModeDefault interval:0];
    if (cmd) [self sendNewCommand:cmd];
}
```

**结果怎么看**　两种示例任选一种执行。设置成功后读回 178，自定义示例应返回 `mode = 1`、`interval = 33`，恢复默认后两个值均为 0。

**Demo 操作**　点「设置计数振动」（Set Counter Vibration），填入 33 并选「自定义模式」，或选「默认模式」恢复默认。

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

**结果怎么看**　K88 的 `34 B2` 仅确认查询指令。请继续监听 178，收到 `33 B2` 的 5 字节配置后再读取 `Data.mode` 和 `Data.interval`。默认模式（0）返回 0，自定义模式（1）返回间隔次数（1–99999 次）。解析见下文「DataType 178 计数振动」。

**Demo 操作**　点「读取计数振动」（Read Counter Vibration），在「响应数据」查看 178。

### 怎么看新增设备上报

在 Demo 的「响应数据」里先看 DataType，再按下面的小节找同一个编号。应用从 CEProductK6ReceiveDataNoticeKey 的通知中读取 userInfo。外层的 Data 是业务字典，文中的 Data.data 是这个字典里的 data 字段。

Objective-C 示例共用下面的取值函数。把它放在控制器 .m 文件的 @implementation 之前。各节的 handleReport 方法放在 @implementation 内，在已有的接收通知方法里调用需要的处理方法。例如收到亮屏状态时调用 [self handleReport49:notification]。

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
- `type` 的低七位是运动类型，最高位是 GPS 标志。使用 `type & 0x7F` 读取运动类型，使用 `(type & 0x80) != 0` 读 GPS 标志。`pad_byte` 为保留字段。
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
- `type` 的低七位是运动类型，最高位是 GPS 标志。`pad_byte` 为保留字段。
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

**用途**　设备报告当前触控模式时，用这条通知更新触控设置页。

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

**用途**　设备上报亮度档位时，用这条通知更新亮度设置页。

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

**用途**　设备上报马达振动档位时，用这条通知更新设置页。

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

**用途**　设备上报夜间模式设置时，用这条通知同步开关和时间段。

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

**用途**　发送 `CE_RequestDrugUseAlarmInfoCmd` 后，从这条通知读取设备当前保存的服药计划。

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

**用途**　发送 `CE_RequestNewAlarmInfoCmd` 后，逐条接收设备闹钟。每收到一条，就按槽位更新对应记录。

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

**用途**　展示当前正在响铃的闹钟。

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

**用途**　发送 `CE_RequestNewAlarmSettingCmd` 后，用这条通知刷新设备的全局提醒设置。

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

**用途**　发送 `YD_RequestMuslimPrayerAlarmCmd` 后，用这条通知读取完整配置。提醒触发事件由 DataType 173 上报。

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

- 固件的触发包可以为空。空包也是一次提醒事件，SDK 会在 `Data` 中返回 `isOpen` 为 1。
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

**用途**　发送 `CE_RequestVibrationConfigCmd` 后，用设备返回的参数更新振动设置页。

**字段说明**

- `Data.version` 为协议版本，当前为 2。
- `Data.strengthLevel` 为 1 弱、2 中、3 强。`Data.repeatCount` 为重复次数，范围 1–20。
- `Data.durationMs` 为每次振动时长，`Data.pauseMs` 为停顿时长，单位均为毫秒。

**解析示例**

```objc
- (void)handleReport174:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_VIBRATION_CONFIG);
    if (!data[@"version"]) return;
    NSLog(@"版本 %@，强度 %@，重复 %@ 次，振动 %@ ms，停顿 %@ ms",
          data[@"version"], data[@"strengthLevel"], data[@"repeatCount"],
          data[@"durationMs"], data[@"pauseMs"]);
}
```

**示例结果**　依次收到 2、3、5、500、400，表示协议版本 2，强档，重复 5 次，每次振动 500 毫秒，停顿 400 毫秒。

#### DataType 175  周期振动提醒

**协议类型**　`DATA_TYPE_PERIODIC_VIBRATION_REMINDER` (175 / 0xAF)

**用途**　发送 `CE_RequestPeriodicVibrationReminderCmd` 后，刷新提醒开关和已保存的时间间隔。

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

**示例结果**　`isOpen = 0`、`intervalMinutes = 60` 表示提醒已关闭，设备保留 60 分钟的间隔。

#### DataType 176  计数器重置模式

**协议类型**　`DATA_TYPE_COUNTER_RESET_MODE` (176 / 0xB0)

**用途**　发送 `CE_RequestCounterResetModeCmd` 后，确认长按清零所需的连接条件。

**字段说明**

- `Data.resetMode` 为 1 时需要连接 App，为 2 时可直接长按清零。

**解析示例**

```objc
- (void)handleReport176:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(notification, DATA_TYPE_COUNTER_RESET_MODE);
    NSNumber *mode = data[@"resetMode"];
    if (!mode) return;
    NSLog(@"重置计数器%@",
          mode.integerValue == CECounterResetModeWithApp ? @"需要 App" : @"无需 App");
}
```

**示例结果**　`resetMode = 1` 时，设备长按清零前会向已连接的 App 发送保存请求（177）。

#### DataType 177  计数保存请求

**协议类型**　`DATA_TYPE_COUNTER_SAVE_REQUEST` (177 / 0xB1)

**用途**　将 176 设为「需要 App」后，保持 K88 连接，长按设备 5 秒，设备主动上报清零前的计数。SDK 自动回复接收应答 `34 B1`。App 必须先保存计数，再按实际结果回复 `31 B1`。

**接入时机**　在连接期间持续监听 `CEProductK6ReceiveDataNoticeKey`，避免关闭设置页后漏收请求。在前文的 `receiveNewCommandData:` 中调用 `[self handleReport177:notification]`。已有 Demo 接收逻辑时，避免重复注册处理同一请求。

**字段说明**　请求共 10 字节，多字节整数使用小端序。SDK 已将各字段解析为 `NSNumber`。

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

**示例结果**　设备上报 `01 00 00 00 02 00 58 00 00 00`，表示第 1 轮第 2 次请求，清零前计数为 88。保存成功时回复数据为 `01 00 00 00 02 00 01`，保存失败时为 `01 00 00 00 02 00 02`。

**Demo 操作**　用可丢弃的计数测试。将 176 设为「需要 App」并保持连接，长按设备 5 秒。K88 发出 177 后只等 **3 秒**。看到本地保存提示后立即点击「发送保存成功（177）」。若不点击，设备超时后保留原计数，Demo 也保留本地记录。

#### DataType 178  计数振动

**协议类型**　`DATA_TYPE_COUNTER_VIBRATION_CONFIG` (178 / 0xB2)

**用途**　发送 `CE_RequestCounterVibrationConfigCmd` 后，确认当前使用的计数振动规则。

**字段说明**

- `Data.mode` 为 0 默认、1 自定义。
- `Data.interval` 的单位为次，默认模式返回 0，自定义模式返回 1–99999 次。按分钟提醒的间隔请读取 175 的 `Data.intervalMinutes`。

**解析示例**

```objc
- (void)handleReport178:(NSNotification *)notification {
    NSDictionary *data = K6ReportData(
        notification, DATA_TYPE_COUNTER_VIBRATION_CONFIG);
    if (!data[@"mode"] || !data[@"interval"]) return;
    if ([data[@"mode"] integerValue] == CECounterVibrationModeDefault) {
        NSLog(@"默认模式，每 100 次循环");
    } else {
        NSLog(@"自定义模式，每计数 %@ 次振动 3 次", data[@"interval"]);
    }
}
```

**示例结果**　`mode = 1`、`interval = 33` 表示每累计 33 次振动 3 次。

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
