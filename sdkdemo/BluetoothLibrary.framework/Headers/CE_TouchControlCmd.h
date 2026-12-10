//
//  CE_TouchControlCmd.h
//  CLBluetoothModule
//
//  Created by coolwear0808 on 17/07/2026.
//

#import <BluetoothLibrary/CE_Cmd.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, TouchControl_type) {
    Touch_CTRL_TYPE_NONE,
    Touch_CTRL_TYPE_TIKTOK,  // 短视频
    Touch_CTRL_TYPE_MUSIC,  // 音乐
    Touch_CTRL_TYPE_READER, // 阅读
    Touch_CTRL_TYPE_PHOTO,  // 拍照
    Touch_CTRL_TYPE_TELEPHONE, // 电话
    Touch_CTRL_TYPE_MAX
};


@interface CE_TouchControlCmd : CE_Cmd

@property (nonatomic, assign) TouchControl_type type;

@end

NS_ASSUME_NONNULL_END
