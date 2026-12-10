//
//  StreetFriendsWidget.swift
//  StreetFriendsWidget
//
//  Created by Hyojeong on 12/23/25.
//

import WidgetKit
import SwiftUI
import SwiftData

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        .init(date: .now, catName: "StreetFriends", photoData: nil, isEmpty: true, isLastWeek: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let now = Date()
        completion(makeEntry(date: now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let now = Date()
        let entry = makeEntry(date: now)
        let nextUpdate = nextRefreshDate(from: now)
        
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

// MARK: - SwiftData Fetch
private extension Provider {
    func makeEntry(date: Date) -> SimpleEntry {
        let context = ModelContext(SharedModelContainer.widgetContainer)
        let calendar = Calendar.current
        
        guard let month = MonthlyTopCat.monthInterval(for: date, calendar: calendar) else {
            return .init(date: date, catName: "불러오기 실패", photoData: nil, isEmpty: true, isLastWeek: false)
        }
        
        let startOfLast7Days = calendar.date(byAdding: .day, value: -7, to: month.end)!
        let isInLast7Days = date >= startOfLast7Days
        
        do {
            // 이번 달 Top 1 Cat
            if isInLast7Days, let top = try topCatInThisMonth(context: context, month: month) {
                return .init(date: date, catName: top.name, photoData: top.profilePhoto, isEmpty: false, isLastWeek: true)
            } else {
                // 가장 최근 Cat
                if let last = try mostRecentlyMetCat(context: context) {
                    return .init(date: date, catName: last.name, photoData: last.profilePhoto, isEmpty: false, isLastWeek: false)
                } else {
                    return .init(date: date, catName: "미등록", photoData: nil, isEmpty: true, isLastWeek: false)
                }
            }
        } catch {
            return .init(date: date, catName: "불러오기 실패", photoData: nil, isEmpty: true, isLastWeek: false)
        }
    }
    
    /// 가장 최근에 만난 고양이 fetch 함수
    func mostRecentlyMetCat(context: ModelContext) throws -> Cat? {
        var descriptor = FetchDescriptor<Encounter>(
            predicate: #Predicate { $0.cat != nil },
            sortBy: [SortDescriptor(\Encounter.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.cat
    }
    
    /// Top 1 집계 함수
    func topCatInThisMonth(context: ModelContext, month: DateInterval) throws -> Cat? {
        let predicate = #Predicate<Encounter> { e in
            e.date >= month.start && e.date < month.end && e.cat != nil
        }
        
        let descriptor = FetchDescriptor<Encounter>(predicate: predicate)
        let encounters = try context.fetch(descriptor)
        
        return MonthlyTopCat.top(from: encounters, in: month)?.cat
    }
    
    /// 다음 갱신 시각 계산 함수
    func nextRefreshDate(from now: Date) -> Date {
        let calendar = Calendar.current
        
        guard let thisMonth = calendar.dateInterval(of: .month, for: now) else {
            return calendar.date(byAdding: .hour, value: 1, to: now) ?? now.addingTimeInterval(3600)
        }
        
        let nextMonthStartMidnight = calendar.startOfDay(for: thisMonth.end)
        
        let last7Start = calendar.date(byAdding: .day, value: -7, to: nextMonthStartMidnight)!
        let last7StartMidnight = calendar.startOfDay(for: last7Start)
        
        if now < last7StartMidnight {
            return last7StartMidnight
        } else {
            return nextMonthStartMidnight
        }
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let catName: String
    let photoData: Data?
    let isEmpty: Bool
    let isLastWeek: Bool
}

// MARK: - View
struct StreetFriendsWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) private var family
    
    private let maxPixel: CGFloat = 320

    var body: some View {
        ZStack {
            if entry.isEmpty {
                Image(.mysteryCat)
                    .resizable()
                    .widgetAccentedRenderingMode(.accentedDesaturated)
                    .scaledToFit()
                    .padding()
            } else {
                if let data = entry.photoData,
                   let uiImage = WidgetImageDownsampler.makeThumbnail(from: data, maxPixel: maxPixel) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .widgetAccentedRenderingMode(.accentedDesaturated)
                        .scaledToFill()
                        .clipped()
                    
                    if entry.isLastWeek {
                        let month = Calendar.current.component(.month, from: entry.date)
                        
                        LinearGradient(colors: [.clear, .black.opacity(0.4)],
                                       startPoint: .center, endPoint: .bottom)
                            .accessibilityHidden(true)
                        
                        Image(.crown)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                            .rotationEffect(Angle(degrees: -12))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(.top)
                            .padding(.leading)
                            .offset(x: -5, y: 15)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(month)월의 단골 친구")
                                .font(.pretendard(.medium, size: 12))
                            Text(entry.catName)
                                .font(.pretendard(.semiBold, size: 14))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                        .padding(.bottom)
                        .padding(.leading)
                        .offset(y: -25)
                    }
                } else {
                    Image(.mysteryCat)
                        .resizable()
                        .widgetAccentedRenderingMode(.accentedDesaturated)
                        .scaledToFit()
                        .padding()
                }
            }
        }
    }
}

struct StreetFriendsWidget: Widget {
    let kind: String = "StreetFriendsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                StreetFriendsWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                StreetFriendsWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("길거리친구들")
        .description("최근에 만난 친구를 보여 줘요. 월말엔 이달의 단골 친구도 알려 줘요.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemSmall) {
    StreetFriendsWidget()
} timeline: {
    SimpleEntry(date: .now, catName: "미등록", photoData: nil, isEmpty: true, isLastWeek: false)
    SimpleEntry(date: .now, catName: "찐빵이", photoData: UIImage(named: "sampleCat")?.pngData(), isEmpty: false, isLastWeek: true)
}
