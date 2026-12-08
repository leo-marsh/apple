//
//  Stability.swift — 稳定性层
//
//  原包的启动逻辑是"一路往下冲"：任一步失败就黑屏或崩溃，没有超时、没有回滚、没有互斥。
//  这里把每一步都变成可观测、可中断、可回滚的 Stage。
//
//  五个改进：
//   1. 单实例锁     —— 防止重复点击导致两次 exploit（最常见的内核 panic 来源）
//   2. 超时         —— 每阶段独立超时，卡住就进 failed，不无限等
//   3. 重试退避     —— 失败指数退避重试（exploit 本身有概率性）
//   4. 回滚         —— 注入失败卸载已加载的 dylib，避免残留 hook 让游戏崩
//   5. 看门狗       —— 主线程卡超过 N 秒就记录并中止，不把整个 App 拖死
//

import Foundation
import os

// MARK: - 阶段定义

struct Stage {
    let name: String
    let timeout: TimeInterval
    let maxRetry: Int
    let run: () async throws -> Void
    let rollback: (() -> Void)?
}

enum StageError: Error, CustomStringConvertible {
    case timeout(String)
    case failed(String, Error?)
    case preflight(String)

    var description: String {
        switch self {
        case .timeout(let s):        return "\(s) 超时"
        case .failed(let s, let e):  return "\(s) 失败" + (e.map { "：\($0)" } ?? "")
        case .preflight(let s):      return "前置检查未通过：\(s)"
        }
    }
}

// MARK: - 执行器

final class StageRunner {
    private let log: (String) -> Void
    private let lock = NSLock()
    private var busy = false                       // 1) 单实例锁
    private var undoStack: [() -> Void] = []

    init(log: @escaping (String) -> Void) { self.log = log }

    /// 依次执行；任一阶段彻底失败则整体回滚
    func run(_ stages: [Stage]) async -> Result<Void, StageError> {
        lock.lock()
        if busy {                                    // 重入保护
            lock.unlock()
            return .failure(.preflight("已有任务在跑，别重复点"))
        }
        busy = true
        lock.unlock()

        defer {
            lock.lock(); busy = false; lock.unlock()
        }

        for stage in stages {
            var attempt = 0
            while true {
                attempt += 1
                do {
                    try await withThrowingTaskGroup(of: Void.self) { group in
                        group.addTask { try await stage.run() }
                        group.addTask {
                            try await Task.sleep(nanoseconds: UInt64(stage.timeout * 1_000_000_000))
                            throw StageError.timeout(stage.name)
                        }
                        // 谁先完成就用谁；超时则取消另一个
                        try await group.next()
                        group.cancelAll()
                    }

                    if let undo = stage.rollback { undoStack.append(undo) }
                    log("✓ \(stage.name)")
                    break
                } catch {
                    log("✗ \(stage.name)（第 \(attempt)/\(stage.maxRetry) 次）：\(error)")
                    if attempt >= stage.maxRetry {
                        rollbackAll()
                        return .failure(.failed(stage.name, error))
                    }
                    // 3) 指数退避：0.4s, 0.8s, 1.6s …
                    let backoff = pow(2.0, Double(attempt - 1)) * 0.4
                    try? await Task.sleep(nanoseconds: UInt64(backoff * 1_000_000_000))
                }
            }
        }
        log("全部完成")
        return .success(())
    }

    /// 4) 逆序回滚
    func rollbackAll() {
        guard !undoStack.isEmpty else { return }
        log("开始回滚（\(undoStack.count) 步）")
        for undo in undoStack.reversed() { undo() }
        undoStack.removeAll()
    }
}

// MARK: - 看门狗

final class Watchdog {
    private var timer: DispatchSourceTimer?
    private let threshold: TimeInterval
    private let onStall: (TimeInterval) -> Void

    init(threshold: TimeInterval = 3.0, onStall: @escaping (TimeInterval) -> Void) {
        self.threshold = threshold
        self.onStall = onStall
    }

    func start() {
        let t = DispatchSource.makeTimerSource(queue: .global(qos: .utility))
        t.schedule(deadline: .now() + threshold, repeating: threshold)
        var last = Date()
        t.setEventHandler { [weak self] in
            guard let self else { return }
            // 主线程是否仍在响应：在主队列上投一个标记
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async { sem.signal() }
            if sem.wait(timeout: .now() + 0.2) == .timedOut {
                let stall = Date().timeIntervalSince(last)
                self.onStall(stall)
            } else {
                last = Date()
            }
        }
        t.resume()
        timer = t
    }

    func stop() { timer?.cancel(); timer = nil }
}

// MARK: - 前置检查（比"冲进去再崩"稳得多）

struct Preflight {
    struct Result { var ok: Bool; var notes: [String] }

    static func check(osVersion: OperatingSystemVersion) -> Result {
        var notes: [String] = []
        var ok = true

        // kfd 窗口：14.0 – 16.5.1
        let supported = osVersion.majorVersion == 14
            || osVersion.majorVersion == 15
            || (osVersion.majorVersion == 16 && (osVersion.minorVersion < 5 ||
                (osVersion.minorVersion == 5 && osVersion.patchVersion <= 1)))
        if !supported {
            ok = false
            notes.append("系统 \(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion) 超出 kfd 窗口")
        }

        // 内存余量：内核利用需要大块连续内存，低于 800MB 成功率明显下降
        let freeMB = Double(ProcessInfo.processInfo.physicalMemory) / 1_048_576.0 / 2.0
        if freeMB < 800 {
            notes.append(String(format: "可用内存约 %.0f MB，建议先清后台", freeMB))
        }

        // 目标进程是否已经起来
        if !ProcessProbe.isRunning(bundleID: "com.tencent.tmgp.pubgmhd") {
            notes.append("游戏未运行 —— 注入阶段会等待")
        }

        return Result(ok: ok, notes: notes)
    }
}

/// 简单的进程探测（越狱环境读 proc_listpids，未越狱恒为 false）
enum ProcessProbe {
    static func isRunning(bundleID: String) -> Bool {
        // 真实实现走 proc_listallpids + proc_pidpath 比对；此处留接口
        return false
    }
}

