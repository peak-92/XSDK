import Foundation
import UIKit

private struct UnityAuthSocialButtonConfig: Codable {
    let id: String
    let title: String?
    let iconSystemName: String?
    let iconAssetName: String?
}

final class UnityAuthOverlayViewController: UIViewController {
    private var socialButtonConfigs: [UnityAuthSocialButtonConfig]
    private let socialButtonHandler: (UnityAuthSocialButtonConfig) -> Void

    private let backgroundView = UIControl()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let cardView = UIView()
    private let closeButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let logoLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let phoneField = UITextField()
    private let codeField = UITextField()
    private let requestCodeButton = UIButton(type: .system)
    private let termsLabel = UILabel()
    private let enterButton = UIButton(type: .system)
    private let socialButtonsStack = UIStackView()

    init(socialButtonConfigs: [UnityAuthSocialButtonConfig], handler: @escaping (UnityAuthSocialButtonConfig) -> Void) {
        self.socialButtonConfigs = socialButtonConfigs
        self.socialButtonHandler = handler
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupLayout()
        registerKeyboardNotifications()
        populateSocialButtons()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        view.layoutIfNeeded()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        view.backgroundColor = .clear

        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        backgroundView.addTarget(self, action: #selector(handleDismiss), for: .touchUpInside)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false

        contentView.translatesAutoresizingMaskIntoConstraints = false

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = UIColor(white: 1.0, alpha: 0.95)
        cardView.layer.cornerRadius = 12
        cardView.layer.masksToBounds = true

        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setTitle("✕", for: .normal)
        closeButton.setTitleColor(.darkGray, for: .normal)
        closeButton.addTarget(self, action: #selector(handleDismiss), for: .touchUpInside)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "游戏名"
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .darkGray

        logoLabel.translatesAutoresizingMaskIntoConstraints = false
        logoLabel.text = "GORILLA"
        logoLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        logoLabel.textAlignment = .center

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "登录"
        subtitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        subtitleLabel.textAlignment = .center

        phoneField.translatesAutoresizingMaskIntoConstraints = false
        phoneField.placeholder = "请输入手机号"
        phoneField.borderStyle = .roundedRect
        phoneField.keyboardType = .phonePad

        codeField.translatesAutoresizingMaskIntoConstraints = false
        codeField.placeholder = "请输入短信验证码"
        codeField.borderStyle = .roundedRect
        codeField.keyboardType = .numberPad

        requestCodeButton.translatesAutoresizingMaskIntoConstraints = false
        requestCodeButton.setTitle("获取", for: .normal)
        requestCodeButton.setTitleColor(.white, for: .normal)
        requestCodeButton.backgroundColor = UIColor(red: 0.22, green: 0.74, blue: 0.44, alpha: 1.0)
        requestCodeButton.layer.cornerRadius = 6

        termsLabel.translatesAutoresizingMaskIntoConstraints = false
        termsLabel.numberOfLines = 0
        termsLabel.font = UIFont.systemFont(ofSize: 12)
        termsLabel.textColor = UIColor.darkGray
        termsLabel.text = "已阅读并同意用户协议和隐私政策"

        enterButton.translatesAutoresizingMaskIntoConstraints = false
        enterButton.setTitle("进入游戏", for: .normal)
        enterButton.setTitleColor(.white, for: .normal)
        enterButton.backgroundColor = UIColor(red: 0.22, green: 0.74, blue: 0.44, alpha: 1.0)
        enterButton.layer.cornerRadius = 10

        socialButtonsStack.translatesAutoresizingMaskIntoConstraints = false
        socialButtonsStack.axis = .horizontal
        socialButtonsStack.spacing = 16
        socialButtonsStack.distribution = .fillEqually

        view.addSubview(backgroundView)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(cardView)

        [closeButton, titleLabel, logoLabel, subtitleLabel, phoneField, codeField, requestCodeButton, termsLabel, enterButton, socialButtonsStack].forEach { cardView.addSubview($0) }
    }

    private func setupLayout() {
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        NSLayoutConstraint.activate([
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])

        NSLayoutConstraint.activate([
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -8),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32)
        ])

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor)
        ])

        NSLayoutConstraint.activate([
            logoLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            logoLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            logoLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24)
        ])

        NSLayoutConstraint.activate([
            subtitleLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24)
        ])

        NSLayoutConstraint.activate([
            phoneField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 16),
            phoneField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            phoneField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            phoneField.heightAnchor.constraint(equalToConstant: 44)
        ])

        NSLayoutConstraint.activate([
            codeField.topAnchor.constraint(equalTo: phoneField.bottomAnchor, constant: 12),
            codeField.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            codeField.trailingAnchor.constraint(equalTo: requestCodeButton.leadingAnchor, constant: -12),
            codeField.heightAnchor.constraint(equalToConstant: 44)
        ])

        NSLayoutConstraint.activate([
            requestCodeButton.centerYAnchor.constraint(equalTo: codeField.centerYAnchor),
            requestCodeButton.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor),
            requestCodeButton.widthAnchor.constraint(equalToConstant: 72),
            requestCodeButton.heightAnchor.constraint(equalToConstant: 32)
        ])

        NSLayoutConstraint.activate([
            termsLabel.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 12),
            termsLabel.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            termsLabel.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor)
        ])

        NSLayoutConstraint.activate([
            enterButton.topAnchor.constraint(equalTo: termsLabel.bottomAnchor, constant: 16),
            enterButton.leadingAnchor.constraint(equalTo: phoneField.leadingAnchor),
            enterButton.trailingAnchor.constraint(equalTo: phoneField.trailingAnchor),
            enterButton.heightAnchor.constraint(equalToConstant: 48)
        ])

        NSLayoutConstraint.activate([
            socialButtonsStack.topAnchor.constraint(equalTo: enterButton.bottomAnchor, constant: 20),
            socialButtonsStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 32),
            socialButtonsStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -32),
            socialButtonsStack.heightAnchor.constraint(equalToConstant: 56),
            socialButtonsStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24)
        ])
    }

    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardChange(notification:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    func updateSocialButtons(_ configs: [UnityAuthSocialButtonConfig]) {
        socialButtonConfigs = configs
        populateSocialButtons()
    }

    private func populateSocialButtons() {
        socialButtonsStack.arrangedSubviews.forEach { subview in
            socialButtonsStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }

        guard !socialButtonConfigs.isEmpty else {
            socialButtonsStack.isHidden = true
            return
        }

        socialButtonsStack.isHidden = false

        for config in socialButtonConfigs {
            let button = UIButton(type: .system)
            button.layer.cornerRadius = 12
            button.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
            button.tintColor = .darkGray
            button.accessibilityIdentifier = config.id
            button.addTarget(self, action: #selector(handleSocialButton(_:)), for: .touchUpInside)
            button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
            button.setTitleColor(.darkGray, for: .normal)

            if let iconName = config.iconSystemName, let image = UIImage(systemName: iconName) {
                button.setImage(image.withRenderingMode(.alwaysTemplate), for: .normal)
            } else if let assetName = config.iconAssetName, let image = UIImage(named: assetName) {
                button.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            } else if let title = config.title {
                button.setTitle(title, for: .normal)
            } else {
                button.setTitle(config.id, for: .normal)
            }

            socialButtonsStack.addArrangedSubview(button)
        }
    }

    @objc private func handleDismiss() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func handleSocialButton(_ sender: UIButton) {
        guard let identifier = sender.accessibilityIdentifier,
              let config = socialButtonConfigs.first(where: { $0.id == identifier }) else { return }
        socialButtonHandler(config)
    }

    @objc private func handleKeyboardChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let endFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval,
              let curveRawValue = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else {
            return
        }

        let keyboardFrameInView = view.convert(endFrame, from: nil)
        let intersection = view.bounds.intersection(keyboardFrameInView)
        let inset = intersection.height
        let options = UIView.AnimationOptions(rawValue: curveRawValue << 16)

        UIView.animate(withDuration: duration, delay: 0, options: options, animations: {
            self.scrollView.contentInset.bottom = inset + 16
            self.scrollView.verticalScrollIndicatorInsets.bottom = inset
        }, completion: nil)
    }

    @objc private func handleKeyboardHide(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval,
              let curveRawValue = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else {
            return
        }

        let options = UIView.AnimationOptions(rawValue: curveRawValue << 16)
        UIView.animate(withDuration: duration, delay: 0, options: options, animations: {
            self.scrollView.contentInset.bottom = 0
            self.scrollView.verticalScrollIndicatorInsets.bottom = 0
        }, completion: nil)
    }
}

