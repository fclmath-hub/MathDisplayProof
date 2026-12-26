import UIKit
import WebKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let external = connectingSceneSession.role == .windowExternalDisplayNonInteractive
        let config = UISceneConfiguration(name: external ? "Student" : "Teacher",
                                          sessionRole: connectingSceneSession.role)
        config.delegateClass = external ? StudentSceneDelegate.self : TeacherSceneDelegate.self
        return config
    }
}

@MainActor
final class LessonState {
    static let shared = LessonState()
    static let changed = Notification.Name("LessonStateChanged")
    private(set) var page = 1
    private(set) var parameter = 1.0
    private var displays = Set<String>()
    var externalCount: Int { displays.count }
    func setPage(_ number: Int) { page = max(1, min(2, number)); broadcast() }
    func setParameter(_ value: Double) { parameter = value; broadcast() }
    func setConnected(_ id: String, connected: Bool) {
        if connected { displays.insert(id) } else { displays.remove(id) }
        broadcast()
    }
    private func broadcast() {
        NotificationCenter.default.post(name: Self.changed, object: self)
    }
}

final class TeacherSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: ws)
        w.rootViewController = LessonController(teacher: true)
        window = w
        w.makeKeyAndVisible()
    }
}

final class StudentSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: ws)
        w.rootViewController = LessonController(teacher: false)
        window = w
        w.isHidden = false
        LessonState.shared.setConnected(session.persistentIdentifier, connected: true)
    }
    func sceneDidDisconnect(_ scene: UIScene) {
        LessonState.shared.setConnected(scene.session.persistentIdentifier, connected: false)
        window = nil
    }
}

final class LessonController: UIViewController, WKNavigationDelegate {
    private let teacher: Bool
    private let state = LessonState.shared
    private let web = WKWebView(frame: .zero)
    private let status = UILabel()
    private let slider = UISlider()
    private var ready = false
    #if HAS_IOS27_SDK
    private var displayRegistration: Any?
    #endif

    init(teacher: Bool) { self.teacher = teacher; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError("Use init(teacher:)") }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        web.navigationDelegate = self
        web.scrollView.isScrollEnabled = false
        web.isOpaque = false
        web.backgroundColor = .white
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: g.topAnchor),
            stack.bottomAnchor.constraint(equalTo: g.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: g.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: g.trailingAnchor)
        ])
        if teacher {
            let toolbar = UIStackView()
            toolbar.axis = .vertical; toolbar.spacing = 8
            toolbar.isLayoutMarginsRelativeArrangement = true
            toolbar.layoutMargins = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
            toolbar.backgroundColor = UIColor(red: 0.94, green: 0.96, blue: 0.99, alpha: 1)
            let title = UILabel()
            title.text = "教师端 · 外屏验证"
            title.font = .boldSystemFont(ofSize: 22)
            title.textColor = .darkGray
            status.font = .systemFont(ofSize: 15, weight: .medium)
            status.numberOfLines = 0
            toolbar.addArrangedSubview(title)
            toolbar.addArrangedSubview(status)
            let controls = UIStackView()
            controls.axis = .horizontal; controls.spacing = 14; controls.alignment = .center
            let page1 = UIButton(type: .system)
            page1.setTitle("第 1 题", for: .normal)
            page1.addTarget(self, action: #selector(firstPage), for: .touchUpInside)
            let page2 = UIButton(type: .system)
            page2.setTitle("第 2 题", for: .normal)
            page2.addTarget(self, action: #selector(secondPage), for: .touchUpInside)
            slider.minimumValue = 0.2; slider.maximumValue = 2.0
            slider.value = Float(state.parameter)
            slider.accessibilityLabel = "参数 a"
            slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
            slider.setContentHuggingPriority(.defaultLow, for: .horizontal)
            page1.setContentHuggingPriority(.required, for: .horizontal)
            page2.setContentHuggingPriority(.required, for: .horizontal)
            [page1, page2, slider].forEach { controls.addArrangedSubview($0) }
            toolbar.addArrangedSubview(controls)
            stack.addArrangedSubview(toolbar)
            #if HAS_IOS27_SDK
            if #available(iOS 27.0, *) {
                let configuration = UISceneConfiguration()
                configuration.delegateClass = StudentSceneDelegate.self
                let accessory = UISceneAccessory.externalNonInteractive(sceneConfiguration: configuration)
                displayRegistration = registerSceneAccessory(accessory)
            }
            #endif
        }
        stack.addArrangedSubview(web)
        NotificationCenter.default.addObserver(self, selector: #selector(update),
                                               name: LessonState.changed, object: nil)
        loadLesson()
        update()
    }
    deinit { NotificationCenter.default.removeObserver(self) }
    private func loadLesson() {
        ready = false
        if let url = Bundle.main.url(forResource: "lesson", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else if teacher {
            status.text = "错误：本地课件未找到"
        }
    }
    @objc private func firstPage() { state.setPage(1) }
    @objc private func secondPage() { state.setPage(2) }
    @objc private func sliderChanged() { state.setParameter(Double(slider.value)) }
    @objc private func update() {
        if teacher {
            status.text = state.externalCount > 0
                ? "已收到独立外屏场景（\(state.externalCount)）· 请核对大屏是否隐藏工具栏"
                : "尚未收到独立外屏场景 · 请连接 AirPlay 屏幕镜像"
            status.textColor = state.externalCount > 0 ? .systemGreen : .systemOrange
        }
        guard ready else { return }
        web.evaluateJavaScript("window.renderLesson(\(state.page),\(state.parameter))") { _, error in
            if let error { NSLog("Local lesson update failed: %@", error.localizedDescription) }
        }
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        ready = true; update()
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        // Reload local page and re-sync state if WebKit jetsams the web process during long sessions.
        loadLesson()
    }
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(navigationAction.request.url?.isFileURL == true ? .allow : .cancel)
    }
}
