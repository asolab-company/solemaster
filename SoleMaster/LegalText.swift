import Foundation

enum LegalDocument: String, Identifiable {
    case terms, privacy

    struct Section: Identifiable {
        let title: String
        let text: String
        var id: String { title }
    }

    static let updated = "December 30, 2026"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .terms: return "Terms of Use"
        case .privacy: return "Privacy Policy"
        }
    }

    var sections: [Section] {
        switch self {
        case .terms: return Self.termsSections
        case .privacy: return Self.privacySections
        }
    }

    private static let termsSections: [Section] = [
        .init(
            title: "Agreement",
            text:
                "These terms are an agreement between you and Deceba Nedelcu (\"we\", \"us\") about your use of the Sole Master app. By using the app you accept them. If you do not agree, please do not use the app."
        ),
        .init(
            title: "Your license",
            text:
                "We give you a personal, non-exclusive, non-transferable license to use the app on Apple devices that you own or control, as allowed by the App Store Terms of Service. You may not copy, resell, reverse engineer or modify the app, except where the law allows it."
        ),
        .init(
            title: "Your content",
            text:
                "Everything you write in the app belongs to you. It is stored on your device and we have no access to it. You are responsible for what you write."
        ),
        .init(
            title: "Keeping your entries safe",
            text:
                "Your entries exist only on your device and in any backups you make. If you delete the app, or lose or reset your device without a backup, we cannot restore them."
        ),
        .init(
            title: "Not medical advice",
            text:
                "Sole Master is a journaling tool. It does not provide medical or psychological advice, diagnosis or treatment. If you are struggling, please speak to a qualified professional. In an emergency, contact your local emergency services."
        ),
        .init(
            title: "Reminders",
            text:
                "Reminders depend on your device and its settings, and may be late or not appear. Do not rely on them for anything important."
        ),
        .init(
            title: "Our rights",
            text:
                "The app, its name, design and code belong to us or our licensors. These terms give you no rights to them beyond the license above."
        ),
        .init(
            title: "Changes to the app",
            text:
                "We may update, change or stop offering the app. We may also update these terms; the date at the top shows the latest version. If you keep using the app after an update, the new terms apply."
        ),
        .init(
            title: "Liability",
            text:
                "The app is provided \"as is\". To the extent the law allows, we give no warranties and are not liable for indirect losses or for lost entries. Nothing in these terms limits liability that cannot be limited by law, or your rights as a consumer."
        ),
        .init(
            title: "Apple",
            text:
                "This agreement is between you and us, not Apple. Apple is not responsible for the app, its content, support, or any claims about it. If the app fails to meet an applicable warranty, you may notify Apple, which may refund the purchase price, if any. Apple and its subsidiaries are third-party beneficiaries of these terms and may enforce them. You confirm that you are not located in an embargoed country or on a restricted parties list."
        ),
        .init(
            title: "Law",
            text:
                "These terms are governed by the laws of the country where we are established. If you are a consumer, you also keep the mandatory protections of the country where you live, and may bring a claim in its courts."
        ),
        .init(
            title: "Contact",
            text:
                "Deceba Nedelcu\nsantosrafael200160@gmail.com"
        ),
    ]

    private static let privacySections: [Section] = [
        .init(
            title: "Who we are",
            text:
                "Sole Master is a gratitude journal published by Deceba Nedelcu (\"we\", \"us\"). This policy explains what happens to your information when you use the app."
        ),
        .init(
            title: "The short version",
            text:
                "Your journal stays on your device. The native journal has no accounts, no ads and no analytics, and it does not send your entries to us or to anyone else. Optional web content is described below."
        ),
        .init(
            title: "Optional web content",
            text:
                "At launch, the app may request a website address from Pastebin over HTTPS. When an address is available, it opens inside the app. Pastebin and the website receive ordinary connection information, such as your IP address, and handle it under their own privacy policies. Websites may store cookies and website data on your device. The app does not attach journal entries or advertising identifiers to these requests. Your journal remains stored on your device."
        ),
        .init(
            title: "What is stored on your device",
            text:
                "The app saves the lists and entries you write, their dates, your favorites, and your settings, such as the reminder time. This information is kept in the app's local storage. We cannot see it."
        ),
        .init(
            title: "Backups",
            text:
                "If you back up your device with iCloud or a computer, your journal may be included in that backup. Backups are controlled by you and handled by Apple under its own privacy policy."
        ),
        .init(
            title: "Reminders",
            text:
                "If you turn on the daily reminder, the app asks for permission to show notifications. Reminders are scheduled on your device and contain none of your entries. You can turn them off in the app or in iOS Settings at any time."
        ),
        .init(
            title: "Information from Apple",
            text:
                "Apple may give us download statistics and, if you chose to share diagnostics with app developers in iOS Settings, crash reports. These do not include your journal entries, and we do not use them to identify you."
        ),
        .init(
            title: "When you contact us",
            text:
                "If you email us, we receive your email address and whatever you write. We use this only to answer you, based on our legitimate interest in providing support, and keep it only as long as needed for that purpose. Our email provider processes the message on our behalf. We do not sell your information."
        ),
        .init(
            title: "Deleting your data",
            text:
                "You can delete any entry or list in the app. Deleting the app removes everything it stored on your device. Copies may remain in your device backups until you delete those. To have your support emails deleted, write to us."
        ),
        .init(
            title: "Your rights",
            text:
                "Depending on where you live, you may have the right to access, correct, delete or restrict the use of personal information we hold, or to object to its use. Because we have no access to your journal, this applies in practice to emails you have sent us. You can also complain to your local data protection authority."
        ),
        .init(
            title: "Children",
            text:
                "The app is not directed at children under 13, and we do not knowingly collect personal information from them."
        ),
        .init(
            title: "Changes",
            text:
                "If the way the app handles information changes, we will update this policy and the date at the top before or when the change takes effect."
        ),
        .init(
            title: "Contact",
            text:
                "Deceba Nedelcu\nsantosrafael200160@gmail.com"
        ),
    ]
}
