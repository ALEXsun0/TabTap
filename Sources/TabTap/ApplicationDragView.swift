import AppKit

@MainActor
final class ApplicationDragView: NSView, NSDraggingSource {
    private let applicationURL: URL
    private let iconView = NSImageView()

    init(applicationURL: URL) {
        self.applicationURL = applicationURL
        super.init(frame: .zero)

        iconView.image = NSWorkspace.shared.icon(forFile: applicationURL.path)
        iconView.imageScaling = .scaleProportionallyUpOrDown
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let instructionLabel = NSTextField(
            wrappingLabelWithString: "拖动 TabTap 图标到当前权限的应用列表"
        )
        instructionLabel.font = .systemFont(
            ofSize: NSFont.smallSystemFontSize,
            weight: .medium
        )

        let hintLabel = NSTextField(
            wrappingLabelWithString: "同一图标可用于“辅助功能”和“输入监控”。"
        )
        hintLabel.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        hintLabel.textColor = .secondaryLabelColor

        let textStack = NSStackView(views: [instructionLabel, hintLabel])
        textStack.orientation = .vertical
        textStack.alignment = .leading
        textStack.spacing = 3

        let dragIndicator = NSImageView()
        dragIndicator.image = systemSymbol("hand.draw", pointSize: 17)
        dragIndicator.contentTintColor = .tertiaryLabelColor
        dragIndicator.translatesAutoresizingMaskIntoConstraints = false

        let stack = NSStackView(views: [iconView, textStack, dragIndicator])
        stack.orientation = .horizontal
        stack.alignment = .centerY
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 54),
            iconView.heightAnchor.constraint(equalToConstant: 54),
            dragIndicator.widthAnchor.constraint(equalToConstant: 22),
            dragIndicator.heightAnchor.constraint(equalToConstant: 22),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel("拖动 TabTap 到当前权限的应用列表")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .openHand)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func mouseDragged(with event: NSEvent) {
        let draggingItem = NSDraggingItem(pasteboardWriter: applicationURL as NSURL)
        let iconFrame = iconView.convert(iconView.bounds, to: self)
        draggingItem.setDraggingFrame(iconFrame, contents: iconView.image)

        beginDraggingSession(
            with: [draggingItem],
            event: event,
            source: self
        ).animatesToStartingPositionsOnCancelOrFail = true
    }

    func draggingSession(
        _ session: NSDraggingSession,
        sourceOperationMaskFor context: NSDraggingContext
    ) -> NSDragOperation {
        .copy
    }

    func ignoreModifierKeys(for session: NSDraggingSession) -> Bool {
        true
    }
}
