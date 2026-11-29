import CFSkinKit
import SwiftUI

/// The same constants work in SwiftUI. Every helper observes `Skin.observable` by itself.
struct SwiftUIDemoView: View {
    var body: some View {
        HStack(spacing: 12) {
            SkinImageView(.badge)
                .frame(width: 32, height: 32)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                SkinLabel(.greeting_name("SwiftUI"))
                    .skinFont(.body16M)
                    .skinForeground(.textPrimary)
                SkinLabel(.swiftui_caption)
                    .skinFont(.caption13)
                    .skinForeground(.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .skinBackground(.surface)
    }
}
