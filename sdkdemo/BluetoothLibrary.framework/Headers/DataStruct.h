//
//  DataStruct.h
//  BluetoothLibrary
//
//  Created by kwan on 2020/9/9.
//  Copyright © 2020 kwan. All rights reserved.
//

#ifndef DataStruct_h
#define DataStruct_h

typedef struct {
    unsigned char type;          //0:未知, 1: 非孕期, 2: 孕期.
    unsigned char start_time[4];   //月经或孕期开始时间
    unsigned char day_num;      //月经持续天数
    unsigned char peroid;        //月经周期
    unsigned char remind_onoff;  //提醒总开关，0:关，1:开
    unsigned char remind_time[2]; //提醒时间, [0]:分，[1]:时
    unsigned char remind_mode_menstrual;  //月经前一天提醒，0：关，1：开
    unsigned char remind_mode_ovulation;    //排卵开始前一天提醒,0：关，1：开
    unsigned char remind_mode_ovulation_peak;//排卵日前一天提醒，0：关，1：开
    unsigned char remind_mode_end_ovulation;    //排卵结束前一天提醒，0：关，1：开
    unsigned char reserved[8];    //保留字节
} woman_stage_info_struct;

typedef struct {
    unsigned char lcd_width[2];
    unsigned char lcd_height[2];
    unsigned char RGB;
    unsigned char download_dia[2];
    unsigned char platform;
    unsigned char reserved[11];
} hardware_info_struct;

typedef struct {
    unsigned char time[4];            // Unix seconds
    unsigned char mean_rr_ms[2];      // mean NN interval, ms
    unsigned char sdnn_ms[2];         // SDNN, ms
    unsigned char rmssd_ms[2];        // RMSSD, ms
    unsigned char pnn50_pct;          // pNN50, 0~100 %
    unsigned char mean_hr_bpm;        // 60000 / mean_rr_ms
    unsigned char valid_count;        // valid NN intervals in current window
    unsigned char rejected_count;     // rejected RRI intervals in current session
    unsigned char quality;            // 0 invalid, 1 low, 2 fair, 3 good
    unsigned char flags;              // CW_HRV_METRICS_FLAG_*
} hrv_metrics_item_struct;

typedef struct {
    unsigned char  clear_flg;;
    unsigned int counter_num;
} counter_struct;


typedef struct
{
    unsigned char type;                // bit[0:6] - 运动类型; bit[7] - 是否有gps
    unsigned char pad_byte;
    unsigned char body_temp;        // 体温
    unsigned char heart_rate;        // 心率
    unsigned int  steps;            // 步数
    unsigned int  distance;            // 距离 （m）
    unsigned int  calories;            // 卡路里（0.1 千卡（大卡））
    unsigned int  start_time;        // 运动开始时间 （s）
    
} sport_monitor_realtime_data_struct;

#define SPORT_MONITOR_RECORD_SIZE 15        //运动15分钟生成一个数据（记录每分钟的数据）， 同时存储到flash中

typedef struct {
    unsigned char  body_temp_max;
    unsigned char  body_temp_avl;
    unsigned char  heart_rate_max;
    unsigned char  heart_rate_avl;
    unsigned int   steps:10;
    unsigned int   distance:10;
    unsigned int   calories:10;
} sport_monitor_dlt_data_struct;

typedef struct
{
    unsigned char  sn;                //
    unsigned char  pad_byte;
    unsigned char  type;            // bit[0:6] - 运动类型; bit[7] - 是否有gps
    unsigned char  dlt_count;        // 记录 dlt_data 的数量
    unsigned int   curr_time;        // 当前记录的开始时间
    
    sport_monitor_dlt_data_struct dlt_data[SPORT_MONITOR_RECORD_SIZE];

} sport_monitor_record_data_struct;


typedef struct {
    // 日常活跃数据
    short lam_minutes;          // 当日轻/中强度活跃分钟数
    short hourly_active_count;  // 有活动的自然小时数
    short last_active_hour;     // 上次有活动的小时
    
    // 训练负荷数据
    short training_minutes;     // 当日训练分钟数
    int training_timestamp;    //每条数据时间戳
 
    // 连续运动状态
    short continuous_state;     // 0-空闲 1-活跃 2-训练 app用不上
    short continuous_minutes;   // 连续分钟数 app用不上
    short current_hour_steps;   // 当前小时步数 app用不上
} recovery_data_struct;

#endif /* DataStruct_h */
