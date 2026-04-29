import Metal
import QuartzCore
import UIKit
import CoreMotion

struct TouchPoint {
    var position: SIMD2<Float>
    var force: Float
}

class ParticleRenderer {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let computePipeline: MTLComputePipelineState
    private var renderPipeline: MTLRenderPipelineState!
    private var particleBuffer: MTLBuffer
    private var particleCount: Int
    private let metalLayer: CAMetalLayer
    private let motionManager = CMMotionManager()
    private var gravityX: Float = 0
    private var gravityY: Float = 0
    private var touchPoints: [SIMD2<Float>] = []
    
    var particleShape: ParticleShape = .circle
    var colorScheme: ColorScheme = .rainbow
    var speed: Float = 0.5
    var directionX: Float = 0
    var directionY: Float = -0.3
    var interactionMode: InteractionMode = .tilt
    
    init(metalLayer: CAMetalLayer, particleCount: Int = 500) {
        self.metalLayer = metalLayer
        self.particleCount = particleCount
    
      
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal device not available")
        }
        self.device = device
        
        guard let commandQueue = device.makeCommandQueue() else {
            fatalError("Command queue not created")
        }
        self.commandQueue = commandQueue
        
        metalLayer.device = device
        metalLayer.pixelFormat = .bgra8Unorm
        metalLayer.drawableSize = metalLayer.bounds.size
        
        particleBuffer = Self.createParticles(device: device, count: particleCount, colorScheme: colorScheme)
        
        guard let library = device.makeDefaultLibrary() else {
            fatalError("Failed to create default library")
        }
        
        guard let computeFunc = library.makeFunction(name: "updateParticles"),
              let vertexFunc = library.makeFunction(name: "vertexShader"),
              let fragmentFunc = library.makeFunction(name: "fragmentShader") else {
            fatalError("Failed to find shader functions")
        }
        
        do {
            computePipeline = try device.makeComputePipelineState(function: computeFunc)
        } catch {
            fatalError("Failed to create compute pipeline: \(error)")
        }
        
        let renderDesc = MTLRenderPipelineDescriptor()
        renderDesc.vertexFunction = vertexFunc
        renderDesc.fragmentFunction = fragmentFunc
        renderDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
        
        do {
            renderPipeline = try device.makeRenderPipelineState(descriptor: renderDesc)
        } catch {
            fatalError("Failed to create render pipeline: \(error)")
        }
        
