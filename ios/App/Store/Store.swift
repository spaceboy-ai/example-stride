import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
  let appAlertStore: AppAlertStore
  let sessionStore: SessionStore
  let aiChatStore: AiChatStore
  let aiVoiceStore: AiVoiceStore
  let billingStore: BillingStore
  let avatarStore: AvatarStore
  let runStore: RunStore
  let feedStore: FeedStore

  init() {
    self.appAlertStore = AppAlertStore()
    self.sessionStore = SessionStore()
    self.aiChatStore = AiChatStore()
    self.aiVoiceStore = AiVoiceStore()
    self.billingStore = BillingStore()
    self.avatarStore = AvatarStore()
    self.runStore = RunStore()
    self.feedStore = FeedStore()
  }
}
