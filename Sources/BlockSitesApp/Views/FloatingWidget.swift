import SwiftUI
import AppKit
import Combine

/// Floating widget shown only while a session runs: a small capsule docked
/// to the right edge of the screen (time left + ring) that expands into a
/// card on hover. Lives in a borderless, non-activating `NSPanel` that
/// floats over every Space and full-screen app without stealing focus.
///
/// - Off in Settings ("Widget flotante") → never shown.
/// - The card's × hides it until the next session.
/// - Draggable vertically; the position is remembered.
@MainActor
final class FloatingWidgetController {
    static let shared = FloatingWidgetController()

    private static let topOffsetKey = "floatingWidgetTopOffset"
    private static let margin: CGFloat = 10

    private var panel: WidgetPanel?
    private let model = FloatingWidgetModel()
    private var cancellables = Set<AnyCancellable>()
    private weak var viewModel: BlockViewModel?
    private var openMainWindow: () -> Void = {}
    /// Start time of the session the user hid the widget for.
    private var dismissedSessionStart: Date?
    private var dragStart: (mouseY: CGFloat, originY: CGFloat)?
    private var shrinkWork: DispatchWorkItem?

    /// Wires the widget to the view model. Safe to call more than once.
    func attach(_ viewModel: BlockViewModel, openMainWindow: @escaping () -> Void) {
        self.openMainWindow = openMainWindow
        guard self.viewModel !== viewModel else { return }
        self.viewModel = viewModel
        cancellables.removeAll()

        viewModel.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.place(size: self?.panel?.frame.size ?? .zero) }
            .store(in: &cancellables)
        refresh()
    }

    // MARK: - State

    private var enabled: Bool {
        UserDefaults.standard.object(forKey: AppSettings.showFloatingWidgetKey) as? Bool ?? true
    }

    private func refresh() {
        guard let vm = viewModel else { return }
        let config = vm.config
        if !vm.isBlocking { dismissedSessionStart = nil }
        let visible = enabled && vm.isBlocking && config != nil && dismissedSessionStart != config?.startTime

        guard visible, let config else {
            hide()
            return
        }

        model.remaining = TimeFormatterBridge.countdown(vm.remainingSeconds)
        model.fraction = 1 - vm.progress
        model.endTime = TimeFormatterBridge.clock(config.endTime)
        model.siteCount = config.sites.count
        show()
    }

    private func show() {
        if panel == nil { makePanel() }
        guard let panel, !panel.isVisible else { return }
        model.expanded = false
        place(size: panel.contentView?.fittingSize ?? panel.frame.size)
        panel.orderFrontRegardless()
    }

    private func hide() {
        guard let panel, panel.isVisible else { return }
        model.expanded = false
        panel.orderOut(nil)
    }

    // MARK: - Panel

    private func makePanel() {
        let panel = WidgetPanel(contentRect: NSRect(x: 0, y: 0, width: 100, height: 40),
                                styleMask: [.borderless, .nonactivatingPanel],
                                backing: .buffered, defer: true)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isMovable = false

        let root = FloatingWidgetView(
            model: model,
            onOpen: { [weak self] in self?.openMainWindow() },
            onHide: { [weak self] in
                self?.dismissedSessionStart = self?.viewModel?.config?.startTime
                self?.refresh()
            },
            onDrag: { [weak self] phase in self?.drag(phase) },
            onSize: { [weak self] size in self?.resize(to: size) }
        )
        let container = HoverTrackingView(rootView: root) { [weak self] inside in
            self?.model.setHovering(inside)
        }
        panel.contentView = container
        self.panel = panel
    }

    /// Keeps the panel the size of its content, anchored at its top-right
    /// corner. Shrinking waits for the collapse animation to finish.
    private func resize(to size: CGSize) {
        guard let panel, size.width > 0, size.height > 0 else { return }
        shrinkWork?.cancel()
        let current = panel.frame.size
        if size.width >= current.width && size.height >= current.height || !panel.isVisible {
            place(size: size)
        } else {
            let work = DispatchWorkItem { [weak self] in self?.place(size: size) }
            shrinkWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
        }
    }

    private var screenFrame: NSRect {
        (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
    }

    /// Docks the panel to the right edge at the remembered height.
    private func place(size: CGSize) {
        guard let panel, size.width > 0 else { return }
        let vf = screenFrame
        let defaults = UserDefaults.standard
        let offset = defaults.object(forKey: Self.topOffsetKey) as? CGFloat ?? vf.height * 0.35
        let top = min(vf.maxY - Self.margin, max(vf.minY + Self.margin + size.height - 2 * FloatingWidgetView.shadowPad, vf.maxY - offset))
        // The view keeps `shadowPad` of transparent room for its shadow.
        let pad = FloatingWidgetView.shadowPad
        let frame = NSRect(x: vf.maxX - Self.margin - size.width + pad, y: top - size.height + pad,
                           width: size.width, height: size.height)
        panel.setFrame(frame, display: true)
    }

    private func drag(_ phase: WidgetDragPhase) {
        guard let panel else { return }
        let mouseY = NSEvent.mouseLocation.y
        switch phase {
        case .changed:
            if dragStart == nil { dragStart = (mouseY, panel.frame.origin.y) }
            guard let start = dragStart else { return }
            let vf = screenFrame
            var origin = panel.frame.origin
            let pad = FloatingWidgetView.shadowPad
            origin.y = min(vf.maxY - Self.margin - panel.frame.height + pad,
                           max(vf.minY + Self.margin - pad, start.originY + mouseY - start.mouseY))
            panel.setFrameOrigin(origin)
        case .ended:
            dragStart = nil
            UserDefaults.standard.set(screenFrame.maxY - panel.frame.maxY + FloatingWidgetView.shadowPad, forKey: Self.topOffsetKey)
        }
    }
}