@objcMembers
public final class UnityAuthOverlayManager: NSObject {
    public static let shared = UnityAuthOverlayManager()

    private var overlayViewController: UnityAuthOverlayViewController?

    public func showOverlay(withJSON json: String?) {
        DispatchQueue.main.async {
            let configs = self.parseSocialButtons(from: json)
            self.presentOverlay(with: configs)
        }
    }

    public func updateSocialButtons(withJSON json: String?) {
        DispatchQueue.main.async {
            guard let overlay = self.overlayViewController else { return }
            let configs = self.parseSocialButtons(from: json)
            overlay.updateSocialButtons(configs)
        }
    }

    public func dismissOverlay() {
        DispatchQueue.main.async {
            self.overlayViewController?.dismiss(animated: true, completion: nil)
            self.overlayViewController = nil
        }
    }

    private func presentOverlay(with configs: [UnityAuthSocialButtonConfig]) {
        if let existing = overlayViewController {
            existing.dismiss(animated: false, completion: nil)
            overlayViewController = nil
        }

        let overlay = UnityAuthOverlayViewController(socialButtonConfigs: configs) { config in
            UnityAuthEventDispatcher.shared.dispatchSocialButtonTap(config.id)
        }
        overlayViewController = overlay
        present(viewController: overlay)
    }

