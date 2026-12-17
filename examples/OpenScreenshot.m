#include <notify.h>

// 返回值只表示系统是否接受通知。收到通知后由用户自行操作截图界面。
uint32_t ExampleOpenScreenshot(void) {
    return notify_post("cn.zqbb.hello.keyboard.ai.screenshot.notif");
}
