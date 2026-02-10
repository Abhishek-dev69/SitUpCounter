# 🏋️ SitUp Counter – iOS App (UIKit + Vision)

A real-time **Sit-Up Counter iOS application** built using **Swift, UIKit, AVFoundation, and Apple Vision framework**.
The app uses the **front camera** to detect human body movement, overlays a **live skeleton**, and **counts sit-ups automatically** during a workout session.

---

## 🚀 Features

* 📷 **Front Camera Access**
* 🦴 **Live Human Skeleton Overlay**
* 🔍 **Real-time Body Pose Detection**
* 🔢 **Automatic Sit-Up Counting**
* ▶️ **Start Session Automatically**
* ⏹️ **STOP Button to End Session**
* 📊 **Final Sit-Up Count Display**
* ⚡ **Smooth & Lightweight (No ML Model Training Needed)**

---

## 🧠 How It Works

1. The app requests **camera permission**
2. Uses **AVCaptureSession** to stream live video
3. Applies **Vision’s Human Body Pose Detection**
4. Tracks **upper-body vertical movement**
5. Detects **down → up motion**
6. Counts **one sit-up per full motion**
7. Stops session on **STOP button**
8. Displays total sit-ups in an alert

> The detection logic is intentionally **forgiving**, so even **imperfect posture** or **partial sit-ups** are counted.

---

## 🛠️ Tech Stack

* **Language:** Swift
* **UI Framework:** UIKit
* **Camera:** AVFoundation
* **Pose Detection:** Vision (`VNDetectHumanBodyPoseRequest`)
* **Architecture:** MVC
* **Threading:** Background Camera Queue (Performance Safe)

---

## 📱 Screens Overview

* **Live Camera Preview**
* **Skeleton Overlay**
* **Sit-Up Counter Label**
* **STOP Button**
* **Session Summary Alert**

---

## 📂 Project Structure

```
SitUpCounter/
│
├── CameraViewController.swift   // Camera + Vision pipeline
├── SitUpCounter.swift           // Sit-up detection logic
├── SkeletonView.swift           // Skeleton drawing overlay
├── AppDelegate.swift
├── SceneDelegate.swift
└── Info.plist                   // Camera permission
```

---

## 🔐 Permissions

This app requires camera access.

Add the following key in `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required to track body movement and count sit-ups.</string>
```

---

## ▶️ How to Run

1. Clone the repository
2. Open the project in **Xcode**
3. Connect a **real iPhone** (Vision body tracking doesn’t work properly on simulator)
4. Grant camera permission
5. Start doing sit-ups 💪
6. Tap **STOP** to see your total reps

---

## ⚠️ Known Notes

* Works best with:

  * Front camera
  * Full upper body visible
  * Stable phone position
* Minor camera logs (`FigCaptureSourceRemote`) are **normal** and safe to ignore

---

## 🎯 Future Improvements

* ⏱️ Time-based workout sessions
* 🔊 Sound feedback per rep
* 📈 Rep analytics & graphs
* 💾 Workout history storage
* 🎯 Accuracy slider (Easy → Strict)

---

## 📌 Learning Outcomes

This project demonstrates:

* Real-time camera processing
* Apple Vision framework usage
* Multithreading for performance
* Motion-based activity detection
* UIKit-based custom overlays

---

## 👨‍💻 Author

**Abhishek Singh**
iOS Developer | Computer Science Engineer
Passionate about **iOS, AI, and real-world problem solving**

---

## ⭐ If you like this project

Give it a ⭐ on GitHub and feel free to fork or contribute!