    private func present(viewController: UIViewController) {
        guard let root = topViewController() else { return }
        if viewController.isBeingPresented || viewController.presentingViewController != nil {
            return
        }
        root.present(viewController, animated: true, completion: nil)
    }

    private func parseSocialButtons(from json: String?) -> [UnityAuthSocialButtonConfig] {
        guard let json = json, let data = json.data(using: .utf8) else {
            return defaultSocialButtons()
        }
        do {
            let configs = try JSONDecoder().decode([UnityAuthSocialButtonConfig].self, from: data)
            return configs.isEmpty ? defaultSocialButtons() : configs
        } catch {
            return defaultSocialButtons()
        }
    }

    private func defaultSocialButtons() -> [UnityAuthSocialButtonConfig] {
        return [
            UnityAuthSocialButtonConfig(id: "apple", title: "Apple", iconSystemName: "apple.logo", iconAssetName: nil),
            UnityAuthSocialButtonConfig(id: "wechat", title: "微信", iconSystemName: "message.fill", iconAssetName: nil),
            UnityAuthSocialButtonConfig(id: "qq", title: "QQ", iconSystemName: "bubble.left.fill", iconAssetName: nil)
        ]
    }

    private func topViewController(base: UIViewController? = UnityAuthOverlayManager.resolveKeyWindow()?.rootViewController ?? UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(base: selected)
        }
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        return base
    }

    private static func resolveKeyWindow() -> UIWindow? {
        if #available(iOS 13.0, *) {
            return UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first(where: { $0.isKeyWindow })
        } else {
            return UIApplication.shared.keyWindow
        }
    }
}

final class UnityAuthEventDispatcher {
    static let shared = UnityAuthEventDispatcher()
    private init() {}

    func dispatchSocialButtonTap(_ identifier: String) {
        NotificationCenter.default.post(name: .unityAuthSocialButtonTap, object: identifier)
    }
}

extension Notification.Name {
    static let unityAuthSocialButtonTap = Notification.Name("UnityAuthSocialButtonTap")
}

@_cdecl("UnityAuthOverlay_Show")
public func UnityAuthOverlay_Show(_ jsonPointer: UnsafePointer<CChar>?) {
    let json = jsonPointer.flatMap { String(cString: $0) }
    UnityAuthOverlayManager.shared.showOverlay(withJSON: json)
}

@_cdecl("UnityAuthOverlay_UpdateSocialButtons")
public func UnityAuthOverlay_UpdateSocialButtons(_ jsonPointer: UnsafePointer<CChar>?) {
    let json = jsonPointer.flatMap { String(cString: $0) }
    UnityAuthOverlayManager.shared.updateSocialButtons(withJSON: json)
}

@_cdecl("UnityAuthOverlay_Dismiss")
public func UnityAuthOverlay_Dismiss() {
    UnityAuthOverlayManager.shared.dismissOverlay()
}
