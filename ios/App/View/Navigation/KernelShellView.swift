import SwiftUI

/// Signed-in shell for the kernel Identity exemplar: binds the shell nav
/// config (mirroring the web `shellNavSections`) and the destination views
/// into the generic NavigationShellView. Products edit the nav data and the
/// content switch — not the shell chrome (see docs/shell.md).
struct KernelShellView: View {
  @EnvironmentObject private var appComponents: AppComponents
  @EnvironmentObject private var sessionStore: SessionStore
  @EnvironmentObject private var runStore: RunStore

  @State private var selectedItemId = KernelNav.runId

  private enum KernelNav {
    static let runId = "/run"
    static let feedId = "/feed"
    static let projectsId = "/projects"
    static let usersId = "/users"
    static let settingsId = "/settings"

    static let sections: [ShellNavSection] = [
      ShellNavSection(
        id: "workspace",
        items: [
          ShellNavItem(id: runId, label: "Run", systemImage: "figure.run", hotkey: "r"),
          ShellNavItem(id: feedId, label: "Feed", systemImage: "list.bullet.rectangle", hotkey: "f"),
        ]
      ),
      ShellNavSection(
        id: "account",
        items: [
          ShellNavItem(id: settingsId, label: "Settings", systemImage: "gearshape", hotkey: "s")
        ]
      ),
    ]
  }

  var body: some View {
    NavigationShellView(
      title: appConfig.appName,
      sections: KernelNav.sections,
      profile: profile,
      selectedItemId: $selectedItemId
    ) { itemId in
      switch itemId {
      case KernelNav.feedId:
        FeedView()
      case KernelNav.settingsId:
        SettingsView()
      default:
        RunView(onSaved: { selectedItemId = KernelNav.feedId })
      }
    }
    .onChange(of: runStore.requestedTab) { _, tab in
      switch tab {
      case .run: selectedItemId = KernelNav.runId
      case .feed: selectedItemId = KernelNav.feedId
      case nil: break
      }
      runStore.requestedTab = nil
    }
  }

  private var profile: ShellProfile? {
    guard let user = sessionStore.state.hydratedUser else {
      return nil
    }
    return ShellProfile(
      label: user.displayName,
      sublabel: nil,
      avatarURL: Self.avatarURL(avatarUploadId: user.avatarUploadId),
      items: [
        ShellProfileMenuItem(id: KernelNav.settingsId, label: "Account settings", systemImage: "gearshape") {
          selectedItemId = KernelNav.settingsId
        }
      ],
      onSignOut: {
        Task {
          await appComponents.auth.signOut()
        }
      }
    )
  }

  /// PUBLIC avatar uploads serve from the storage kernel's stable file URL
  /// (web twin: AppLayout's avatarUrl via buildPublicFileUrl).
  static func avatarURL(avatarUploadId: String?) -> URL? {
    guard
      let avatarUploadId,
      let endpoint = StorageUploadClient.endpoint(graphqlURL: appConfig.graphqlURL)
    else {
      return nil
    }
    return StorageUploadClient.publicFileURL(endpoint: endpoint, uploadId: avatarUploadId)
  }
}
