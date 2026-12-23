import Combine
import SwiftUI

struct TaskField: Identifiable, Hashable {
    let id = UUID()
    var text: String
}

enum AddTaskMode: Equatable {
    case createList
    case editList(ParentList)
    case createSublist(parentID: UUID)
    case editSublist(parentID: UUID, sublist: Sublist)
}

struct AddGratitude: View {
    @EnvironmentObject var model: TasksModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedID: UUID?

    let mode: AddTaskMode

    @State private var fields: [TaskField] = [TaskField(text: "")]

    private var isEdit: Bool {
        switch mode {
        case .editList, .editSublist: return true
        default: return false
        }
    }

    private var screenTitle: String {
        switch mode {
        case .createList: return "New List"
        case .editList: return "Edit List"
        case .createSublist: return "Add Gratitude"
        case .editSublist: return "Edit Gratitude"
        }
    }

    private var placeholder: String {
        switch mode {
        case .createList, .editList: return "List name"
        case .createSublist, .editSublist: return "I'm grateful for..."
        }
    }

    private var addMoreTitle: String {
        mode == .createList ? "Add Another List" : "Add Another"
    }

    private var allFilled: Bool {
        fields.allSatisfy {
            !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: screenTitle, onBack: { dismiss() })

            ScrollView {
                VStack(spacing: 14) {
                    ForEach($fields) { $field in
                        TextField(
                            "",
                            text: $field.text,
                            prompt: Text(placeholder)
                                .foregroundColor(Theme.textSecondary)
                        )
                        .textInputAutocapitalization(.sentences)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.text)
                        .tint(Theme.accent)
                        .padding(.horizontal, 18)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(
                                cornerRadius: Theme.corner,
                                style: .continuous
                            )
                            .fill(Theme.surface)
                        )
                        .overlay(
                            RoundedRectangle(
                                cornerRadius: Theme.corner,
                                style: .continuous
                            )
                            .stroke(
                                focusedID == field.id
                                    ? Theme.accent : Theme.stroke,
                                lineWidth: 1.5
                            )
                        )
                        .focused($focusedID, equals: field.id)
                    }

                    if !isEdit {
                        Button {
                            let new = TaskField(text: "")
                            withAnimation(.easeOut(duration: 0.15)) {
                                fields.append(new)
                            }
                            focusedID = new.id
                        } label: {
                            Label(addMoreTitle, systemImage: "plus")
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }

                    Button("Save") { handleSave() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!allFilled)
                        .opacity(allFilled ? 1 : 0.45)
                }
                .padding(.horizontal, Theme.side)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(AppBackground())
        .onAppear {
            switch mode {
            case .createList, .createSublist:
                fields = [TaskField(text: "")]
            case .editList(let parent):
                fields = [TaskField(text: parent.title)]
            case .editSublist(_, let sub):
                fields = [TaskField(text: sub.title)]
            }
            focusedID = fields.first?.id
        }
    }

    private func handleSave() {
        let titles =
            fields
            .map(\.text)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !titles.isEmpty else { return }

        switch mode {
        case .createList:

            titles.forEach { model.addList(title: $0) }

        case .editList(let parent):
            model.editListTitle(id: parent.id, newTitle: titles.first!)

        case .createSublist(let parentID):

            titles.forEach { model.addSublist(parentID: parentID, title: $0) }

        case .editSublist(let parentID, let sub):
            model.editSublistTitle(
                parentID: parentID,
                subID: sub.id,
                newTitle: titles.first!
            )
        }

        dismiss()
    }
}

#Preview {
    AddGratitude(mode: .createList)
        .environmentObject(TasksModel())
}
