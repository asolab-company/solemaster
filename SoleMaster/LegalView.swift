import SwiftUI

struct LegalView: View {
    @Environment(\.dismiss) private var dismiss
    let document: LegalDocument

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: document.title, onBack: { dismiss() })

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Last updated: \(LegalDocument.updated)")
                        .font(.footnote)
                        .foregroundColor(Theme.textSecondary)

                    ForEach(document.sections) { section in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(section.title)
                                .font(.headline)
                                .foregroundColor(Theme.text)
                            Text(section.text)
                                .font(.body)
                                .foregroundColor(Theme.textSecondary)
                                .textSelection(.enabled)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.side)
                .padding(.vertical, 12)
            }
        }
        .background(AppBackground())
    }
}

#Preview {
    LegalView(document: .privacy)
}
