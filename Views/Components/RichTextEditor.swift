import SwiftUI
import UIKit

struct RichTextEditor: View {
    @Binding var attributedText: NSAttributedString
    @State private var isBold = false
    @State private var isItalic = false
    @State private var isUnderline = false
    @State private var characterCount: Int = 0

    private let maxCharacters = 2000

    var body: some View {
        VStack(spacing: 0) {
            // 工具栏
            HStack(spacing: 16) {
                FormatButton(title: "B", isAction: $isBold) {
                    toggleBold()
                }

                FormatButton(title: "I", isAction: $isItalic) {
                    toggleItalic()
                }

                FormatButton(title: "U", isAction: $isUnderline) {
                    toggleUnderline()
                }

                Spacer()
            }
            .padding()
            .background(Color(.systemGray6))

            // 编辑器
            RichTextRepresentable(text: $attributedText, updateCount: { count in
                characterCount = count
            })
            .frame(minHeight: 200)

            // 字符计数
            HStack {
                Spacer()

                Text("\(characterCount) / \(maxCharacters)")
                    .font(.caption)
                    .foregroundStyle(characterCount > maxCharacters * 9 / 10 ? .orange : .secondary)
            }
            .padding()
        }
    }

    private func toggleBold() {
        let mutable = NSMutableAttributedString(attributedString: attributedText)
        let range = NSRange(location: 0, length: mutable.length)

        if isBold {
            mutable.removeAttribute(.font, range: range)
        } else {
            mutable.addAttribute(.font, value: UIFont.boldSystemFont(ofSize: 17), range: range)
        }

        attributedText = mutable
        isBold.toggle()
    }

    private func toggleItalic() {
        let mutable = NSMutableAttributedString(attributedString: attributedText)
        let range = NSRange(location: 0, length: mutable.length)

        if isItalic {
            mutable.removeAttribute(.font, range: range)
        } else {
            mutable.addAttribute(.font, value: UIFont.italicSystemFont(ofSize: 17), range: range)
        }

        attributedText = mutable
        isItalic.toggle()
    }

    private func toggleUnderline() {
        let mutable = NSMutableAttributedString(attributedString: attributedText)
        let range = NSRange(location: 0, length: mutable.length)

        if isUnderline {
            mutable.removeAttribute(.underlineStyle, range: range)
        } else {
            mutable.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)
        }

        attributedText = mutable
        isUnderline.toggle()
    }
}

struct FormatButton: View {
    let title: String
    @Binding var isAction: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(width: 36, height: 36)
                .background(isAction ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isAction ? .white : .primary)
                .clipShape(Circle())
        }
    }
}

struct RichTextRepresentable: UIViewRepresentable {
    @Binding var text: NSAttributedString
    let updateCount: (Int) -> Void

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = .systemFont(ofSize: 17)
        textView.isScrollEnabled = true
        textView.isEditable = true
        textView.isUserInteractionEnabled = true
        textView.backgroundColor = .clear
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.attributedText.string != text.string {
            uiView.attributedText = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, updateCount: updateCount)
    }

    class Coordinator: NSObject, UITextViewDelegate {
        @Binding var text: NSAttributedString
        let updateCount: (Int) -> Void

        init(text: Binding<NSAttributedString>, updateCount: @escaping (Int) -> Void) {
            self._text = text
            self.updateCount = updateCount
        }

        func textViewDidChange(_ textView: UITextView) {
            text = textView.attributedText
            updateCount(textView.text.count)
        }
    }
}

#Preview {
    RichTextEditor(attributedText: .constant(NSAttributedString(string: "测试富文本编辑器")))
}
