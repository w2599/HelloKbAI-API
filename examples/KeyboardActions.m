#import <UIKit/UIKit.h>

// 工程中已有 UIKeyboardImpl 声明时请改用已有的头文件。
@interface UIKeyboardImpl : UIView
+ (instancetype)sharedInstance;
@end
#import "UIKeyboardImpl+HelloKbAI.h"

static UIKeyboardImpl *ExampleKeyboard(void) {
    Class cls = NSClassFromString(@"UIKeyboardImpl");
    if (![cls respondsToSelector:@selector(sharedInstance)]) return nil;
    return [cls sharedInstance];
}

// 从主线程的按钮或菜单事件中按需选择一个函数调用。
void ExampleTranslate(NSString *text) {
    UIKeyboardImpl *kb = ExampleKeyboard();
    if ([kb respondsToSelector:@selector(sendTextToAI:prompt:)]) {
        [kb sendTextToAI:text prompt:@"翻译成中文，只输出译文。"];
    }
}

void ExampleReadImage(UIImage *image) {
    UIKeyboardImpl *kb = ExampleKeyboard();
    if ([kb respondsToSelector:@selector(sendImageToAI:prompt:)]) {
        [kb sendImageToAI:image prompt:@"提取图片中的文字，保留段落。"];
    }
}

void ExampleSelectWords(NSString *text) {
    UIKeyboardImpl *kb = ExampleKeyboard();
    if ([kb respondsToSelector:@selector(showTokenSelectionPopup:)]) {
        [kb showTokenSelectionPopup:text];
    }
}

void ExampleRunPreset(NSString *text, NSInteger actionIndex) {
    UIKeyboardImpl *kb = ExampleKeyboard();
    if ([kb respondsToSelector:@selector(performCopyTokenActionWithText:actionIndex:)]) {
        [kb performCopyTokenActionWithText:text actionIndex:actionIndex];
    }
}
