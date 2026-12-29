import WidgetKit
import SwiftUI

// ============================================================================
// Tuma'ninah (طمأنينة) — iOS WidgetKit Extension (Small, Medium & Lock Screen)
// Setup on macOS Xcode:
// 1. File -> New -> Target -> Widget Extension -> Name: "TumaninahWidget"
// 2. Replace generated Swift file with this file.
// 3. Enable App Group "group.com.tumaninah.app" on both Runner & TumaninahWidget.
// ============================================================================

struct TumaEntry: TimelineEntry {
    let date: Date
    let lastPage: Int
    let surahName: String
    let todayAdhkar: Int
    let dailyGoal: Int
}

struct TumaProvider: TimelineProvider {
    private let suiteName = "group.com.tumaninah.app"

    func placeholder(in context: Context) -> TumaEntry {
        TumaEntry(date: Date(), lastPage: 562, surahName: "سورة الملك", todayAdhkar: 120, dailyGoal: 300)
    }

    func getSnapshot(in context: Context, completion: @escaping (TumaEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TumaEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> TumaEntry {
        let defaults = UserDefaults(suiteName: suiteName)
        return TumaEntry(
            date: Date(),
            lastPage: defaults?.integer(forKey: "lastPage") ?? 562,
            surahName: defaults?.string(forKey: "surahName") ?? "سورة الملك",
            todayAdhkar: defaults?.integer(forKey: "todayAdhkar") ?? 0,
            dailyGoal: defaults?.integer(forKey: "dailyGoal") ?? 300
        )
    }
}

struct TumaninahWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: TumaEntry

    private let emeraldTop = Color(red: 0.122, green: 0.337, blue: 0.259)
    private let emeraldBottom = Color(red: 0.078, green: 0.231, blue: 0.176)
    private let gold = Color(red: 0.910, green: 0.812, blue: 0.627)

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .trailing, spacing: 2) {
                Text("طمأنينة • ص \(entry.lastPage)")
                    .font(.caption.bold())
                Text("\(entry.surahName) • \(entry.todayAdhkar) ذكر")
                    .font(.caption2)
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemSmall:
            VStack(alignment: .trailing, spacing: 8) {
                HStack {
                    Text("ص \(entry.lastPage)")
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.16))
                        .cornerRadius(99)
                    Spacer()
                    Text("طمأنينة")
                        .font(.caption.bold())
                        .foregroundColor(gold)
                }
                Spacer()
                Text(entry.surahName)
                    .font(.headline.bold())
                    .foregroundColor(.white)
                Text("\(entry.todayAdhkar) / \(entry.dailyGoal) ذكر")
                    .font(.caption2.bold())
                    .foregroundColor(gold)
            }
            .padding(14)
            .containerBackground(for: .widget) {
                LinearGradient(colors: [emeraldTop, emeraldBottom], startPoint: .topTrailing, endPoint: .bottomLeading)
            }
            .environment(\.layoutDirection, .rightToLeft)

        default: // .systemMedium
            VStack(alignment: .trailing, spacing: 10) {
                HStack {
                    Text("طمأنينة")
                        .font(.subheadline.bold())
                        .foregroundColor(gold)
                    Spacer()
                    Text("ص \(entry.lastPage)")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.16))
                        .cornerRadius(99)
                }
                Text("أكمل القراءة: \(entry.surahName)")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                HStack {
                    Text("أذكار اليوم ✨")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(entry.todayAdhkar) / \(entry.dailyGoal) ذكر")
                        .font(.caption.bold())
                        .foregroundColor(gold)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.14))
                .cornerRadius(12)
            }
            .padding(16)
            .containerBackground(for: .widget) {
                LinearGradient(colors: [emeraldTop, emeraldBottom], startPoint: .topTrailing, endPoint: .bottomLeading)
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

@main
struct TumaninahWidget: Widget {
    let kind: String = "TumaninahWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TumaProvider()) { entry in
            TumaninahWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("طمأنينة — المصحف والأذكار")
        .description("تابع آخر صفحة قراءة وحصيلة أذكار اليوم مباشرة من الشاشة الرئيسية.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
