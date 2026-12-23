import Combine
import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var model: TasksModel

    var onWrite: (Date) -> Void
    var onOpen: (UUID) -> Void

    @State private var month = Date()
    @State private var selected = Calendar.current.startOfDay(for: Date())

    private let cal = Calendar.current
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 6),
        count: 7
    )

    private var monthStart: Date {
        cal.dateInterval(of: .month, for: month)?.start ?? month
    }

    private var isCurrentMonth: Bool {
        cal.isDate(month, equalTo: Date(), toGranularity: .month)
    }

    private var monthTitle: String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "LLLL yyyy"
        return df.string(from: monthStart)
    }

    private var weekdays: [String] {
        let names = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
        let shift = cal.firstWeekday - 1
        return Array(names[shift...] + names[..<shift])
    }

    /// Дні місяця з порожніми клітинками на початку.
    private var cells: [Date?] {
        let count = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let weekday = cal.component(.weekday, from: monthStart)
        let lead = (weekday - cal.firstWeekday + 7) % 7
        let days: [Date?] = (0..<count).map {
            cal.date(byAdding: .day, value: $0, to: monthStart)
        }
        return Array(repeating: nil, count: lead) + days
    }

    var body: some View {
        let byDay = model.entriesByDay

        VStack(spacing: 0) {
            ScreenHeader(title: "Calendar")

            ScrollView {
                VStack(spacing: 18) {
                    grid(byDay)
                    dayEntries(byDay[selected] ?? [])
                }
                .padding(.horizontal, Theme.side)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func grid(_ byDay: [Date: [RecentEntry]]) -> some View {
        VStack(spacing: 12) {
            HStack {
                arrow("chevron.left", label: "Previous month") { move(-1) }
                Spacer()
                Text(monthTitle)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Theme.text)
                Spacer()
                arrow("chevron.right", label: "Next month") { move(1) }
                    .disabled(isCurrentMonth)
                    .opacity(isCurrentMonth ? 0.25 : 1)
            }

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(weekdays, id: \.self) { name in
                    Text(name)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                }
            }

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                    if let date {
                        dayCell(date, count: byDay[date]?.count ?? 0)
                    } else {
                        Color.clear.frame(height: 42)
                    }
                }
            }
        }
        .padding(14)
        .cardSurface()
    }

    private func dayCell(_ date: Date, count: Int) -> some View {
        let isSelected = date == selected
        let isFuture = date > Date()
        let filled = count > 0

        return Button {
            selected = date
        } label: {
            Text("\(cal.component(.day, from: date))")
                .font(.system(size: 15, weight: filled ? .bold : .medium))
                .foregroundColor(filled ? Theme.onAccent : Theme.text)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(filled ? Theme.accent : Color.white.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(isSelected ? Color.white : .clear, lineWidth: 2)
                )
                .opacity(isFuture ? 0.3 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .accessibilityLabel("\(date.shortText), entries: \(count)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func dayEntries(_ entries: [RecentEntry]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(cal.isDateInToday(selected) ? "Today" : selected.shortText)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.text)

            if entries.isEmpty {
                Text("No entries for this day.")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textSecondary)
            }

            ForEach(entries) { entry in
                Button {
                    onOpen(entry.listID)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.text)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.text)
                            .multilineTextAlignment(.leading)
                        Text(entry.listTitle)
                            .font(.system(size: 13))
                            .foregroundColor(Theme.accent)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardSurface()
                }
                .buttonStyle(.plain)
            }

            Button {
                onWrite(selected)
            } label: {
                Label("Add for This Day", systemImage: "plus")
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func arrow(
        _ symbol: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Theme.text)
                .frame(width: 44, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func move(_ value: Int) {
        month = cal.date(byAdding: .month, value: value, to: monthStart) ?? month
    }
}

#Preview {
    CalendarView(onWrite: { _ in }, onOpen: { _ in })
        .environmentObject(TasksModel())
        .background(AppBackground())
}
