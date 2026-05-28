import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BreathingSession.date, order: .reverse) private var breathingSessions: [BreathingSession]
    @Query(sort: \JournalEntry.date, order: .reverse) private var journalEntries: [JournalEntry]
    @Query(sort: \AttachmentRecord.date, order: .reverse) private var attachmentRecords: [AttachmentRecord]

    enum Tab: Hashable {
        case breathing, journal, attachment, progress, reminders
    }

    private var todayBreathingDone: Bool {
        breathingSessions.first.map { Calendar.current.isDateInToday($0.date) } ?? false
    }

    private var todayJournalDone: Bool {
        journalEntries.first?.isToday ?? false
    }

    private var todayAttachmentDone: Bool {
        attachmentRecords.first.map { Calendar.current.isDateInToday($0.date) } ?? false
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundColor
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        VStack(spacing: 16) {
                            Text("止念•观心")
                                .font(.system(size: 40, weight: .ultraLight, design: .serif))
                                .foregroundColor(Theme.softWhite)
                                .tracking(8)

                            if Theme.isNightMode {
                                Theme.caption("夜间观心")
                            }
                        }
                        .padding(.top, 40)

                        VStack(spacing: 12) {
                            Theme.quote("\"\(AppContent.dailyWisdomQuote())\"")
                                .padding(.horizontal, 24)
                        }
                        .padding(.vertical, 20)

                        VStack(alignment: .leading, spacing: 12) {
                            Theme.caption("今日状态")
                                .padding(.leading, 4)

                            HStack(spacing: 16) {
                                StatusBadge(title: "呼吸", done: todayBreathingDone)
                                StatusBadge(title: "日记", done: todayJournalDone)
                                StatusBadge(title: "观察", done: todayAttachmentDone)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)

                        VStack(spacing: 16) {
                            NavigationLink(value: Tab.breathing) {
                                MenuCard(icon: "wind", title: "呼吸练习", subtitle: "回到当下，观察呼吸", done: todayBreathingDone)
                            }
                            NavigationLink(value: Tab.journal) {
                                MenuCard(icon: "book.closed", title: "每日三问", subtitle: "觉察快乐、焦虑与追逐", done: todayJournalDone)
                            }
                            NavigationLink(value: Tab.attachment) {
                                MenuCard(icon: "eye", title: "执着观察", subtitle: "看清执念的本质", done: todayAttachmentDone)
                            }
                            NavigationLink(value: Tab.progress) {
                                MenuCard(icon: "chart.line.uptrend.xyaxis", title: "练习记录", subtitle: "回顾你的观心之旅", done: false, showCheckmark: false)
                            }
                            NavigationLink(value: Tab.reminders) {
                                MenuCard(icon: "bell", title: "正念提醒", subtitle: "设定每日提醒时间", done: false, showCheckmark: false)
                            }
                        }
                        .padding(.horizontal, 24)

                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationDestination(for: Tab.self) { tab in
                switch tab {
                case .breathing:  BreathingView()
                case .journal:    JournalView()
                case .attachment: AttachmentView()
                case .progress:   ProgressView()
                case .reminders:  ReminderSettingsView()
                }
            }
        }
    }
}

struct StatusBadge: View {
    let title: String
    let done: Bool

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(done ? Theme.gold : Theme.faintWhite)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.system(size: 13, weight: .light))
                .foregroundColor(done ? Theme.softWhite : Theme.subtleWhite)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.white.opacity(0.05)))
    }
}

struct MenuCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let done: Bool
    var showCheckmark: Bool = true

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .light))
                .foregroundColor(Theme.gold)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(Theme.softWhite)
                Text(subtitle)
                    .font(.system(size: 13, weight: .light))
                    .foregroundColor(Theme.mutedWhite)
            }

            Spacer()

            if showCheckmark && done {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.gold.opacity(0.7))
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .light))
                .foregroundColor(Theme.subtleWhite)
        }
        .padding(20)
        .background(Theme.cardBackground)
        .overlay(Theme.goldBorder)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [BreathingSession.self, JournalEntry.self, AttachmentRecord.self], inMemory: true)
}
