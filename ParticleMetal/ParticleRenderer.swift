import Metal
import QuartzCore
import UIKit

class ParticleRenderer {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let computePipeline: MTLComputePipelineState
    private let renderPipeline: MTLRenderPipelineState
    private var particleBuffer: MTLBuffer
    private let particleCount = 1000
    private let metalLayer: CAMetalLayer
    
    init(metalLayer: CAMetalLayer) {
        self.metalLayer = metalLayer
        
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
        
        var particles = [Particle]()
        for _ in 0..<particleCount {
            particles.append(Particle(
                position: SIMD2<Float>(
                    Float.random(in: -1...1),
                    Float.random(in: -1...1)
                ),
                velocity: SIMD2<Float>(
                    Float.random(in: -0.02...0.02),
                    Float.random(in: -0.5...0)
                ),
                color: SIMD4<Float>(
                    Float.random(in: 0.5...1.0),
                    Float.random(in: 0.5...1.0),
                    Float.random(in: 0.5...1.0),
                    1.0
                )
            ))
        }
        
        particleBuffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<Particle>.stride * particleCount,
            options: .storageModeShared
        )!
        
        guard let library = device.makeDefaultLibrary() else {
            fatalError("Failed to create default library")
        }
        
        guard let computeFunc = library.makeFunction(name: "updateParticles"),
              let vertexFunc = library.makeFunction(name: "vertexShader"),
              let fragmentFunc = library.makeFunction(name: "fragmentShader") else {
            fatalError("Failed to find shader functions")
        }
        
        computePipeline = try! device.makeComputePipelineState(function: computeFunc)
        
        let renderDesc = MTLRenderPipelineDescriptor()
        renderDesc.vertexFunction = vertexFunc
        renderDesc.fragmentFunction = fragmentFunc
        renderDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
        
        renderPipeline = try! device.makeRenderPipelineState(descriptor: renderDesc)
    }
    
    func draw() {
        guard let drawable = metalLayer.nextDrawable() else { return }
        
        let commandBuffer = commandQueue.makeCommandBuffer()!
        
        let computeEncoder = commandBuffer.makeComputeCommandEncoder()!
        computeEncoder.setComputePipelineState(computePipeline)
        computeEncoder.setBuffer(particleBuffer, offset: 0, index: 0)
        
        var deltaTime: Float = 1.0 / 60.0
        computeEncoder.setBytes(&deltaTime, length: MemoryLayout<Float>.size, index: 1)
        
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
        
        var viewportSize = SIMD2<Float>(Float(metalLayer.drawableSize.width), Float(metalLayer.drawableSize.height))
        renderEncoder.setVertexBytes(&viewportSize, length: MemoryLayout<SIMD2<Float>>.size, index: 1)
        
        renderEncoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: particleCount)
        renderEncoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
