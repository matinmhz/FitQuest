import SwiftUI

extension View {
    @ViewBuilder
    func fitQuestInlineTitle() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}
