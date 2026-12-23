import AppKit
import AppLauncherKit
import SwiftUI

struct ResultRow: View {
    private static let shape = RoundedRectangle(cornerRadius: 12)

    let app: InstalledApp
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            icon.frame(width: 32, height: 32)
            Text(app.name)
                .font(.title3)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .foregroundStyle(isSelected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
        .background(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.clear), in: Self.shape)
        .contentShape(.rect)
    }

    private var icon: some View {
        let path = app.url.path(percentEncoded: false)
        let image = NSWorkspace.shared.icon(forFile: path)
        return Image(nsImage: image).resizable()
    }
}
