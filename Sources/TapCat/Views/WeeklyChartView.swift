import SwiftUI

struct WeeklyChartView: View {
    let bars: [DayBarItem]
    let accentColor: Color

    private var maxCount: Int {
        max(bars.map(\.keystrokes).max() ?? 1, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("最近 7 天敲击趋势")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("峰值 \(maxCount.formatted())")
                    .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(bars) { item in
                    VStack(spacing: 4) {
                        if item.keystrokes > 0 {
                            Text(shortCount(item.keystrokes))
                                .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(item.isToday ? accentColor : .secondary)
                                .lineLimit(1)
                        } else {
                            Text(" ")
                                .font(.system(size: 8.5))
                        }

                        GeometryReader { geo in
                            let ratio = CGFloat(item.keystrokes) / CGFloat(maxCount)
                            let barHeight = max(item.keystrokes > 0 ? 6 : 3, geo.size.height * ratio)
                            VStack {
                                Spacer(minLength: 0)
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(
                                        item.isToday
                                            ? accentColor
                                            : (item.keystrokes > 0 ? accentColor.opacity(0.42) : Color.secondary.opacity(0.16))
                                    )
                                    .frame(height: barHeight)
                            }
                        }
                        .frame(height: 56)

                        Text(item.label)
                            .font(.system(size: 10, weight: item.isToday ? .bold : .regular))
                            .foregroundStyle(item.isToday ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
    }

    private func shortCount(_ value: Int) -> String {
        if value >= 10000 {
            return String(format: "%.1fw", Double(value) / 10000.0)
        } else if value >= 1000 {
            return String(format: "%.1fk", Double(value) / 1000.0)
        }
        return "\(value)"
    }
}
