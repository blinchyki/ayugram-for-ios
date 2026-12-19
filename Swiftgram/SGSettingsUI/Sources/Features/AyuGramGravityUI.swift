import Foundation
import UIKit
import CoreMotion

/// 19. Gravity UI — physics-based UI that falls/tilts with device motion
public final class AyuGramGravityUI {
    public static let shared = AyuGramGravityUI()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.gravityUIEnabled }
        set { 
            AyuGramSettings.shared.updateFeatures { $0.gravityUIEnabled = newValue }
            if newValue { start() } else { stop() }
        }
    }
    
    public var strength: Float {
        get { AyuGramSettings.shared.features.gravityUIStrength }
        set { AyuGramSettings.shared.updateFeatures { $0.gravityUIStrength = newValue } }
    }
    
    private let motionManager = CMMotionManager()
    private var animator: UIDynamicAnimator?
    private var gravity: UIGravityBehavior?
    private var collision: UICollisionBehavior?
    private var itemBehavior: UIDynamicItemBehavior?
    private weak var targetView: UIView?
    
    private init() {}
    
    public func attach(to view: UIView) {
        targetView = view
        if isEnabled { start() }
    }
    
    public func detach() {
        stop()
        targetView = nil
    }
    
    private func start() {
        guard let view = targetView, animator == nil else { return }
        
        animator = UIDynamicAnimator(referenceView: view)
        
        gravity = UIGravityBehavior()
        gravity?.gravityDirection = CGVector(dx: 0, dy: 1)
        gravity?.magnitude = CGFloat(strength)
        
        collision = UICollisionBehavior()
        collision?.translatesReferenceBoundsIntoBoundary = true
        collision?.collisionMode = .everything
        
        itemBehavior = UIDynamicItemBehavior()
        itemBehavior?.elasticity = 0.3
        itemBehavior?.friction = 0.5
        itemBehavior?.density = 1.0
        itemBehavior?.resistance = 2.0
        itemBehavior?.allowsRotation = true
        
        // Add all subviews as dynamic items
        for subview in view.subviews where !subview.isHidden {
            gravity?.addItem(subview)
            collision?.addItem(subview)
            itemBehavior?.addItem(subview)
        }
        
        if let gravity, let collision, let itemBehavior {
            animator?.addBehavior(gravity)
            animator?.addBehavior(collision)
            animator?.addBehavior(itemBehavior)
        }
        
        // Start motion updates
        motionManager.accelerometerUpdateInterval = 1.0 / 60.0
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let data, let gravity = self.gravity else { return }
            let dx = CGFloat(data.acceleration.x) * CGFloat(self.strength) * 2
            let dy = CGFloat(data.acceleration.y) * CGFloat(self.strength) * 2
            gravity.gravityDirection = CGVector(dx: dx, dy: dy + 1)
        }
    }
    
    private func stop() {
        motionManager.stopAccelerometerUpdates()
        animator?.removeAllBehaviors()
        animator = nil
        gravity = nil
        collision = nil
        itemBehavior = nil
        
        // Reset subview positions
        guard let view = targetView else { return }
        for subview in view.subviews {
            subview.transform = .identity
            subview.frame = subview.frame // Trigger layout
        }
        view.setNeedsLayout()
    }
    
    public func reset() {
        stop()
        if let view = targetView { start() }
    }
}

/// Integration: hook into main window / chat list / chat screen
public func ayuGramSetupGravityUIHook() {
    // Attach to main window or key screens
}
