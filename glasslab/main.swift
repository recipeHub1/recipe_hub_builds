import UIKit

// Test sheet: system glass with different dimming, over light and dark backgrounds.
// scrim: a dark wash on the background itself, as behind the tab bar.
struct Variant { let clear: Bool; let dim: UInt32; let scrim: CGFloat }
let variants: [Variant] = [
  .init(clear: false, dim: 0x59080B07, scrim: 0.63),
  .init(clear: false, dim: 0x80080B07, scrim: 0), .init(clear: false, dim: 0x99080B07, scrim: 0),
  .init(clear: false, dim: 0xB3080B07, scrim: 0),
  .init(clear: true, dim: 0xBF080B07, scrim: 0), .init(clear: true, dim: 0xCC080B07, scrim: 0),
  .init(clear: true, dim: 0xD9080B07, scrim: 0),
]
let backs: [UIColor] = [.white, UIColor(red: 0.96, green: 0.90, blue: 0.78, alpha: 1),
  UIColor(white: 0.87, alpha: 1), UIColor(white: 0.8, alpha: 1), UIColor(white: 0.5, alpha: 1), UIColor(white: 0.1, alpha: 1)]
private extension UIColor {
  /// A Flutter colour (`Color.toARGB32`).
  convenience init(argb: UInt32) {
    self.init(
      red: CGFloat((argb >> 16) & 0xFF) / 255,
      green: CGFloat((argb >> 8) & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255,
      alpha: CGFloat((argb >> 24) & 0xFF) / 255)
  }
}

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
        if v.scrim > 0 {
          let wash = UIView(frame: CGRect(x: 0, y: 80 + r * 110, width: 58, height: 110))
          wash.backgroundColor = UIColor(red: 8 / 255, green: 11 / 255, blue: 7 / 255, alpha: v.scrim)
          view.addSubview(wash)
        }
        let box = UIView(frame: CGRect(x: CGFloat(8 + i * 54), y: CGFloat(80 + r * 110 + 33), width: 44, height: 44))
        box.overrideUserInterfaceStyle = .dark
        let dim = UIView(frame: box.bounds)
        dim.backgroundColor = UIColor(argb: v.dim)
        dim.layer.cornerRadius = 22
        box.addSubview(dim)
        let glass = UIVisualEffectView(effect: nil)
        glass.frame = box.bounds
        glass.clipsToBounds = true
        glass.layer.cornerRadius = 22
        let e = UIGlassEffect(style: v.clear ? .clear : .regular)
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
