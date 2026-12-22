import UIKit

final class ShimmerView: UIView {
    private let gradientLayer = CAGradientLayer()
    private var isAnimating = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupGradient()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    private func setupGradient() {
        clipsToBounds = true
        backgroundColor = .secondarySystemFill
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        updateGradientColors()
        layer.addSublayer(gradientLayer)

        if #available(iOS 17.0, *) {
            registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, _) in
                self.updateGradientColors()
            }
        }
    }

    private func updateGradientColors() {
        let baseColor = UIColor.secondarySystemFill.resolvedColor(with: traitCollection).cgColor
        let highlightColor = UIColor.tertiarySystemBackground.resolvedColor(with: traitCollection).cgColor
        gradientLayer.colors = [baseColor, highlightColor, baseColor]
    }

    func startShimmer() {
        guard !isAnimating else { return }
        isAnimating = true
        isHidden = false

        let animation = CABasicAnimation(keyPath: "locations")
        animation.fromValue = [-1.0, -0.5, 0.0]
        animation.toValue = [1.0, 1.5, 2.0]
        animation.duration = 1.25
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        gradientLayer.add(animation, forKey: "shimmerAnimation")
    }

    func stopShimmer() {
        isAnimating = false
        gradientLayer.removeAnimation(forKey: "shimmerAnimation")
        isHidden = true
    }
}
