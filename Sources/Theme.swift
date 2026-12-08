//
//  Theme.swift — apple
//  Apple HIG 的设计令牌，全部集中在这里，改一个数全站变。
//

import SwiftUI

enum Theme {
    // MARK: 颜色
    enum Ink {
        static let primary   = Color(red: 0.961, green: 0.965, blue: 0.973)                 // #F5F6F8
        static let secondary = Color(red: 0.961, green: 0.965, blue: 0.973).opacity(0.64)
        static let tertiary  = Color(red: 0.961, green: 0.965, blue: 0.973).opacity(0.40)
    }
    enum Surface {
        static let panel  = Color(red: 0.118, green: 0.118, blue: 0.133).opacity(0.52)      // 毛玻璃主体
        static let card   = Color.white.opacity(0.06)                                       // 分组内卡
        static let hair   = Color.white.opacity(0.10)                                       // 1px 发丝线
        static let stroke = Color.white.opacity(0.11)
    }
    enum Accent {
        static let blue  = Color(red: 0.039, green: 0.518, blue: 1.000)                     // #0A84FF
        static let green = Color(red: 0.188, green: 0.820, blue: 0.345)                     // #30D158
        static let red   = Color(red: 1.000, green: 0.271, blue: 0.227)                     // #FF453A
    }

    // MARK: 尺寸（8pt 网格）
    enum Radius {
        static let panel: CGFloat = 28
        static let card:  CGFloat = 18
        static let chip:  CGFloat = 11
        static let pill:  CGFloat = 16
    }
    enum Space {
        static let xxs: CGFloat = 4
        static let xs:  CGFloat = 8
        static let s:   CGFloat = 12
        static let m:   CGFloat = 16
        static let l:   CGFloat = 20
    }

    // MARK: 字体（层级 = 字重 + 字号 + 行高 一起调，不只调字号）
    enum Type {
        static let title   = Font.system(size: 17, weight: .semibold, design: .default)
        static let rowName = Font.system(size: 14, weight: .medium)
        static let rowDesc = Font.system(size: 11.5, weight: .regular)
        static let caption = Font.system(size: 11, weight: .semibold)      // 分组标题（大写 + 字距）
        static let value   = Font.system(size: 13, weight: .semibold).monospacedDigit()
    }

    // MARK: 动效
    enum Motion {
        static let spring = Animation.interpolatingSpring(stiffness: 320, damping: 26)      // ≈ damping 1.0 / response .3
        static let quick  = Animation.easeOut(duration: 0.12)
    }
}

/// 毛玻璃面板：iOS 原生 material + 上边缘高光 + 深阴影（越大越厚）
struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .background(.ultraThinMaterial)
            .background(Theme.Surface.panel)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.panel, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.panel, style: .continuous)
                    .strokeBorder(Theme.Surface.stroke, lineWidth: 1)
            )
            .overlay(alignment: .top) {
                // 光打在材质上的一条高光
                LinearGradient(colors: [.white.opacity(0.18), .clear],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 1)
                    .padding(.horizontal, Theme.Radius.panel)
            }
            .shadow(color: .black.opacity(0.55), radius: 32, y: 16)
            .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
    }
}
