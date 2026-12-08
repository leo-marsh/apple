//
//  ObjCDump.mm — 运行时类表导出（方案 B 第一步）
//
//  那个作弊 dylib 的符号被剥到 0 个已定义符号，
//  只能"让它自己把类和方法吐出来"，再从里面找功能开关。
//
//  产物：Documents/apple-dump.json
//

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static NSDictionary *APDescribeClass(Class cls) {
    NSMutableArray *methods = [NSMutableArray array];
    unsigned int mcount = 0;
    Method *mlist = class_copyMethodList(cls, &mcount);
    for (unsigned i = 0; i < mcount; i++) {
        const char *tn = method_getName(mlist[i]) ? sel_getName(method_getName(mlist[i])) : "";
        const char *te = method_getTypeEncoding(mlist[i]);
        [methods addObject:@{
            @"sel":  [NSString stringWithUTF8String:tn] ?: @"",
            @"type": te ? [NSString stringWithUTF8String:te] : @""
        }];
    }
    free(mlist);

    NSMutableArray *ivars = [NSMutableArray array];
    unsigned int icount = 0;
    Ivar *ilist = class_copyIvarList(cls, &icount);
    for (unsigned i = 0; i < icount; i++) {
        const char *in = ivar_getName(ilist[i]);
        const char *it = ivar_getTypeEncoding(ilist[i]);
        [ivars addObject:@{
            @"name": in ? [NSString stringWithUTF8String:in] : @"",
            @"type": it ? [NSString stringWithUTF8String:it] : @""
        }];
    }
    free(ilist);

    Class sup = class_getSuperclass(cls);
    return @{
        @"name":    NSStringFromClass(cls),
        @"super":   sup ? NSStringFromClass(sup) : @"",
        @"methods": methods,
        @"ivars":   ivars
    };
}

/// 导出宿主镜像内的类；prefix 为空表示全部
NSDictionary *APDumpClasses(NSString *prefix) {
    NSMutableArray *out = [NSMutableArray array];

    int count = objc_getClassList(NULL, 0);
    Class *classes = (Class *)calloc(sizeof(Class), (size_t)count);
    objc_getClassList(classes, count);

    NSString *hostPath = [NSBundle mainBundle].bundlePath ?: @"";
    for (int i = 0; i < count; i++) {
        Class c = classes[i];
        NSString *name = NSStringFromClass(c);
        if (prefix.length && ![name hasPrefix:prefix]) continue;
        if ([name hasPrefix:@"NS"] || [name hasPrefix:@"UI"] || [name hasPrefix:@"CA"] ||
            [name hasPrefix:@"__"]) continue;

        NSBundle *b = [NSBundle bundleForClass:c];
        if (b && b.bundlePath.length && ![b.bundlePath isEqualToString:hostPath]) {
            // 只保留与宿主同目录（含插件）的类
            if (![b.bundlePath hasPrefix:[hostPath stringByDeletingLastPathComponent]]) continue;
        }
        [out addObject:APDescribeClass(c)];
    }
    free(classes);

    NSDictionary *doc = @{
        @"generated": [[NSDate date] description],
        @"count":     @(out.count),
        @"classes":   out
    };

    NSArray *dirs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *path = [dirs.firstObject stringByAppendingPathComponent:@"apple-dump.json"];
    NSData *json = [NSJSONSerialization dataWithJSONObject:doc
                                                   options:NSJSONWritingPrettyPrinted
                                                     error:nil];
    [json writeToFile:path atomically:YES];
    NSLog(@"[apple] dump -> %@ (%lu classes)", path, (unsigned long)out.count);

    // 同时把 JSON 以 base64 分块打进 syslog：USB 就能收，不需要越狱取文件
    NSString *b64 = [json base64EncodedStringWithOptions:0];
    NSUInteger chunk = 700;
    for (NSUInteger i = 0; i < b64.length; i += chunk) {
        NSUInteger len = MIN(chunk, b64.length - i);
        NSLog(@"[apple-dump] %@", [b64 substringWithRange:NSMakeRange(i, len)]);
    }
    NSLog(@"[apple-dump] END total=%lu", (unsigned long)b64.length);
    return doc;
}

/// 注入后自动导一次（2 秒后，避开启动期）
__attribute__((constructor))
static void APDumpOnce(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                   dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        APDumpClasses(nil);
    });
}
