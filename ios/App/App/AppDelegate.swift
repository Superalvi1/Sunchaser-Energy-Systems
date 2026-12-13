import UIKit
import Capacitor
import LocalAuthentication

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    /// Face ID / Touch ID / passcode lock. Same rules as Android (MainActivity.java):
    /// lock at launch and after 5 minutes in the background, only when the phone has a passcode.
    private let relockAfter: TimeInterval = 5 * 60
    private var lockRequired = true
    private var backgroundedAt: Date?
    private var authenticating = false
    private var autoPrompted = false
    private var lockView: UIView?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Hide customer data in the app switcher.
        if !authenticating { showLockView(withButton: false) }
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        backgroundedAt = Date()
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        if let since = backgroundedAt, Date().timeIntervalSince(since) >= relockAfter {
            lockRequired = true
            autoPrompted = false
        }
        backgroundedAt = nil
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        if authenticating { return }
        if lockRequired && Self.deviceIsSecured() {
            showLockView(withButton: true)
            // Prompt once by itself; after a cancel the person taps Unlock.
            if !autoPrompted {
                autoPrompted = true
                unlock()
            }
        } else {
            lockRequired = false
            hideLockView()
        }
    }

    // MARK: - App lock

    private static func deviceIsSecured() -> Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    @objc private func unlock() {
        guard !authenticating else { return }
        authenticating = true
        let context = LAContext()
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock Sunchaser CRM") { success, _ in
            DispatchQueue.main.async {
                self.authenticating = false
                if success {
                    self.lockRequired = false
                    self.hideLockView()
                }
            }
        }
    }

    private func showLockView(withButton: Bool) {
        guard let window = window else { return }
        let view: UIView
        if let existing = lockView {
            view = existing
        } else {
            view = UIView(frame: window.bounds)
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.backgroundColor = .white
            let logo = UIImageView(image: UIImage(named: "Splash"))
            logo.contentMode = .scaleAspectFit
            logo.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(logo)
            let button = UIButton(type: .system)
            button.tag = 4401
            button.setTitle("Unlock", for: .normal)
            button.titleLabel?.font = .boldSystemFont(ofSize: 18)
            button.backgroundColor = UIColor(red: 0.95, green: 0.74, blue: 0.32, alpha: 1)
            button.setTitleColor(UIColor(red: 0.08, green: 0.13, blue: 0.2, alpha: 1), for: .normal)
            button.layer.cornerRadius = 12
            button.translatesAutoresizingMaskIntoConstraints = false
            button.addTarget(self, action: #selector(unlock), for: .touchUpInside)
            view.addSubview(button)
            NSLayoutConstraint.activate([
                logo.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                logo.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
                logo.widthAnchor.constraint(equalTo: view.widthAnchor),
                logo.heightAnchor.constraint(equalTo: view.widthAnchor),
                button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -48),
                button.widthAnchor.constraint(equalToConstant: 200),
                button.heightAnchor.constraint(equalToConstant: 52),
            ])
            lockView = view
        }
        view.viewWithTag(4401)?.isHidden = !withButton
        if view.superview == nil { window.addSubview(view) }
        window.bringSubviewToFront(view)
    }

    private func hideLockView() {
        lockView?.removeFromSuperview()
    }

    // MARK: - Capacitor

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        return ApplicationDelegateProxy.shared.application(app, open: url, options: options)
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        return ApplicationDelegateProxy.shared.application(application, continue: userActivity, restorationHandler: restorationHandler)
    }

}
