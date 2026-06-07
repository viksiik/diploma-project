import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    @StateObject private var profileVM = ProfileViewModel()

    @State private var showEditProfile = false
    @State private var showLogoutConfirm = false

    var body: some View {
        NavigationStack {
            Form {
                profileSection
                appearanceSection
                languageSection
                aboutSection
                logoutSection
            }
            .navigationTitle(L.t("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L.t("common.done")) { dismiss() }
                }
            }
            .task { await profileVM.load() }
            .sheet(isPresented: $showEditProfile, onDismiss: {
                Task { await profileVM.load() }
            }) {
                EditProfileView()
                    .preferredColorScheme(settings.theme.colorScheme)
            }
            .confirmationDialog(
                L.t("settings.logoutConfirm"),
                isPresented: $showLogoutConfirm,
                titleVisibility: .visible
            ) {
                Button(L.t("settings.logout"), role: .destructive) {
                    authManager.signOut()
                    dismiss()
                }
                Button(L.t("common.cancel"), role: .cancel) { }
            }
        }

        .id(settings.theme)
        .preferredColorScheme(settings.theme.colorScheme)
    }

    private var profileSection: some View {
        Section {
            HStack(spacing: 14) {
                Circle()
                    .fill(AppColor.primaryBlue.opacity(0.15))
                    .frame(width: 56, height: 56)
                    .overlay(
                        Text(profileVM.initials)
                            .font(.title3.bold())
                            .foregroundColor(AppColor.primaryBlue)
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(profileVM.name.isEmpty ? L.t("common.loading") : profileVM.name)
                        .font(.headline)
                    Text(profileVM.email)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(.vertical, 4)

            Button {
                showEditProfile = true
            } label: {
                Label(L.t("settings.editProfile"), systemImage: "pencil")
            }
        }
    }

    private var appearanceSection: some View {
        Section(L.t("settings.appearance")) {
            ForEach(AppTheme.allCases) { theme in
                Button {
                    settings.theme = theme
                } label: {
                    HStack {
                        Image(systemName: theme.icon)
                            .foregroundColor(AppColor.primaryBlue)
                            .frame(width: 24)
                        Text(theme.title)
                        Spacer()
                        if settings.theme == theme {
                            Image(systemName: "checkmark")
                                .foregroundColor(AppColor.primaryBlue)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var languageSection: some View {
        Section {
            ForEach(AppLanguage.allCases) { lang in
                Button {
                    settings.language = lang
                } label: {
                    HStack(spacing: 12) {
                        Text(lang.flag).font(.title2)
                        Text(lang.title)
                        Spacer()
                        if settings.language == lang {
                            Image(systemName: "checkmark")
                                .foregroundColor(AppColor.primaryBlue)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text(L.t("settings.language"))
        } footer: {
            Text(L.t("settings.languageFooter"))
        }
    }

    private var aboutSection: some View {
        Section(L.t("settings.about")) {
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(AppColor.primaryBlue)
                    .frame(width: 24)
                Text(L.t("settings.version"))
                Spacer()
                Text(Bundle.main.appVersion).foregroundColor(.gray)
            }
            Link(destination: URL(string: "mailto:support@zenplate.app")!) {
                HStack {
                    Image(systemName: "envelope")
                        .foregroundColor(AppColor.primaryBlue)
                        .frame(width: 24)
                    Text(L.t("settings.support"))
                    Spacer()
                    Image(systemName: "arrow.up.right").foregroundColor(.gray).font(.caption)
                }
            }
            .foregroundColor(AppColor.textMain)
            Link(destination: URL(string: "https://zenplate.app/privacy")!) {
                HStack {
                    Image(systemName: "lock.shield")
                        .foregroundColor(AppColor.primaryBlue)
                        .frame(width: 24)
                    Text(L.t("settings.privacy"))
                    Spacer()
                    Image(systemName: "arrow.up.right").foregroundColor(.gray).font(.caption)
                }
            }
            .foregroundColor(AppColor.textMain)
        }
    }

    private var logoutSection: some View {
        Section {
            Button {
                showLogoutConfirm = true
            } label: {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text(L.t("settings.logout"))
                    Spacer()
                }
                .foregroundColor(.red)
            }
        }
    }
}

extension Bundle {
    var appVersion: String {
        let v = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
}
