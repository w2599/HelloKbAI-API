#pragma once
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, HelloKbAIScreenshotLocation) {
    HelloKbAIScreenshotFullScreen = 1 << 0,
    HelloKbAIScreenshotSelection  = 1 << 1,
    HelloKbAIScreenshotBoth = HelloKbAIScreenshotFullScreen | HelloKbAIScreenshotSelection,
};

/// 用户点击后在主线程回调。location 只会是 FullScreen 或 Selection。
typedef void (^HelloKbAIScreenshotHandler)(UIImage *image, HelloKbAIScreenshotLocation location);

/// SpringBoard 主线程使用。通过 NSClassFromString(@"HelloKbAIScreenshotButtons") 获取类，无需链接插件。
@interface HelloKbAIScreenshotButtons : NSObject

/// 同一 identifier 再次注册会替换原按钮。下一次创建工具栏时显示，参数无效时返回 NO。
+ (BOOL)registerButtonWithIdentifier:(NSString *)identifier
                               title:(NSString *)title
                               image:(UIImage *)image
                           locations:(HelloKbAIScreenshotLocation)locations
                             handler:(HelloKbAIScreenshotHandler)handler;

+ (void)unregisterButtonWithIdentifier:(NSString *)identifier;

@end

NS_ASSUME_NONNULL_END
