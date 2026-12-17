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

// 仅在用户主动选择分词时，传入应用已确认可处理的普通文本编辑器。
// 保留焦点和原文，用户可以在 HelloKbAI 弹窗中选择是否替换。
void ExampleSelectWordsInEditor(UITextView *editor) {
    if (!NSThread.isMainThread || !editor.isFirstResponder || !editor.isEditable ||
        editor.markedTextRange || editor.isSecureTextEntry) return;
    UITextContentType type = editor.textContentType;
    if ([type isEqualToString:UITextContentTypePassword] ||
        [type isEqualToString:UITextContentTypeNewPassword] ||
        [type isEqualToString:UITextContentTypeOneTimeCode] ||
        [type isEqualToString:UITextContentTypeCreditCardNumber]) return;

    UITextRange *selection = editor.selectedTextRange;
    if (!selection) return;
    NSString *source = selection.isEmpty ? editor.text : [editor textInRange:selection];
    if (source.length) ExampleSelectWords(source);
}

void ExampleRunPreset(NSString *text, NSInteger actionIndex) {
    UIKeyboardImpl *kb = ExampleKeyboard();
    if ([kb respondsToSelector:@selector(performCopyTokenActionWithText:actionIndex:)]) {
        [kb performCopyTokenActionWithText:text actionIndex:actionIndex];
    }
}
