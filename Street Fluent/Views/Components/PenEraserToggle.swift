import SwiftUI

/// Pen and eraser side by side; the active tool is filled in.
struct PenEraserToggle: View {
    @Binding var isErasing: Bool
    var size: CGFloat = 48

    var body: some View {
        HStack(spacing: 0) {
            option("pencil.tip", label: AppStrings.pen, selectsEraser: false)
            option("eraser", label: AppStrings.eraser, selectsEraser: true)
        }
        .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 12))
    }

    private func option(_ icon: String, label: String, selectsEraser: Bool) -> some View {
        let isSelected = isErasing == selectsEraser

        return Button {
            isErasing = selectsEraser
        } label: {
            Image(systemName: icon)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .frame(width: size, height: size)
                .background(isSelected ? Color.slate : .clear,
                            in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
