import UIKit

protocol SettingsDelegate: AnyObject {
    func didUpdateSettings(shape: ParticleShape, colorScheme: ColorScheme, speed: Float, directionX: Float, directionY: Float, particleCount: Int, interactionMode: InteractionMode)
}

enum ParticleShape {
    case square, circle
}

enum ColorScheme: String, CaseIterable {
    case rainbow = "🌈"
    case gold = "✨"
    case random = "🎲"
    case red = "🔴"
    case blue = "🔵"
    case green = "🟢"
    case white = "⬜️"
}

enum InteractionMode: Int {
    case off = 0
    case repel = 1
    case attract = 2
    case tilt = 3
}

class SettingsViewController: UIViewController {
    
    weak var delegate: SettingsDelegate?
    
    var currentShape: ParticleShape = .circle
    var currentColorScheme: ColorScheme = .rainbow
    var currentSpeed: Float = 0.5
    var currentDirectionX: Float = 0
    var currentDirectionY: Float = -0.3
    var currentParticleCount: Int = 500
    var currentInteractionMode: InteractionMode = .off
    
    // MARK: - UI Elements
    
    private let modeSegmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["🚫 Off", "👆 Отталк", "🧲 Притяж", "📱 Наклон"])
        control.selectedSegmentIndex = 0
        return control
    }()
    
    private let shapeSegmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Круг", "Квадрат"])
        control.selectedSegmentIndex = 0
        return control
    }()
    
    private let colorCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 80, height: 44)
        layout.minimumInteritemSpacing = 8
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        return cv
    }()
    
    private let speedLabel: UILabel = {
        let label = UILabel()
        label.text = "Скорость: 0.5"
        label.textColor = .white
        label.font = .monospacedDigitSystemFont(ofSize: 14, weight: .medium)
        return label
    }()
    
    private let speedSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0.1
        slider.maximumValue = 1.5
        return slider
    }()
    
    private let speedTextField: UITextField = {
        let textField = UITextField()
        textField.borderStyle = .roundedRect
        textField.keyboardType = .decimalPad
        textField.textAlignment = .center
        textField.font = .systemFont(ofSize: 14)
        textField.widthAnchor.constraint(equalToConstant: 50).isActive = true
        return textField
    }()
    
    private let directionSegmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["↖️", "⬆️", "↗️", "⬅️", "⬛️", "➡️", "↙️", "⬇️", "↘️"])
        control.selectedSegmentIndex = 7
        return control
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.text = "Количество: 500"
        label.textColor = .white
        label.font = .monospacedDigitSystemFont(ofSize: 14, weight: .medium)
        return label
    }()
    
    private let countSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 100
        slider.maximumValue = 50000
        slider.value = 500
        return slider
    }()
    
    private let countTextField: UITextField = {
        let textField = UITextField()
        textField.borderStyle = .roundedRect
        textField.keyboardType = .numberPad
        textField.textAlignment = .center
        textField.font = .systemFont(ofSize: 14)
        textField.widthAnchor.constraint(equalToConstant: 70).isActive = true
        return textField
    }()
    
    private let applyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Применить", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 16)
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTargets()
        setupCollectionView()
        loadCurrentValues()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        title = "Настройки"
        navigationController?.navigationBar.prefersLargeTitles = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        stackView.addArrangedSubview(createSection(title: "РЕЖИМ", view: modeSegmentedControl))
        stackView.addArrangedSubview(createSection(title: "ФОРМА", view: shapeSegmentedControl))
        stackView.addArrangedSubview(createSection(title: "ЦВЕТ", view: colorCollectionView, height: 60))
        
        let speedContainer = UIStackView()
        speedContainer.axis = .horizontal
        speedContainer.spacing = 12
        speedContainer.alignment = .center
        speedContainer.addArrangedSubview(speedLabel)
        speedContainer.addArrangedSubview(speedSlider)
        speedContainer.addArrangedSubview(speedTextField)
        stackView.addArrangedSubview(createSection(title: "СКОРОСТЬ", view: speedContainer))
        
        stackView.addArrangedSubview(createSection(title: "НАПРАВЛЕНИЕ", view: directionSegmentedControl))
        
        let countContainer = UIStackView()
        countContainer.axis = .horizontal
        countContainer.spacing = 12
        countContainer.alignment = .center
        countContainer.addArrangedSubview(countLabel)
        countContainer.addArrangedSubview(countSlider)
        countContainer.addArrangedSubview(countTextField)
        stackView.addArrangedSubview(createSection(title: "ЧАСТИЦЫ", view: countContainer))
        
        stackView.addArrangedSubview(applyButton)
        
        let scrollView = UIScrollView()
        scrollView.addSubview(stackView)
        view.addSubview(scrollView)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }
    
    private func createSection(title: String, view: UIView, height: CGFloat? = nil) -> UIView {
        let container = UIView()
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .secondaryLabel
        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(titleLabel)
        container.addSubview(view)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            view.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        if let height = height {
            view.heightAnchor.constraint(equalToConstant: height).isActive = true
        }
        
        return container
    }
    
    private func setupTargets() {
        modeSegmentedControl.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        shapeSegmentedControl.addTarget(self, action: #selector(shapeChanged), for: .valueChanged)
        speedSlider.addTarget(self, action: #selector(speedChanged), for: .valueChanged)
        directionSegmentedControl.addTarget(self, action: #selector(directionChanged), for: .valueChanged)
        countSlider.addTarget(self, action: #selector(countChanged), for: .valueChanged)
        applyButton.addTarget(self, action: #selector(applySettings), for: .touchUpInside)
        
        speedTextField.addTarget(self, action: #selector(speedTextChanged), for: .editingDidEnd)
        countTextField.addTarget(self, action: #selector(countTextChanged), for: .editingDidEnd)
    }
    
    private func setupCollectionView() {
        colorCollectionView.delegate = self
        colorCollectionView.dataSource = self
        colorCollectionView.register(ColorCell.self, forCellWithReuseIdentifier: "ColorCell")
    }
    
    private func loadCurrentValues() {
        modeSegmentedControl.selectedSegmentIndex = currentInteractionMode.rawValue
        shapeSegmentedControl.selectedSegmentIndex = currentShape == .circle ? 0 : 1
        speedSlider.value = currentSpeed
        speedLabel.text = String(format: "Скорость: %.2f", currentSpeed)
        speedTextField.text = String(format: "%.2f", currentSpeed)
        countSlider.value = Float(currentParticleCount)
        countLabel.text = "Количество: \(currentParticleCount)"
        countTextField.text = "\(currentParticleCount)"
        
        let directionCode = directionToCode(x: currentDirectionX, y: currentDirectionY)
        directionSegmentedControl.selectedSegmentIndex = directionCode
    }
    
    private func directionToCode(x: Float, y: Float) -> Int {
        if x == 0 && y == -0.3 { return 7 }
        if x == 0 && y == 0.3 { return 1 }
        if x == 0 && y == 0 { return 4 }
        if x == -0.02 && y == -0.3 { return 6 }
        if x == 0.02 && y == -0.3 { return 8 }
        if x == -0.02 && y == 0.3 { return 0 }
        if x == 0.02 && y == 0.3 { return 2 }
        if x == -0.02 && y == 0 { return 3 }
        if x == 0.02 && y == 0 { return 5 }
        return 7
    }
    
    // MARK: - Actions    
    @objc private func modeChanged() {
        currentInteractionMode = InteractionMode(rawValue: modeSegmentedControl.selectedSegmentIndex) ?? .off
    }
    
    @objc private func shapeChanged() {
        currentShape = shapeSegmentedControl.selectedSegmentIndex == 0 ? .circle : .square
    }
    
    @objc private func speedChanged() {
        currentSpeed = speedSlider.value
        speedLabel.text = String(format: "Скорость: %.2f", currentSpeed)
        speedTextField.text = String(format: "%.2f", currentSpeed)
    }
    
    @objc private func speedTextChanged() {
        guard let text = speedTextField.text,
              let value = Float(text.replacingOccurrences(of: ",", with: ".")) else { return }
        currentSpeed = max(0.1, min(1.5, value))
        speedSlider.value = currentSpeed
        speedLabel.text = String(format: "Скорость: %.2f", currentSpeed)
        speedTextField.text = String(format: "%.2f", currentSpeed)
    }
    
    @objc private func directionChanged() {
        switch directionSegmentedControl.selectedSegmentIndex {
        case 0: currentDirectionX = -0.02; currentDirectionY = 0.3
        case 1: currentDirectionX = 0; currentDirectionY = 0.3
        case 2: currentDirectionX = 0.02; currentDirectionY = 0.3
        case 3: currentDirectionX = -0.02; currentDirectionY = 0
        case 4: currentDirectionX = 0; currentDirectionY = 0
        case 5: currentDirectionX = 0.02; currentDirectionY = 0
        case 6: currentDirectionX = -0.02; currentDirectionY = -0.3
        case 7: currentDirectionX = 0; currentDirectionY = -0.3
        case 8: currentDirectionX = 0.02; currentDirectionY = -0.3
        default: break
        }
    }
    
    @objc private func countChanged() {
        currentParticleCount = Int(countSlider.value)
        countLabel.text = "Количество: \(currentParticleCount)"
        countTextField.text = "\(currentParticleCount)"
    }
    
    @objc private func countTextChanged() {
        guard let text = countTextField.text,
              let value = Int(text) else { return }
        currentParticleCount = max(100, min(50000, value))
        countSlider.value = Float(currentParticleCount)
        countLabel.text = "Количество: \(currentParticleCount)"
        countTextField.text = "\(currentParticleCount)"
    }
    
    @objc private func applySettings() {
        delegate?.didUpdateSettings(
            shape: currentShape,
            colorScheme: currentColorScheme,
            speed: currentSpeed,
            directionX: currentDirectionX,
            directionY: currentDirectionY,
            particleCount: currentParticleCount,
            interactionMode: currentInteractionMode
        )
        dismiss(animated: true)
    }
}

// MARK: - UICollectionViewDelegate, DataSource

extension SettingsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ColorScheme.allCases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ColorCell", for: indexPath) as! ColorCell
        let scheme = ColorScheme.allCases[indexPath.row]
        cell.configure(with: scheme, isSelected: scheme == currentColorScheme)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        currentColorScheme = ColorScheme.allCases[indexPath.row]
        collectionView.reloadData()
    }
}

// MARK: - ColorCell

class ColorCell: UICollectionViewCell {
    private let label = UILabel()
    private let checkmark = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        layer.cornerRadius = 8
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemGray4.cgColor
        
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 13)
        
        checkmark.text = "✓"
        checkmark.textColor = .systemBlue
        checkmark.font = .boldSystemFont(ofSize: 14)
        checkmark.textAlignment = .right
        checkmark.isHidden = true
        
        let stack = UIStackView(arrangedSubviews: [label, checkmark])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8)
        ])
    }
    
    func configure(with scheme: ColorScheme, isSelected: Bool) {
        label.text = scheme.rawValue
        checkmark.isHidden = !isSelected
        backgroundColor = isSelected ? UIColor.systemGray5 : .clear
    }
}
