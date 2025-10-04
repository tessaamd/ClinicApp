import UIKit

extension UIWindow {
    
    func setRootViewController(_ vc: UIViewController, animated: Bool = true, duration: TimeInterval = 0.35) {
        guard animated else {
            self.rootViewController = vc
            self.makeKeyAndVisible()
            return
        }

        let snapshot = self.snapshotView(afterScreenUpdates: true) ?? UIView()
        vc.view.addSubview(snapshot)

        self.rootViewController = vc
        self.makeKeyAndVisible()

        UIView.animate(withDuration: duration, delay: 0, options: .curveEaseInOut, animations: {
            snapshot.frame = snapshot.frame.offsetBy(dx: -self.bounds.width, dy: 0)
            snapshot.alpha = 0.7
        }, completion: { _ in
            snapshot.removeFromSuperview()
        })
    }
}

