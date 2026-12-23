import Combine
import SwiftUI

/// Швидкий запис за день: до трьох думок одразу, без створення списку.
struct QuickEntryView: View {
    @EnvironmentObject var model: TasksModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Int?

    let day: Date

    @State private var texts = ["", "", ""]
    @State private var topicID: UUID? = nil

    private let prompts = [
        "Something that went well",
        "Someone who made it better",
        "A small pleasure",
    ]

    private var isToday: Bool { Calendar.current.isDateInToday(day) }

    private var canSave: Bool {
        texts.contains {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    /// Списки користувача без службового «Daily».
    private var topics: [ParentList] {
        model.lists.filter { !$0.isDaily }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(
                title: isToday ? "Today" : day.shortText,
                onBack: { dismiss() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(
                        isToday
                            ? "What are you grateful for today?"
                            : "What were you grateful for?"
                    )
                    .font(.system(size: 26, weight: .black))
                    .foregroundColor(Theme.text)
                    .padding(.bottom, 4)

                    ForEach(texts.indices, id: \.self) { i in
                        field(i)
                    }

                    Text("One is enough.")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)

                    if !topics.isEmpty { topicPicker }

                    Button("Save") { save() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!canSave)
                        .opacity(canSave ? 1 : 0.45)
                        .padding(.top, 6)
                }
                .padding(.horizontal, Theme.side)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(AppBackground())
        .onAppear { focused = 0 }
    }

    private func field(_ i: Int) -> some View {
        HStack(spacing: 12) {
            Text("\(i + 1)")
                .font(.system(size: 16, weight: .black))
                .foregroundColor(Theme.accent)
            TextField(
                "",
                text: $texts[i],
                prompt: Text(prompts[i]).foregroundColor(Theme.textSecondary)
            )
            .textInputAutocapitalization(.sentences)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(Theme.text)
            .tint(Theme.accent)
            .focused($focused, equals: i)
            .submitLabel(i < texts.count - 1 ? .next : .done)
            .onSubmit { focused = i < texts.count - 1 ? i + 1 : nil }
        }
        .padding(.horizontal, 16)
        .frame(height: 58)
        .cardSurface()
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(
                    focused == i ? Theme.accent : Color.clear,
                    lineWidth: 1.5
                )
        )
        .contentShape(Rectangle())
        .onTapGesture { focused = i }
    }

    private var topicPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Topic")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Theme.text)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    chip("Daily", id: nil)
                    ForEach(topics) { list in
                        chip(list.title, id: list.id)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private func chip(_ title: String, id: UUID?) -> some View {
        let selected = topicID == id
        return Button {
            topicID = id
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
                .foregroundColor(selected ? Theme.onAccent : Theme.text)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(
                    Capsule().fill(selected ? Theme.accent : Theme.surface)
                )
                .overlay(
                    Capsule().stroke(
                        selected ? Color.clear : Theme.stroke,
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func save() {
        model.addEntries(texts, day: day, topicID: topicID)
        dismiss()
    }
}

#Preview {
    QuickEntryView(day: Date()).environmentObject(TasksModel())
}
