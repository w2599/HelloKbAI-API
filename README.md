# HelloKbAI 公开接口

这份指南面向 iOS 插件开发者。你可以给 HelloKbAI 的两种截图工具栏添加按钮，从其他进程打开截图界面，或使用当前进程的键盘实例处理文本和图片。

| 想实现的功能 | 调用位置 | 可直接使用的示例 |
| --- | --- | --- |
| [在全屏底栏或选区工具栏添加按钮](#截图按钮) | SpringBoard 主线程 | [复制图片尺寸](examples/ScreenshotButtons.m) |
| [打开截图选区](#触发截图) | 可发送 Darwin 通知的进程 | [发送通知](examples/OpenScreenshot.m) |
| [发送文本或图片给 AI](#文本和图片请求) | 已加载 HelloKbAI 的当前进程 | [翻译、图片取字](examples/KeyboardActions.m) |
| [显示分词弹窗或使用预设](#分词与预设) | 已加载 HelloKbAI 的当前进程 | [分词、调用预设](examples/KeyboardActions.m) |
| [将结果替换到原选区或输入框全文](#替换输入框内容) | 应用内，原输入框仍在编辑 | [对选区或全文分词](examples/KeyboardActions.m) |

普通版和 Havoc 版使用相同的公开名称。各功能沿用用户的 HelloKbAI 授权和设置。接入时先检查类和方法是否可用，方便兼容旧版本。示例使用 Objective-C、ARC 和 iOS 14 及以上版本的 UIKit。

## 截图按钮

**最快的试用方式**是将 [HelloKbAIScreenshotButtons.h](include/HelloKbAIScreenshotButtons.h) 和 [ScreenshotButtons.m](examples/ScreenshotButtons.m) 加入运行在 SpringBoard 的插件工程，将 `include` 加到头文件搜索路径。无需链接 HelloKbAI。示例会在两处添加尺子图标，点击后只把图片的像素尺寸写到剪贴板。

1. 开启 HelloKbAI 的「全屏截图按钮」后打开截图界面，直接点击底栏尺子图标，粘贴结果类似「全屏 1170 × 2532 px」。
2. 再次打开截图界面，框选一块区域，拖动边缘调整大小，点击选区工具栏的尺子图标。粘贴结果对应最后一次调整后的选区。
3. 关闭「全屏截图按钮」后，选区工具栏仍可使用。

### 注册按钮

在 SpringBoard 加载插件后，从主线程调用下面的代码。完整示例包含初始化和注销逻辑。

```objc
#import "HelloKbAIScreenshotButtons.h"

BOOL RegisterMyButton(void) {
    Class api = NSClassFromString(@"HelloKbAIScreenshotButtons");
    if (![api respondsToSelector:@selector(registerButtonWithIdentifier:title:image:locations:handler:)]) {
        return NO;
    }
    return [api registerButtonWithIdentifier:@"org.example.myplugin.copy"
                                        title:@"复制图片"
                                        image:[UIImage systemImageNamed:@"doc.on.doc"]
                                    locations:HelloKbAIScreenshotBoth
                                      handler:^(UIImage *image, HelloKbAIScreenshotLocation location) {
        UIPasteboard.generalPasteboard.image = image;
    }];
}
```

| 参数 | 类型 | 用途 |
| --- | --- | --- |
| `identifier` | `NSString *` | 按钮的唯一标识，建议使用插件包名加动作名。每个动作使用不同标识 |
| `title` | `NSString *` | 辅助功能读出的名称。工具栏上显示图标 |
| `image` | `UIImage *` | SF Symbol 或自定义图标。彩色图片可用 `UIImageRenderingModeAlwaysOriginal` 保留原色 |
| `locations` | `HelloKbAIScreenshotLocation` | 选择按钮出现的位置，见下表 |
| `handler` | `HelloKbAIScreenshotHandler` | 点击后接收图片和实际位置的回调 |

| `locations` | 值 | 出现位置 | 回调收到的图片 |
| --- | --- | --- | --- |
| `HelloKbAIScreenshotFullScreen` | 1 | 已开启「全屏截图按钮」，尚未框选时的底栏 | 整张截图 |
| `HelloKbAIScreenshotSelection` | 2 | 确认选区后的一排按钮 | 点击时最新选区的裁剪图 |
| `HelloKbAIScreenshotBoth` | 3 | 以上两处 | 取决于用户点击的位置 |

**注册结果**为 `BOOL`。在后台线程注册、标识或名称为空、缺少图标或回调、位置为零或包含未知位时返回 `NO`。使用较新的 SF Symbol 时，建议提供低版本可用的备用图标。

**回调时机**为用户点击该按钮并取得图片后。HelloKbAI 按内置「复制图片」的方式处理方向，先关闭截图界面，再在主线程执行回调。回调的 `location` 只会是 1 或 2。取消、取图失败或点击别的按钮时不会收到图片。耗时操作请转到后台执行。

**排列与刷新**遵循注册顺序。第三方按钮排在内置动作之后，关闭键保留在用户设置的一侧。按钮过多时左右滑动即可查看。相同标识再次注册会整体更新图标、位置和回调，保留原顺序。想让两个位置显示不同图标时，请用不同标识分别注册。

**HelloMarkup 的「标记」按钮**使用专用标识 `cn.zqbb.hellomarkup`。其他插件请使用自己的标识，避免覆盖它。全屏和选区工具栏只在 HelloMarkup 为相应位置注册后显示「标记」，并沿用用户设置的排序和自定义图标。「图片触发 → 添加截图标记」会打开 Sileo 中的 HelloMarkup 安装页，无需另开标记开关。

### 注销按钮

在主线程用原标识注销。已打开的工具栏在下次创建时更新，注销或替换后旧按钮立即停止响应。

```objc
void RemoveMyButton(void) {
    Class api = NSClassFromString(@"HelloKbAIScreenshotButtons");
    if ([api respondsToSelector:@selector(unregisterButtonWithIdentifier:)]) {
        [api unregisterButtonWithIdentifier:@"org.example.myplugin.copy"];
    }
}
```

注册只在当前 SpringBoard 进程内有效。每次进程启动后都要注册。HelloKbAI 会持有图标和回调，回调中使用控制器时可通过弱引用避免延长其生命周期。

## 触发截图

其他进程可以发送 Darwin 通知打开 HelloKbAI 截图选区。调用方无需加载 HelloKbAI，也无需安装 Snapper3。

```objc
#include <notify.h>

uint32_t OpenScreenshot(void) {
    return notify_post("cn.zqbb.hello.keyboard.ai.screenshot.notif");
}
```

- SpringBoard 需要已加载 HelloKbAI 并完成窗口初始化。无需开启「自己的截图」或硬件截图接管。已显示选区时不会再打开第二个。
- 同名分布式通知也可使用，`object` 和 `userInfo` 均可传 `NULL`。普通的进程内 `NSNotificationCenter` 无法跨进程触发。
- `notify_post` 返回值仅表示通知提交情况。此接口只打开交互界面，不会自动保存、发送 AI 请求或返回截图。若要处理图片，请使用上面的[截图按钮](#截图按钮)。

## 键盘接口

以下四个方法都由当前进程中已加载的 HelloKbAI 提供。引入 [UIKeyboardImpl+HelloKbAI.h](include/UIKeyboardImpl+HelloKbAI.h) 前需先声明 `UIKeyboardImpl`。工程中已有声明时直接使用即可。

```objc
#import <UIKit/UIKit.h>

@interface UIKeyboardImpl : UIView
+ (instancetype)sharedInstance;
@end
#import "UIKeyboardImpl+HelloKbAI.h"

static UIKeyboardImpl *Keyboard(void) {
    Class cls = NSClassFromString(@"UIKeyboardImpl");
    if (![cls respondsToSelector:@selector(sharedInstance)]) return nil;
    return [cls sharedInstance];
}
```

### 文本和图片请求

在按钮点击等事件中选择一个方法调用。两个方法均直接发起请求，跳过预设选择，使用用户已配置的接口、模型和流式设置。结果显示在 HelloKbAI 弹窗中，没有结果回调。新请求会取消上一条请求。

```objc
UIKeyboardImpl *kb = Keyboard();
if ([kb respondsToSelector:@selector(sendTextToAI:prompt:)]) {
    [kb sendTextToAI:@"How are you?" prompt:@"翻译成中文，只输出译文。"];
}
```

```objc
// image 为实际的 UIImage，例如用户点击截图按钮后收到的图片。
UIKeyboardImpl *kb = Keyboard();
if ([kb respondsToSelector:@selector(sendImageToAI:prompt:)]) {
    [kb sendImageToAI:image prompt:@"提取图片中的文字，保留段落。"];
}
```

| 方法 | 输入与模型 | `prompt` 为 `nil` 时 |
| --- | --- | --- |
| `sendTextToAI:prompt:` | 非空 `NSString`，使用当前文本模型 | 使用通用助手提示词 |
| `sendImageToAI:prompt:` | `UIImage`，使用图片模型，按 0.9 质量编码为 JPEG | 中文环境使用「看图说话」，英文环境使用 `Describe the image.` |

两个方法都支持从后台线程调用，界面操作会转到主线程。提示词传空字符串时保留空字符串。空文本、类型不匹配或无法编码的图片会被忽略。图片请求不依赖 Snapper3 的图片模式开关。

### 分词与预设

建议在主线程传入非空文本。要让用户直接选词，可使用分词弹窗。

```objc
UIKeyboardImpl *kb = Keyboard();
if ([kb respondsToSelector:@selector(showTokenSelectionPopup:)]) {
    [kb showTokenSelectionPopup:@"选择想要复制的词语"];
}
```

要让用户选择预设，或按当前预设顺序执行指定动作，可使用以下方法。

```objc
UIKeyboardImpl *kb = Keyboard();
if ([kb respondsToSelector:@selector(performCopyTokenActionWithText:actionIndex:)]) {
    [kb performCopyTokenActionWithText:@"需要处理的文本" actionIndex:2];
}
```

| `actionIndex` | 行为 |
| --- | --- |
| 小于等于 0 | 不执行动作 |
| 1 | 弹出预设选择菜单 |
| 2 | 执行当前列表的第一个预设 |
| 3 及以上 | 依次执行第二个及后续预设，须在已有预设范围内 |

预设顺序由用户决定。需要固定提示词时，可直接调用 `sendTextToAI:prompt:`。

### 替换输入框内容

在应用内调用 `sendTextToAI:prompt:`、`showTokenSelectionPopup:` 或 `performCopyTokenActionWithText:actionIndex:` 时，传入当前输入框的原文即可。方法签名不变。HelloKbAI 匹配到原文后会在弹窗中提供「替换」和「复制」。

| 调用时的状态 | 传入的文本 | 用户点击「替换」后的效果 |
| --- | --- | --- |
| 已选中文字 | 选区内的完整原文 | 只替换原选区，保留两侧内容 |
| 只有光标 | 输入框全文 | 替换全文 |

例如，在「我想买苹果和香蕉」中选中「苹果和香蕉」，调用 [`ExampleSelectWordsInEditor`](examples/KeyboardActions.m) 打开分词弹窗。只选「香蕉」并点「替换」，输入框就会变成「我想买香蕉」。

请保留原文中的空格和换行。HelloKbAI 只在用户点击「替换」后写入，流式回复期间不会预先清空输入框。显示结果和点击「替换」时，HelloKbAI 都会核对当前输入框、选区位置和原文。输入框已切换、原文不匹配、正在组字或输入框标为敏感时，无法替换。如果点击时目标已失效，弹窗会保留，用户仍可复制结果。

**调用方应在读取和提交文本前排除敏感输入。** HelloKbAI 的写回检查不会阻止调用方发送文本。图片请求、截图和 SpringBoard 剪贴板动作均不关联应用输入框。

## 常见问题

**注册返回 NO，或找不到类。** 确认插件在 SpringBoard 主线程调用，且安装的 HelloKbAI 版本支持截图按钮。若插件初始化早于 HelloKbAI，请在 SpringBoard 完成启动后重试。

**只看到选区按钮。** 检查「全屏截图按钮」是否打开，以及 `locations` 是否包含 `HelloKbAIScreenshotFullScreen`。注册后需重新打开截图界面。

**如何只处理选区？** 将 `locations` 设为 `HelloKbAIScreenshotSelection`，回调只会收到用户选中的区域。若按钮会将图片交给外部服务处理，请让按钮名称清楚说明其用途。
