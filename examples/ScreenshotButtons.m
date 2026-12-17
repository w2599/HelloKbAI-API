#import "HelloKbAIScreenshotButtons.h"

// 在自己的插件中换成唯一标识，例如插件包名加动作名。
static NSString *const SizeButtonID = @"org.example.screenshot.copy-size";

// 限 SpringBoard 主线程调用。这个示例只复制像素尺寸，不保存或上传图片。
BOOL ExampleRegisterSizeButton(void) {
    Class api = NSClassFromString(@"HelloKbAIScreenshotButtons");
    if (![api respondsToSelector:@selector(registerButtonWithIdentifier:title:image:locations:handler:)]) {
        return NO;
    }

    UIImage *icon = [UIImage systemImageNamed:@"ruler"] ?: [UIImage systemImageNamed:@"info.circle"];
    return [api registerButtonWithIdentifier:SizeButtonID
                                      title:@"复制图片尺寸"
                                      image:icon
                                  locations:HelloKbAIScreenshotBoth
                                    handler:^(UIImage *image, HelloKbAIScreenshotLocation location) {
        NSString *source = location == HelloKbAIScreenshotFullScreen ? @"全屏" : @"选区";
        UIPasteboard.generalPasteboard.string =
            [NSString stringWithFormat:@"%@ %.0f × %.0f px", source,
             image.size.width * image.scale, image.size.height * image.scale];
    }];
}

// 例如在用户关闭本插件的功能开关时调用。
void ExampleUnregisterSizeButton(void) {
    Class api = NSClassFromString(@"HelloKbAIScreenshotButtons");
    if ([api respondsToSelector:@selector(unregisterButtonWithIdentifier:)]) {
        [api unregisterButtonWithIdentifier:SizeButtonID];
    }
}

__attribute__((constructor))
static void ExampleStart(void) {
    @autoreleasepool {
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            ExampleRegisterSizeButton();
        });
    }
}
