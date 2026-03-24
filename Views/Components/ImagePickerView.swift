import SwiftUI
import PhotosUI

struct ImagePickerView: View {
    @Binding var selectedItems: [PhotosPickerItem]
    @Binding var selectedImages: [Data]

    var body: some View {
        PhotosPicker(
            selection: $selectedItems,
            maxSelectionCount: 9,
            matching: .images
        ) {
            VStack(spacing: 8) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.title2)

                Text("选择图片")
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .onChange(of: selectedItems) { _, newItems in
            Task {
                await loadImages(from: newItems)
            }
        }
    }

    private func loadImages(from items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self) {
                selectedImages.append(data)
            }
        }
    }
}
