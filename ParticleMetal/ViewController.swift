import UIKit

class ViewController: UIViewController, SettingsDelegate {
    
    private var metalView: ParticleMetalView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        title = "Particle System"
        
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.barStyle = .black
        
        let settingsButton = UIBarButtonItem(
            image: UIImage(systemName: "gear"),
            style: .plain,
            target: self,
            action: #selector(openSettings)
        )
        
        let resetButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(resetParticles)
        )
        
        navigationItem.rightBarButtonItems = [settingsButton, resetButton]
        
        metalView = ParticleMetalView(frame: view.bounds)
        metalView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(metalView)
    }

    @objc private func resetParticles() {
        metalView.renderer?.resetParticles()
    }
    
    
    @objc private func openSettings() {
        guard let renderer = metalView.renderer else { return }
        
        let settingsVC = SettingsViewController()
        settingsVC.delegate = self
        
        settingsVC.currentShape = renderer.particleShape
        settingsVC.currentColorScheme = renderer.colorScheme
        settingsVC.currentSpeed = renderer.speed
        settingsVC.currentDirectionX = renderer.directionX
        settingsVC.currentDirectionY = renderer.directionY
        settingsVC.currentParticleCount = metalView.getCurrentParticleCount()
        settingsVC.currentInteractionMode = renderer.interactionMode
        
        let navController = UINavigationController(rootViewController: settingsVC)
        present(navController, animated: true)
    }
    
    // MARK: - SettingsDelegate
    func didUpdateSettings(shape: ParticleShape, colorScheme: ColorScheme, speed: Float, directionX: Float, directionY: Float, particleCount: Int, interactionMode: InteractionMode) {
        
        if particleCount != metalView.getCurrentParticleCount() {
            metalView.updateParticleCount(particleCount)
        }
        
        metalView.renderer?.updateSettings(
            shape: shape,
            colorScheme: colorScheme,
            speed: speed,
            directionX: directionX,
            directionY: directionY,
            particleCount: particleCount,
            interactionMode: interactionMode
        )
    }
}
