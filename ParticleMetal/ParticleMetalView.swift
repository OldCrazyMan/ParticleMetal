import UIKit
import MetalKit

struct Particle {
    var position: SIMD2<Float>
    var velocity: SIMD2<Float>
    var color: SIMD4<Float>
}

class ParticleMetalView: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }
    
    private var renderer: ParticleRenderer!
    private var displayLink: CADisplayLink?
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        
        guard let metalLayer = layer as? CAMetalLayer else {
            return
        }
        
        renderer = ParticleRenderer(metalLayer: metalLayer)
        startDisplayLink()
    }
    
    private func startDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(render))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    @objc private func render() {
        renderer?.draw()
    }
    
    deinit {
        displayLink?.invalidate()
    }
}
