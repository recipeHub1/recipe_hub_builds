import UIKit

// Test sheet: system glass with different dimming, over light and dark backgrounds.
struct Variant { let clear: Bool; let dim: CGFloat; let tint: CGFloat }
let variants: [Variant] = [
  .init(clear: true, dim: 0, tint: 0), .init(clear: true, dim: 0.35, tint: 0),
  .init(clear: true, dim: 0.45, tint: 0), .init(clear: true, dim: 0.55, tint: 0),
  .init(clear: true, dim: 0, tint: 0.5),
  .init(clear: false, dim: 0, tint: 0), .init(clear: false, dim: 0.35, tint: 0),
]
let backs: [UIColor] = [.white, UIColor(red: 0.96, green: 0.90, blue: 0.78, alpha: 1),
  UIColor(white: 0.75, alpha: 1), UIColor(white: 0.5, alpha: 1), UIColor(white: 0.1, alpha: 1)]

final class VC: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    for (r, back) in backs.enumerated() {
      let band = UIView(frame: CGRect(x: 0, y: 80 + r * 110, width: 420, height: 110))
      band.backgroundColor = back
      view.addSubview(band)
    }
    for r in backs.indices {
      for (i, v) in variants.enumerated() {
        let box = UIView(frame: CGRect(x: 8 + i * 54, y: 80 + r * 110 + 33, width: 44, height: 44))
        box.overrideUserInterfaceStyle = .dark
        let dim = UIView(frame: box.bounds)
        dim.backgroundColor = UIColor(white: 0, alpha: v.dim)
        dim.layer.cornerRadius = 22
        box.addSubview(dim)
        let glass = UIVisualEffectView(effect: nil)
        glass.frame = box.bounds
        glass.clipsToBounds = true
        glass.layer.cornerRadius = 22
        let e = UIGlassEffect(style: v.clear ? .clear : .regular)
        if v.tint > 0 { e.tintColor = UIColor(white: 0, alpha: v.tint) }
        glass.effect = e
        box.addSubview(glass)
        let icon = UIImageView(image: UIImage(systemName: "square.and.arrow.up"))
        icon.tintColor = UIColor(red: 0.957, green: 0.965, blue: 0.949, alpha: 1)
        icon.frame = CGRect(x: 12, y: 11, width: 20, height: 22)
        icon.contentMode = .scaleAspectFit
        box.addSubview(icon)
        view.addSubview(box)
      }
    }
  }
}
final class App: UIResponder, UIApplicationDelegate {
  var window: UIWindow?
  func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    window = UIWindow(frame: UIScreen.main.bounds)
    window?.rootViewController = VC()
    window?.makeKeyAndVisible()
    return true
  }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(App.self))