/// Never becomes key or main: clicks don't take focus from the app in front.
final class WidgetPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Hosts the SwiftUI widget and reports pointer enter/exit even while the
/// app is inactive (SwiftUI hover only tracks in the key window).
final class HoverTrackingView<Content: View>: NSView {
    private let hosting: NSHostingView<Content>
    private let onHover: (Bool) -> Void

    init(rootView: Content, onHover: @escaping (Bool) -> Void) {
        hosting = NSHostingView(rootView: rootView)
        self.onHover = onHover
        super.init(frame: .zero)
        hosting.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hosting)
        NSLayoutConstraint.activate([
            hosting.topAnchor.constraint(equalTo: topAnchor),
            hosting.trailingAnchor.constraint(equalTo: trailingAnchor),
            hosting.leadingAnchor.constraint(equalTo: leadingAnchor),
            hosting.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        addTrackingArea(NSTrackingArea(rect: .zero,
                                       options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var fittingSize: NSSize { hosting.fittingSize }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseEntered(with event: NSEvent) { onHover(true) }
    override func mouseExited(with event: NSEvent) { onHover(false) }
}

// MARK: - Model

@MainActor
final class FloatingWidgetModel: ObservableObject {
    @Published var expanded = false
    @Published var remaining = ""
    @Published var fraction: Double = 1
    @Published var endTime = ""
    @Published var siteCount = 0

    private var pending: DispatchWorkItem?

    /// Expands after a short dwell (so a quick click on the capsule opens
    /// the app) and collapses shortly after the pointer leaves.
    func setHovering(_ inside: Bool) {
        pending?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.expanded != inside else { return }
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) { self.expanded = inside }
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + (inside ? 0.18 : 0.25), execute: work)
    }
}

enum WidgetDragPhase { case changed, ended }

// MARK: - Views

struct FloatingWidgetView: View {
    @ObservedObject var model: FloatingWidgetModel
    var onOpen: () -> Void
    var onHide: () -> Void
    var onDrag: (WidgetDragPhase) -> Void
    var onSize: (CGSize) -> Void

    /// Transparent room around the widget for its shadow.
    static let shadowPad: CGFloat = 16
    private static let fill = Color(.sRGB, red: 14 / 255, green: 16 / 255, blue: 18 / 255, opacity: 0.92)

    var body: some View {
        content
            .fixedSize()
            .padding(Self.shadowPad)
            .background(GeometryReader { geo in
                Color.clear
                    .onAppear { onSize(geo.size) }
                    .onChange(of: geo.size) { onSize($0) }
            })
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        ZStack(alignment: .topTrailing) {
            if model.expanded {
                card
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.85, anchor: .topTrailing)),
                                            removal: .opacity))
            } else {
                pill
                    .transition(.opacity)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 3)
                .onChanged { _ in onDrag(.changed) }
                .onEnded { _ in onDrag(.ended) }
        )
    }

    private func surface<S: Shape>(_ shape: S) -> some View {
        shape.fill(Self.fill)
            .overlay(shape.stroke(Theme.borderStrong, lineWidth: 1))
            .shadow(color: .black.opacity(0.45), radius: 15, y: 10)
    }

    private var pill: some View {
        HStack(spacing: 8) {
            WidgetRing(fraction: model.fraction, size: 28)
            Text(model.remaining)
                .font(.system(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.foreground)
        }
        .padding(.leading, 6)
        .padding(.trailing, 14)
        .frame(height: 40)
        .background(surface(Capsule()))
        .contentShape(Capsule())
        .onTapGesture(perform: onOpen)
        .accessibilityElement()
        .accessibilityLabel(Text("Null Mode: quedan \(model.remaining)"))
        .accessibilityHint(Text("Abre Null Mode"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onOpen() }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                WidgetRing(fraction: model.fraction, size: 36)
                VStack(alignment: .leading, spacing: 0) {
                    Text(model.remaining)
                        .font(Theme.display(22, .heavy))
                        .monospacedDigit()
                        .chrome()
                        .lineLimit(1)
                    Text("hasta las \(model.endTime)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                Button(action: onHide) {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(Theme.tile))
                        .overlay(Circle().stroke(Theme.borderStrong))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Ocultar hasta la próxima sesión")
                .accessibilityLabel(Text("Ocultar widget"))
            }
            HStack(spacing: 12) {
                // Every session is strict (it can't be cancelled).
                MetaLabel("lock", "Estricto")
                MetaLabel("globe", TimeFormatterBridge.sites(model.siteCount))
            }
            Button(action: onOpen) {
                Text("Abrir Null Mode")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.mist)
                    .frame(maxWidth: .infinity)
                    .frame(height: 28)
                    .overlay(Capsule().stroke(Theme.borderStrong))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(width: 220)
        .background(surface(RoundedRectangle(cornerRadius: 20, style: .continuous)))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Null Mode"))
    }
}

/// ∅ glyph inside a ring that drains with the time left.
struct WidgetRing: View {
    var fraction: Double
    var size: CGFloat

    var body: some View {
        let r = size * 12 / 28
        ZStack {
            Circle().stroke(Theme.borderStrong, lineWidth: 2.5)
                .frame(width: r * 2, height: r * 2)
            Circle()
                .trim(from: 0, to: CGFloat(max(0, min(1, fraction))))
                .stroke(Theme.liveGreen, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: r * 2, height: r * 2)
                .animation(.linear(duration: 1), value: fraction)
            NullGlyph()
                .stroke(Theme.foreground, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .frame(width: size * 16 / 28, height: size * 16 / 28)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
