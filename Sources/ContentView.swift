//
//  ContentView.swift — apple 主界面（全新 SwiftUI 实现，非重打包）
//
//  设计约束（来自 apple-design skill）：
//   · 按下即反馈：按钮/开关用 .scaleEffect 在 isPressed 变化时立刻缩放
//   · 不锁输入：动效只有 transform / opacity
//   · 材质承载层级：面板毛玻璃 → 卡片更浅一层 → 不浅叠浅
//   · 浮动 chrome 不用 1px 分割线：底部用渐变遮罩
//   · 排版：字重 + 字号 + 行高成组控制
//

import SwiftUI

struct ContentView: View {
    @StateObject private var engine = Engine()
    @State private var tab: Tab = .vision

    enum Tab: String, CaseIterable { case vision = "视觉", aim = "瞄准", move = "移动", log = "日志" }

    var body: some View {
        ZStack {
            // 背景：深色渐变，模拟游戏画面语境
            LinearGradient(colors: [Color(red: 0.09, green: 0.11, blue: 0.14),
                                    Color(red: 0.03, green: 0.04, blue: 0.05)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Space.m) {
                    header
                    tabBar
                    panel
                    footer
                }
                .padding(.horizontal, Theme.Space.m)
                .padding(.vertical, Theme.Space.l)
            }
        }
        .preferredColorScheme(.dark)
        .task { engine.probe() }
    }

    // MARK: 头部
    private var header: some View {
        HStack(spacing: Theme.Space.s) {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.18), Color(white: 0.08)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 34, height: 34)
                .overlay {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(Theme.Ink.primary)
                }
                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(.white.opacity(0.13), lineWidth: 1))

            VStack(alignment: .leading, spacing: 2) {
                Text("apple").font(Theme.Type.title).foregroundStyle(Theme.Ink.primary)
                Text(engine.state.label).font(Theme.Type.rowDesc).foregroundStyle(Theme.Ink.secondary)
            }
            Spacer()
            stateDot
        }
    }

    private var stateDot: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(dotColor)
                .frame(width: 7, height: 7)
                .shadow(color: dotColor.opacity(0.8), radius: 5)
            Text(dotText).font(Theme.Type.caption).foregroundStyle(Theme.Ink.secondary)
        }
    }
    private var dotColor: Color {
        switch engine.state {
        case .ready: return Theme.Accent.green
        case .failed: return Theme.Accent.red
        default: return Theme.Accent.blue
        }
    }
    private var dotText: String {
        switch engine.state {
        case .ready: return "已注入"
        case .failed: return "异常"
        default: return "待命"
        }
    }

    // MARK: 分段控件
    private var tabBar: some View {
        HStack(spacing: 2) {
            ForEach(Tab.allCases, id: \.self) { t in
                Button {
                    withAnimation(Theme.Motion.spring) { tab = t }
                } label: {
                    Text(t.rawValue)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(tab == t ? Color(white: 0.06) : Theme.Ink.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background {
                            if tab == t {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(.white.opacity(0.93))
                                    .shadow(color: .black.opacity(0.3), radius: 1.5, y: 1)
                            }
                        }
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(2)
        .background(RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
            .fill(.white.opacity(0.10)))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
            .strokeBorder(.white.opacity(0.06), lineWidth: 1))
    }

    // MARK: 分组面板
    private var panel: some View {
        GlassPanel {
            VStack(spacing: 0) {
                switch tab {
                case .vision: visionSection
                case .aim:    aimSection
                case .move:   moveSection
                case .log:    logSection
                }
            }
        }
    }

    private var visionSection: some View {
        VStack(spacing: 0) {
            CardGroup {
                ToggleRow(name: "玩家方框", desc: "2D 描边，随距离缩放", isOn: $engine.config.esp.box)
                ToggleRow(name: "骨骼", desc: "16 点骨架贴合", isOn: $engine.config.esp.skeleton)
                ToggleRow(name: "血量条", isOn: $engine.config.esp.health)
                ToggleRow(name: "距离显示", isOn: $engine.config.esp.distance)
                ToggleRow(name: "物资高亮", desc: "仅显示价值 > 5k", isOn: $engine.config.esp.loot, last: true)
            }
        }
    }

    private var aimSection: some View {
        CardGroup {
            ToggleRow(name: "自瞄", desc: "按住侧键触发", isOn: $engine.config.aim.enabled)
            SliderRow(name: "视场角", desc: "触发范围",
                      value: $engine.config.aim.fov, range: 1...30,
                      format: { "\(Int($0))°" })
            SliderRow(name: "平滑", desc: "越高越像人手",
                      value: $engine.config.aim.smooth, range: 1...10,
                      format: { String(format: "%.1f", $0) })
            PartRow(selection: $engine.config.aim.part, last: true)
        }
    }

    private var moveSection: some View {
        CardGroup {
            ToggleRow(name: "加速", desc: "1.35× 移动速度", isOn: $engine.config.move.speed)
            ToggleRow(name: "无后坐", isOn: $engine.config.move.noRecoil)
            ToggleRow(name: "快速开镜", desc: "跳过抬枪动画", isOn: $engine.config.move.fastScope, last: true)
        }
    }

    private var logSection: some View {
        CardGroup {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(engine.log.suffix(12)) { line in
                    HStack(alignment: .top, spacing: 8) {
                        Text(line.t, style: .time)
                            .font(.system(size: 10, weight: .medium).monospacedDigit())
                            .foregroundStyle(Theme.Ink.tertiary)
                        Text(line.text)
                            .font(.system(size: 11.5))
                            .foregroundStyle(color(for: line.level))
                    }
                }
                if engine.log.isEmpty {
                    Text("暂无日志").font(Theme.Type.rowDesc).foregroundStyle(Theme.Ink.tertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Space.s)
        }
    }

    private func color(for l: LogLine.Level) -> Color {
        switch l {
        case .ok:    return Theme.Accent.green
        case .warn:  return .orange
        case .error: return Theme.Accent.red
        case .info:  return Theme.Ink.secondary
        }
    }

    // MARK: 底部（浮动 chrome，用渐变遮罩而非分割线）
    private var footer: some View {
        HStack(spacing: Theme.Space.s) {
            Button {
                engine.runExploit()
            } label: {
                Text("启动内核").font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 12).padding(.vertical, 7)
            }
            .buttonStyle(PressableStyle())
            .background(Capsule().fill(.white.opacity(0.12)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.15), lineWidth: 1))

            Button {
                engine.inject()
            } label: {
                Text("注入游戏").font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 12).padding(.vertical, 7)
            }
            .buttonStyle(PressableStyle())
            .background(Capsule().fill(Theme.Accent.blue.opacity(0.9)))

            Spacer()
            if let env = engine.env {
                Text(env.osVersion).font(Theme.Type.value)
                    .foregroundStyle(Theme.Ink.tertiary)
            }
        }
        .padding(.top, Theme.Space.xs)
        .overlay(alignment: .top) {
            LinearGradient(colors: [.black.opacity(0.35), .clear],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 16).offset(y: -16)
                .allowsHitTesting(false)
        }
    }
}

