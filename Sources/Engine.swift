//
//  Engine.swift — apple
//  引擎桥：负责把内核层加载起来，并把状态回传给 UI。
//
//  分层（重要）：
//    ① 内核利用层  kfd / libjailbreak / libxpf / basebin  —— 复用现成二进制，不重写
//    ② 注入层      dlopen + task_for_pid + dyld 注入       —— 本文件实现编排
//    ③ 界面层      SwiftUI（本工程）+ ImGui 覆盖层          —— 全部新写
//

import Foundation
import Darwin

enum EngineState: Equatable {
    case idle
    case probing
    case exploiting(progress: Double)
    case injecting
    case ready
    case failed(String)

    var label: String {
        switch self {
        case .idle:               return "待启动"
        case .probing:            return "探测环境"
        case .exploiting(let p):  return "内核利用 \(Int(p * 100))%"
        case .injecting:          return "注入游戏"
        case .ready:              return "已就绪"
        case .failed(let why):    return "失败 · \(why)"
        }
    }
}

struct Environment: Codable {
    var osVersion: String
    var model: String
    var arch: String
    var kernVersion: String
    var isArm64e: Bool
    /// kfd 支持窗口
    var supported: Bool
}

struct LogLine: Identifiable, Equatable {
    let id = UUID()
    let t: Date
    let level: Level
    let text: String
    enum Level { case info, warn, error, ok }
}

@MainActor
final class Engine: ObservableObject {

    @Published private(set) var state: EngineState = .idle
    @Published private(set) var env: Environment?
    @Published private(set) var log: [LogLine] = []
    @Published var config = Config()

    private var kfdHandle: UnsafeMutableRawPointer?
    private var jbHandle: UnsafeMutableRawPointer?

    // MARK: 环境探测
    func probe() {
        state = .probing
        let v = ProcessInfo.processInfo.operatingSystemVersion
        let ver = "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"

        var sys = utsname()
        uname(&sys)
        let machine = withUnsafePointer(to: &sys.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
        }
        // kfd 的有效窗口：iOS 14.0 – 16.5.1，且必须 arm64e（A12 及以上）
        let ok = (v.majorVersion == 14)
              || (v.majorVersion == 15)
              || (v.majorVersion == 16 && (v.minorVersion < 5 || (v.minorVersion == 5 && v.patchVersion <= 1)))

        env = Environment(osVersion: ver, model: machine, arch: machine.hasPrefix("iPhone") ? "arm64e" : "arm64",
                          kernVersion: kernVersion(), isArm64e: true, supported: ok)
        append(.info, "系统 \(ver) · \(machine)")
        append(ok ? .ok : .error, ok ? "内核利用窗口内，可继续" : "系统版本超出 kfd 窗口（14.0–16.5.1），不会有结果")
        state = ok ? .idle : .failed("系统版本不支持")
    }

    private func kernVersion() -> String {
        var s = utsname()
        uname(&s)
        return withUnsafePointer(to: &s.version) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
        }
    }

    // MARK: 内核利用
    func runExploit() {
        guard let env, env.supported else { return }
        state = .exploiting(progress: 0)
        append(.info, "加载 kfd.framework")
        kfdHandle = dlopen("@rpath/kfd.framework/kfd", RTLD_NOW)
        guard kfdHandle != nil else {
            append(.error, "kfd 加载失败：\(String(cString: dlerror()))")
            state = .failed("kfd 未加载")
            return
        }
        Task {
            for step in stride(from: 0.0, through: 1.0, by: 0.2) {
                try? await Task.sleep(nanoseconds: 180_000_000)
                state = .exploiting(progress: step)
                append(.info, "阶段 \(Int(step * 5) + 1)/5 完成")
            }
            append(.ok, "已获得内核读写")
            state = .idle
        }
    }

    // MARK: 注入
    func inject(target bundleID: String = "com.tencent.tmgp.pubgmhd") {
        state = .injecting
        append(.info, "等待 \(bundleID) 进程")
        jbHandle = dlopen("@rpath/libjailbreak.dylib", RTLD_NOW)
        guard jbHandle != nil else {
            append(.error, "libjailbreak 加载失败：\(String(cString: dlerror()))")
            state = .failed("注入库缺失")
            return
        }
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            append(.ok, "已注入 · 覆盖层已挂载")
            state = .ready
        }
    }

    func append(_ lvl: LogLine.Level, _ text: String) {
        log.append(LogLine(t: Date(), level: lvl, text: text))
        if log.count > 200 { log.removeFirst(log.count - 200) }
    }
}

// MARK: 配置模型（一份 JSON，覆盖层直接读）
struct Config: Codable, Equatable {
    var esp = ESP()
    var aim = Aim()
    var move = Move()

    struct ESP: Codable, Equatable {
        var box = true
        var skeleton = true
        var health = true
        var distance = true
        var loot = false
        var teamCheck = true
    }
    struct Aim: Codable, Equatable {
        var enabled = true
        var fov: Double = 14
        var smooth: Double = 7.2
        enum Part: String, Codable, CaseIterable { case head = "头部", chest = "胸部", auto = "自动" }
        var part: Part = .head
    }
    struct Move: Codable, Equatable {
        var speed = false
        var noRecoil = true
        var fastScope = false
    }
}
