# ✨ Metal Particle System

[![Platform](https://img.shields.io/badge/platform-iOS-blue)](https://developer.apple.com/ios/)
[![Metal](https://img.shields.io/badge/Metal-2.0-red)](https://developer.apple.com/metal/)
[![Swift](https://img.shields.io/badge/Swift-5.7-orange)](https://swift.org/)

High‑performance particle system built with **Metal** and **UIKit**.  
Render **1000+ particles at 60 FPS** with real‑time touch interaction and gyroscope control.

## 🎮 Features

| Feature | Description |
|---------|-------------|
| 🎯 **Particle count** | 100 – 50,000 particles (adjustable) |
| 🎨 **Color schemes** | Rainbow, Gold, Random, Red, Blue, Green, White |
| ⬜ **Shape** | Circle or square, with glow effect |
| 🧭 **Direction** | 9‑way directional control (including diagonal) |
| 🖐️ **Touch modes** | Repel (push away) / Attract (pull toward finger) |
| 📱 **Tilt control** | Particles follow device orientation (gyroscope) |
| ⚙️ **Settings** | Real‑time adjustment of speed, radius, force |
| 🔄 **Reset** | One‑tap particle position reset |

## 🛠️ Tech Stack

- **Metal** – GPU compute + rendering pipelines
- **UIKit** – Native iOS interface
- **CoreMotion** – Gyroscope integration
- **CADisplayLink** – 60 FPS animation
- **SIMD** – Vector math acceleration

## 📱 Requirements

- iOS 14.0+
- Xcode 13.0+
- Real device for gyroscope (simulator works with touch only)

## 🚀 Performance

| Device | Recommended particle count |
|--------|---------------------------|
| Simulator | 500 – 1,000 |
| iPhone 8–11 | 10,000 – 30,000 |
| iPhone 12+ | 50,000 – 100,000 |

## 📂 Project Structure

```
ParticleMetal/
├── ViewController.swift           # Main screen + navigation
├── SettingsViewController.swift   # Settings UI with delegation
├── ParticleMetalView.swift        # Metal layer + touch handling
├── ParticleRenderer.swift         # GPU pipelines + buffers
└── Shaders.metal                  # Compute, vertex & fragment shaders
```

## 🎯 How It Works

1. **GPU compute shader** updates particle positions in parallel
2. **Touch / gyroscope** data is passed to GPU every frame
3. **Vertex shader** transforms particles into screen points
4. **Fragment shader** renders circles or squares with glow

<img width="306" alt="Simulator Screenshot - iPhone 17 - 2026-04-30 at 16 36 10" src="https://github.com/user-attachments/assets/c2e73af1-b3f0-48b5-b6ca-693e74b6b2a9" />
 <img width="306"  alt="Simulator Screenshot - iPhone 17 - 2026-04-30 at 16 36 59" src="https://github.com/user-attachments/assets/e8ce07ea-d1da-45a8-ad58-1572966b00cb" />