// MARK: - 组件

/// 按下即反馈（不等抬指）
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.Motion.quick, value: configuration.isPressed)
    }
}

struct CardGroup<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(spacing: 0) { content }
            .background(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.Surface.card))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(.white.opacity(0.06), lineWidth: 1))
    }
}

struct ToggleRow: View {
    let name: String
    var desc: String? = nil
    @Binding var isOn: Bool
    var last: Bool = false

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(Theme.Type.rowName).foregroundStyle(Theme.Ink.primary)
                if let desc {
                    Text(desc).font(Theme.Type.rowDesc).foregroundStyle(Theme.Ink.secondary)
                }
            }
            Spacer(minLength: 8)
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Theme.Accent.green)
                .scaleEffect(0.86)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Theme.Surface.hair).frame(height: 0.5) }
        }
    }
}

struct SliderRow: View {
    let name: String
    var desc: String? = nil
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: (Double) -> String

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(Theme.Type.rowName).foregroundStyle(Theme.Ink.primary)
                if let desc {
                    Text(desc).font(Theme.Type.rowDesc).foregroundStyle(Theme.Ink.secondary)
                }
            }
            Spacer(minLength: 8)
            Slider(value: $value, in: range)
                .tint(Theme.Accent.blue)
                .frame(width: 128)
            Text(format(value)).font(Theme.Type.value)
                .foregroundStyle(Theme.Ink.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.Surface.hair).frame(height: 0.5) }
    }
}

struct PartRow: View {
    @Binding var selection: Config.Aim.Part
    var last: Bool = false

    var body: some View {
        HStack {
            Text("优先部位").font(Theme.Type.rowName).foregroundStyle(Theme.Ink.primary)
            Spacer()
            Picker("部位", selection: $selection) {
                ForEach(Config.Aim.Part.allCases, id: \.self) { p in
                    Text(p.rawValue).tag(p)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 176)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Theme.Surface.hair).frame(height: 0.5) }
        }
    }
}

#Preview { ContentView() }
