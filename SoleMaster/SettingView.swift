import Combine
import SwiftUI
import UIKit

struct SettingView: View {

    @Environment(\.openURL) private var openURL
    @EnvironmentObject var reminder: ReminderManager
    @State private var showShare = false
    @State private var legal: LegalDocument? = nil

    var body: some View {
        VStack(spacing: 14) {
            ScreenHeader(title: "Settings")

            reminderCard

            if Constants.appURL != nil {
                SettingsRow(
                    icon: "app_ic_share",
                    title: "Share app",
                    action: { showShare = true }
                )
            }
            SettingsRow(
                systemIcon: "envelope.fill",
                title: "Contact us",
                action: {
                    if let url = Constants.supportURL { openURL(url) }
                }
            )
            SettingsRow(
                icon: "app_ic_terms",
                title: "Terms of Use",
                action: { legal = .terms }
            )
            SettingsRow(
                icon: "app_ic_privacy",
                title: "Privacy Policy",
                action: { legal = .privacy }
            )

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task { await reminder.refresh() }
        .fullScreenCover(item: $legal) { LegalView(document: $0) }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: Constants.shareItems)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var reminderCard: some View {
        VStack(spacing: 0) {
            Toggle(
                isOn: Binding(
                    get: { reminder.isOn },
                    set: { on in
                        if on {
                            Task { await reminder.enable() }
                        } else {
                            reminder.disable()
                        }
                    }
                )
            ) {
                HStack(spacing: 14) {
                    Image(systemName: "bell.fill")
                        .foregroundColor(Theme.accent)
                        .frame(width: 24, height: 24)
                    Text("Daily reminder")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Theme.text)
                }
            }
            .tint(Theme.violet)
            .frame(height: 60)

            if reminder.isOn {
                Rectangle().fill(Theme.stroke).frame(height: 1)
                DatePicker(
                    "Time",
                    selection: Binding(
                        get: { reminder.time },
                        set: { date in
                            Task { await reminder.setTime(date) }
                        }
                    ),
                    displayedComponents: .hourAndMinute
                )
                .font(.system(size: 16))
                .foregroundColor(Theme.text)
                .frame(height: 60)
            }
        }
        .padding(.horizontal, 24)
        .cardSurface()
        .padding(.horizontal, Theme.side)
    }
}

struct SettingsRow: View {
    var icon: String = ""
    var systemIcon: String? = nil
    let title: String
    let action: () -> Void

    private let corner: CGFloat = Theme.corner

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Group {
                    if let systemIcon {
                        Image(systemName: systemIcon)
                    } else {
                        Image(icon)
                            .resizable()
                            .renderingMode(.template)
                    }
                }
                .foregroundColor(Theme.accent)
                .frame(width: 24, height: 24)

                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
            }
            .padding(.horizontal, 24)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(Theme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(Theme.stroke, lineWidth: 1)
            )
            .contentShape(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
            )
        }
        .buttonStyle(ScaleCapsuleStyle())
        .padding(.horizontal, Theme.side)
    }
}

private struct ScaleCapsuleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
    }
    func updateUIViewController(
        _ vc: UIActivityViewController,
        context: Context
    ) {}
}

#Preview {
    SettingView()
        .environmentObject(ReminderManager())
        .background(AppBackground())
}
