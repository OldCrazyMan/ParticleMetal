import UIKit
import MetalKit

struct Particle {
    var position: SIMD2<Float>
    var velocity: SIMD2<Float>
    var color: SIMD4<Float>
}

class ParticleMetalView: UIView {
    
    override class var layerClass: AnyClass { CAMetalLayer.self }
    
    private(set) var renderer: ParticleRenderer?
    private var displayLink: CADisplayLink?
    private var particleCount: Int
    
    // MARK: - Инициализация
    
    override init(frame: CGRect) {
        self.particleCount = 500
        super.init(frame: frame)
        setupView()
    }
    
    init(frame: CGRect, particleCount: Int = 500) {
        self.particleCount = particleCount
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        self.particleCount = 500
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .black
        isOpaque = true
        isMultipleTouchEnabled = true
    }
    
    // MARK: - Lifecycle
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        
        guard window != nil else { return }
        
        if renderer == nil {
            setupMetal()
        }
        
        if displayLink == nil {
            startDisplayLink()
        }
    }
    
    override func removeFromSuperview() {
        super.removeFromSuperview()
        stopDisplayLink()
    }
    
    // MARK: - Metal Setup
    
    private func setupMetal() {
        guard let metalLayer = layer as? CAMetalLayer else {
            print("Failed to get CAMetalLayer")
            return
        }
        
        renderer = ParticleRenderer(metalLayer: metalLayer, particleCount: particleCount)
    }
    
    // MARK: - Display Link
    
    private func startDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(render))
        displayLink?.preferredFramesPerSecond = 60
        displayLink?.add(to: .main, forMode: .common)
    }
    
    private func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    @objc private func render() {
        renderer?.draw()
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        if let metalLayer = layer as? CAMetalLayer {
            metalLayer.drawableSize = CGSize(
                width: bounds.width * UIScreen.main.scale,
                height: bounds.height * UIScreen.main.scale
            )
        }
    }
    
    // MARK: - Touch Handling
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        sendTouchesToRenderer(touches)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        sendTouchesToRenderer(touches)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        renderer?.clearTouches()
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        renderer?.clearTouches()
    }
    
    private func sendTouchesToRenderer(_ touches: Set<UITouch>) {
        var points: [SIMD2<Float>] = []
        for touch in touches {
            let location = touch.location(in: self)
            let x = Float(location.x / bounds.width) * 2 - 1
            let y = -(Float(location.y / bounds.height) * 2 - 1)
            points.append(SIMD2<Float>(x, y))
        }
        renderer?.updateTouches(points)
    }
    
    // MARK: - Public Methods
    
    func updateParticleCount(_ newCount: Int) {
        particleCount = newCount
        renderer?.updateParticleCount(newCount)
    }
    
    func getCurrentParticleCount() -> Int {
        return particleCount
    }
    
    func getRenderer() -> ParticleRenderer? {
        return renderer
    }
}
