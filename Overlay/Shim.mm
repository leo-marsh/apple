//
//  Shim.mm — 让"启动器自己把我们的界面注入进游戏"
//
//  原理：启动器会用固定文件名 dlopen 一个作弊 dylib 进游戏进程。
//       我们把那个文件名占掉（换成我们这个 dylib），
//       然后在构造函数里再把"真正的引擎"从 /var/mobile/Media 加载回来。
//
//  结果：我们的 Apple 面板出现在游戏里，原来的作弊功能照旧工作。
//

#import <Foundation/Foundation.h>
#import <dlfcn.h>

static const char *kEngineCandidates[] = {
    "/var/mobile/Media/engine_orig.dylib",
    "/var/mobile/Media/Downloads/engine_orig.dylib",
    "/var/containers/Bundle/Application/engine_orig.dylib",
    NULL
};

__attribute__((constructor))
static void AppleShimLoad(void) {
    NSLog(@"[apple-shim] entered, pid=%d", getpid());

    for (int i = 0; kEngineCandidates[i]; i++) {
        void *h = dlopen(kEngineCandidates[i], RTLD_NOW);
        if (h) {
            NSLog(@"[apple-shim] engine loaded: %s -> %p", kEngineCandidates[i], h);
            return;
        }
        NSLog(@"[apple-shim] miss %s : %s", kEngineCandidates[i], dlerror());
    }
    NSLog(@"[apple-shim] 引擎没加载到，只跑界面");
}
