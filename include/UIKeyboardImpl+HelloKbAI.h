#pragma once
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// 在 UIKeyboardImpl 声明后引入。调用前检查当前进程是否已加载对应方法。
@interface UIKeyboardImpl (HelloKbAI)
- (void)sendTextToAI:(NSString *)text prompt:(NSString * _Nullable)prompt;
- (void)sendImageToAI:(UIImage *)image prompt:(NSString * _Nullable)prompt;
- (void)showTokenSelectionPopup:(NSString *)text;
- (void)performCopyTokenActionWithText:(NSString *)text actionIndex:(NSInteger)actionIndex;
@end

NS_ASSUME_NONNULL_END