        deviceMotion()
    }
    
    private func deviceMotion() {
        // Настройка гироскопа
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
                guard let motion = motion else { return }
                
                let gravity = motion.gravity
                
                self?.gravityX = Float(gravity.x)
                self?.gravityY = Float(-gravity.y)
                
                self?.gravityX = max(-1.0, min(1.0, self?.gravityX ?? 0))
                self?.gravityY = max(-1.0, min(1.0, self?.gravityY ?? 0))
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                if self?.gravityX == 0 && self?.gravityY == 0 {
                    self?.gravityY = -0.5
                }
            }
        } else {
            gravityY = -0.5
        }
    }
    
    // MARK: - Create Particles
    
    private static func createParticles(device: MTLDevice, count: Int, colorScheme: ColorScheme) -> MTLBuffer {
        var particles = [Particle]()
        for i in 0..<count {
            let t = Float(i) / Float(count)
            let startY = -1.0 + t * 2.0
            
            particles.append(Particle(
                position: SIMD2<Float>(
                    Float.random(in: -1...1),
                    startY
                ),
                velocity: SIMD2<Float>(
                    0,
                    -0.3
                ),
                color: getColor(for: colorScheme, index: i)
            ))
        }
        
        guard let buffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<Particle>.stride * count,
            options: .storageModeShared
        ) else {
            fatalError("Failed to create particle buffer")
        }
        
        return buffer
    }
    
    // MARK: - Colors
    
    private static func getColor(for scheme: ColorScheme, index: Int) -> SIMD4<Float> {
        switch scheme {
        case .gold:
            return SIMD4<Float>(1.0, 0.8, 0.0, 1.0)
        case .rainbow:
            let hue = Float(index % 360) / 360.0
            return hsvToRgb(h: hue, s: 1.0, v: 1.0)
        case .random:
            return SIMD4<Float>(
                Float.random(in: 0.5...1.0),
                Float.random(in: 0.5...1.0),
                Float.random(in: 0.5...1.0),
                1.0
            )
        case .red:
            return SIMD4<Float>(1.0, 0.2, 0.2, 1.0)
        case .blue:
            return SIMD4<Float>(0.2, 0.4, 1.0, 1.0)
        case .green:
            return SIMD4<Float>(0.2, 1.0, 0.2, 1.0)
        case .white:
            return SIMD4<Float>(1.0, 1.0, 1.0, 1.0)
        }
    }
    
    private static func hsvToRgb(h: Float, s: Float, v: Float) -> SIMD4<Float> {
        let c = v * s
        let x = c * (1 - abs(fmod(h * 6, 2) - 1))
        let m = v - c
        
        var r: Float = 0, g: Float = 0, b: Float = 0
        
        switch h * 6 {
        case 0..<1: r = c; g = x
        case 1..<2: r = x; g = c
        case 2..<3: g = c; b = x
        case 3..<4: g = x; b = c
        case 4..<5: r = x; b = c
        case 5..<6: r = c; b = x
        default: break
        }
        
        return SIMD4<Float>(r + m, g + m, b + m, 1.0)
    }
    
    // MARK: - Public Methods
    
    func resetParticles() {
        var particles = [Particle]()
        for i in 0..<particleCount {
            let t = Float(i) / Float(particleCount)
            let startY = -1.0 + t * 2.0
            
            particles.append(Particle(
                position: SIMD2<Float>(
                    Float.random(in: -1...1),
                    startY
                ),
                velocity: SIMD2<Float>(
                    directionX,
                    directionY
                ),
                color: Self.getColor(for: colorScheme, index: i)
            ))
        }
        
        particleBuffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<Particle>.stride * particleCount,
            options: .storageModeShared)!
    }
    
    func updateSettings(shape: ParticleShape, colorScheme: ColorScheme, speed: Float, directionX: Float, directionY: Float, particleCount: Int, interactionMode: InteractionMode) {
        self.particleShape = shape
        self.colorScheme = colorScheme
        self.speed = speed
        self.directionX = directionX
        self.directionY = directionY
        self.interactionMode = interactionMode
        
        if particleCount != self.particleCount {
            updateParticleCount(particleCount)
        } else {
            updateColors()
        }
    }
    
    func updateParticleCount(_ newCount: Int) {
        guard newCount != particleCount else { return }
        particleCount = newCount
        
        var particles = [Particle]()
        for i in 0..<particleCount {
            let t = Float(i) / Float(particleCount)
            let startY = -1.0 + t * 2.0
            
            particles.append(Particle(
                position: SIMD2<Float>(
                    Float.random(in: -1...1),
                    startY
                ),
                velocity: SIMD2<Float>(
                    directionX,
                    directionY
                ),
                color: Self.getColor(for: colorScheme, index: i)
            ))
        }
        
        particleBuffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<Particle>.stride * particleCount,
            options: .storageModeShared
        )!
    }
    
    private func updateColors() {
        var particles = [Particle]()
        let bufferPointer = particleBuffer.contents().assumingMemoryBound(to: Particle.self)
        
        for i in 0..<particleCount {
            let pos = bufferPointer[i].position
            let vel = bufferPointer[i].velocity
            particles.append(Particle(
                position: pos,
                velocity: vel,
                color: Self.getColor(for: colorScheme, index: i)
            ))
        }
        
        particleBuffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<Particle>.stride * particleCount,
            options: .storageModeShared
        )!
    }
    
    func updateTouches(_ touches: [SIMD2<Float>]) {
        touchPoints = touches
    }
    
    func clearTouches() {
        touchPoints.removeAll()
    }
    
    // MARK: - Drawing
    
    func draw() {
        guard let drawable = metalLayer.nextDrawable() else { return }
        
        let commandBuffer = commandQueue.makeCommandBuffer()!
        
        let computeEncoder = commandBuffer.makeComputeCommandEncoder()!
        computeEncoder.setComputePipelineState(computePipeline)
        computeEncoder.setBuffer(particleBuffer, offset: 0, index: 0)
        
        var deltaTime: Float = 1.0 / 60.0
        computeEncoder.setBytes(&deltaTime, length: MemoryLayout<Float>.size, index: 1)
        
        var speedXValue: Float
        var speedYValue: Float
        
        switch interactionMode {
        case .tilt:
            if abs(gravityX) < 0.05 && abs(gravityY) < 0.05 {
                speedXValue = 0
                speedYValue = -speed * 0.6
            } else {
                speedXValue = gravityX * speed * 0.6
                speedYValue = gravityY * speed * 0.6
            }
            
        case .off, .repel, .attract:
            speedXValue = directionX * speed
            speedYValue = directionY * speed
        }
        
        computeEncoder.setBytes(&speedXValue, length: MemoryLayout<Float>.size, index: 2)
        computeEncoder.setBytes(&speedYValue, length: MemoryLayout<Float>.size, index: 3)
        
        var mode = Int32(interactionMode.rawValue)
        computeEncoder.setBytes(&mode, length: MemoryLayout<Int32>.size, index: 4)
        
        let touchCount = UInt32(touchPoints.count)
        var touchStructs: [TouchPoint]
        if touchPoints.isEmpty {
            touchStructs = [TouchPoint(position: SIMD2<Float>(0, 0), force: 0)]
        } else {
            touchStructs = touchPoints.map { TouchPoint(position: $0, force: 1.0) }
        }
        
        let touchBuffer = device.makeBuffer(
            bytes: &touchStructs,
            length: MemoryLayout<TouchPoint>.stride * touchStructs.count,
            options: .storageModeShared
        )
        computeEncoder.setBuffer(touchBuffer, offset: 0, index: 5)
        
        var finalTouchCount = touchPoints.isEmpty ? UInt32(0) : touchCount
        computeEncoder.setBytes(&finalTouchCount, length: MemoryLayout<UInt32>.size, index: 6)
        
        let threadsPerGroup = MTLSize(width: 256, height: 1, depth: 1)
        let threadGroups = MTLSize(
            width: (particleCount + 255) / 256,
            height: 1,
            depth: 1
        )
        computeEncoder.dispatchThreadgroups(threadGroups, threadsPerThreadgroup: threadsPerGroup)
        computeEncoder.endEncoding()
        
        let renderPassDesc = MTLRenderPassDescriptor()
        renderPassDesc.colorAttachments[0].texture = drawable.texture
        renderPassDesc.colorAttachments[0].loadAction = .clear
        renderPassDesc.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        renderPassDesc.colorAttachments[0].storeAction = .store
        
        let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDesc)!
        renderEncoder.setRenderPipelineState(renderPipeline)
        renderEncoder.setVertexBuffer(particleBuffer, offset: 0, index: 0)
        
        var shapeInt: Int32 = particleShape == .circle ? 1 : 0
        renderEncoder.setFragmentBytes(&shapeInt, length: MemoryLayout<Int32>.size, index: 0)
        
        renderEncoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: particleCount)
        renderEncoder.endEncoding()
        
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
    
    deinit {
        motionManager.stopDeviceMotionUpdates()
    }
}
