# Dog Vital Tracker — Project Spec

## Vision

"Whoop for dogs" — a screenless sensor pod that clips onto any dog collar, paired with a subscription iOS app that delivers real-time health insights, recovery scores, and early illness detection.

## Hardware: Polar H10 Heart Rate Sensor

### Physical Specs

- **Weight:** ~21g (sensor pod only)
- **Dimensions:** Sensor pod snaps out of chest strap
- **Battery:** CR2025 coin cell, ~400 hours battery life, user-replaceable
- **Water resistance:** Waterproof (swimming-rated)
- **Operating temperature:** -10°C to +50°C / 14°F to 122°F
- **Connectivity:** Bluetooth Low Energy (BLE) + ANT+
- **Dual connection:** Can connect to 2 Bluetooth devices simultaneously

### Sensor Capabilities (via SDK)

| Sensor        | Data                                  | Sample Rate                           | Range/Resolution                      |
| ------------- | ------------------------------------- | ------------------------------------- | ------------------------------------- |
| ECG           | Single-lead electrocardiography in µV | 130 Hz                                | Clinical-grade when skin contact made |
| Accelerometer | 3-axis acceleration in mG             | 25 / 50 / 100 / 200 Hz (configurable) | ±2G, ±4G, ±8G (configurable)          |
| Heart Rate    | BPM + RR intervals in ms              | 1 Hz                                  | Standard BLE HR Service               |

### Internal Recording

- Can record HR data internally on-device (1 recording at a time)
- Start/stop recording via SDK
- List, read, and remove stored recordings via SDK
- HR recording supports 1-second sample time
- Useful for standalone operation when phone is out of BLE range

---

## SDK: Polar BLE SDK

### Overview

- **Repository:** https://github.com/polarofficial/polar-ble-sdk
- **iOS support:** iOS 14.0+
- **Language:** Swift
- **Architecture:** ReactiveX (RxSwift)
- **License:** Free for private and commercial use
- **Package manager:** Swift Package Manager (Carthage NOT supported)

### Swift Package Manager

```swift
dependencies: [
    .package(
        name: "PolarBleSdk",
        url: "https://github.com/polarofficial/polar-ble-sdk.git",
        .upToNextMajor(from: "6.0.0")
    )
]
```

### iOS Project Setup Requirements

1. Enable **Background Modes** → "Uses Bluetooth LE accessories"
2. Add to Info.plist: `NSBluetoothAlwaysUsageDescription`

### SDK Features (enable only what you need)

```swift
PolarBleApi.PolarBleSdkFeature.FEATURE_HR                        // Heart rate streaming
PolarBleApi.PolarBleSdkFeature.FEATURE_POLAR_SDK_MODE             // Raw data streaming (ECG, ACC)
PolarBleApi.PolarBleSdkFeature.FEATURE_BATTERY_INFO               // Battery level
PolarBleApi.PolarBleSdkFeature.FEATURE_POLAR_H10_EXERCISE_RECORDING // On-device recording
PolarBleApi.PolarBleSdkFeature.FEATURE_POLAR_OFFLINE_RECORDING    // Offline recording
PolarBleApi.PolarBleSdkFeature.FEATURE_POLAR_ONLINE_STREAMING     // Real-time data streaming
PolarBleApi.PolarBleSdkFeature.FEATURE_POLAR_DEVICE_TIME_SETUP    // Device time sync
PolarBleApi.PolarBleSdkFeature.FEATURE_DEVICE_INFO                // Device info
```

### Data Available via SDK

| Data Type          | Details                                              |
| ------------------ | ---------------------------------------------------- |
| Heart Rate         | BPM, 1 Hz sample rate                                |
| RR Intervals       | Inter-beat intervals in ms and 1/1024 format         |
| ECG                | Raw µV data at 130 Hz                                |
| Accelerometer      | 3-axis mG data at 25/50/100/200 Hz, range 2G/4G/8G   |
| Internal Recording | Start/stop, status, list/read/remove stored sessions |
| Battery Level      | Percentage remaining                                 |
| Device Info        | Firmware version, device ID                          |

### Connection

```swift
// Connect by device ID (printed on sensor)
api.connectToDevice("<DEVICE_ID>")

// Auto-connect to nearest device
api.autoConnectToDevice(-50, nil, nil).subscribe()

// Scan and select
api.searchForDevice()
```

---

## Dog Vital Signs — What to Extract

### From Accelerometer (works through fur, no skin contact needed)

**Ballistocardiography (BCG) Heart Rate Detection:**

- The heartbeat creates a mechanical impulse that travels through the body
- A high-sensitivity accelerometer pressed against the neck detects these micro-vibrations
- Requires signal processing to isolate heartbeat from motion noise
- Best accuracy when dog is at rest or sleeping
- Validated in research: BCG on dogs achieved R² = 0.94 correlation with ECG (CareSix Sense1 study)
- Recommended: Sample at 200 Hz, ±4G range for BCG extraction

**Respiratory Rate:**

- Breathing creates rhythmic chest/neck movement at lower frequency than heartbeat
- Extractable via bandpass filtering of accelerometer signal (typically 0.1–1 Hz for respiration vs 1–3 Hz for heartbeat)
- BCG studies on dogs achieved R² = 0.61–0.72 for respiratory rate

**Activity Classification:**

- Walking, running, playing, resting — each has distinct accelerometer signatures
- Deep learning on collar-mounted accelerometers validated detection of: eating, drinking, licking, scratching, sniffing, petting (Whistle/Mars Petcare study, 2,500 dogs)
- Use 50 Hz sample rate for activity classification (sufficient, saves battery)

**Sleep Analysis:**

- Duration, restlessness, interruptions
- Distinguish deep rest vs light sleep vs awake via movement patterns

**Gait Analysis:**

- Detect limping, stiffness, mobility changes over time
- Early indicator of arthritis or injury
- Requires 100+ Hz sampling for gait cycle analysis

**Seizure Detection:**

- Sudden, abnormal movement patterns distinguishable from normal activity

**Posture:**

- Standing, sitting, lying down via gravity vector from accelerometer
- Gyroscope data would improve this but H10 only has accelerometer

### From ECG (requires skin contact — electrode must touch bare skin)

- **HRV (Heart Rate Variability)** — stress, recovery, autonomic nervous system health
- **Precise R-R intervals** — millisecond precision, better than BCG
- **Arrhythmia detection** — abnormal heart rhythms
- Note: ECG will NOT work through fur. Would require shaving a small patch on the neck or using conductive pin electrodes that penetrate through coat.

### From Heart Rate (BLE HR Service)

- Standard BPM output — this uses the ECG electrodes on the chest strap
- On a dog without skin contact, this will likely NOT produce reliable readings
- Do not rely on this for the dog use case

### Derived Insights (app-layer calculations)

| Insight        | Inputs                                                   | Description                         |
| -------------- | -------------------------------------------------------- | ----------------------------------- |
| Recovery Score | Resting HR + HRV + sleep quality + activity              | Daily readiness metric (like Whoop) |
| Strain Score   | Activity intensity + duration + HR during exercise       | Daily exertion relative to baseline |
| Health Alert   | Resting HR trending up, RR changing, activity dropping   | Early illness detection             |
| Pain Detection | Posture changes + gait + sleep restlessness + activity   | Composite pain indicator            |
| Calorie Burn   | Activity intensity + duration + dog weight/breed         | Estimated energy expenditure        |
| Stress/Anxiety | Elevated resting HR + restless sleep + excessive panting | Behavioural health indicator        |
| Sleep Score    | Total duration + interruptions + restlessness            | Nightly sleep quality metric        |

---

## Technical Architecture

### App Stack

- **Language:** Swift / SwiftUI
- **Minimum iOS:** 14.0
- **BLE:** Polar BLE SDK (RxSwift-based)
- **Signal Processing:** Accelerate framework (vDSP for FFT, filtering)
- **Local Storage:** Core Data or SwiftData for session history
- **Health Integration:** HealthKit (optional, for owner's reference)
- **Backend:** TBD (CloudKit, Firebase, or custom)

### Data Pipeline

```
Polar H10 Sensor
    │
    ├── Accelerometer @ 200Hz (BCG raw data)
    ├── HR @ 1Hz (may not work without skin contact)
    └── ECG @ 130Hz (requires skin contact)
    │
    ▼
BLE Stream (Polar SDK / RxSwift)
    │
    ▼
On-Device Signal Processing (Swift / Accelerate)
    ├── Bandpass filter: isolate heartbeat band (1-3 Hz)
    ├── Bandpass filter: isolate respiration band (0.1-1 Hz)
    ├── Motion artifact detection & removal
    ├── Activity classification (ML model)
    └── Peak detection for BCG J-waves → heart rate
    │
    ▼
Health Metrics Engine
    ├── Heart rate (from BCG)
    ├── Respiratory rate
    ├── Activity type & intensity
    ├── Sleep stages
    ├── Recovery / Strain scores
    └── Anomaly detection & alerts
    │
    ▼
UI Layer (SwiftUI)
    ├── Dashboard (daily overview)
    ├── Heart rate trends
    ├── Sleep analysis
    ├── Activity log
    ├── Health alerts
    └── Vet sharing / export
```

### Key Signal Processing Notes

- **BCG heart rate extraction** is the core technical challenge
- Dog resting heart rate: 60–140 BPM (varies by breed/size)
- Dog respiratory rate: 15–30 breaths/min at rest
- Best BCG accuracy when dog is stationary (resting, sleeping)
- Motion artifacts from walking/running will corrupt BCG signal — detect motion state first, only extract HR during rest periods
- Consider burst sampling: measure at 200Hz for 30-second windows every few minutes rather than continuous streaming to preserve battery

### BLE Background Operation

- iOS requires specific handling for background BLE
- Enable "Uses Bluetooth LE accessories" in Background Modes
- Connection can be maintained in background but may be throttled
- Consider using H10 internal recording as fallback when app is backgrounded

---

## Prototype Plan

### Week 1: Validate BCG on Dogs

1. Buy Polar H10 (~$130 AUD)
2. Pop sensor pod out of chest strap
3. Mount firmly against dog's neck on a collar (zip-tie or silicone holder)
4. Build minimal Swift app that streams 200Hz accelerometer data
5. Record raw data with dog at rest, walking, sleeping
6. Analyse offline — can you see heartbeat peaks in the accelerometer signal?

### Week 2-3: Signal Processing Prototype

1. Implement bandpass filtering (1-3 Hz) on accelerometer data
2. Implement peak detection for BCG J-waves
3. Compare extracted HR against manual pulse count or vet reading
4. Test across different dog sizes/breeds if possible

### Week 4+: App MVP

1. Real-time heart rate display from BCG
2. Activity detection (rest vs active)
3. Basic sleep tracking
4. Daily summary dashboard

---

## Key Resources

### Polar SDK

- GitHub: https://github.com/polarofficial/polar-ble-sdk
- iOS SDK source: `polar-sdk-ios/` directory
- Example apps: `examples/` directory
- Technical docs: `technical_documentation/` directory
- Developer page: https://polar.com/en/developers

### Research References

- BCG on dogs (CareSix): https://pmc.ncbi.nlm.nih.gov/articles/PMC12031628/
- Smartwatch HR on dogs (Garmin/Samsung validated): https://www.sciencedirect.com/science/article/abs/pii/S1938973622000307
- Invoxia collar validation (IMU-based, 0.38% HR error): https://www.biorxiv.org/content/10.1101/2023.06.09.544347v1.full
- Canine behaviour classification from accelerometer: https://pmc.ncbi.nlm.nih.gov/articles/PMC8228965/
- Smartphone mechanocardiography on dogs: https://link.springer.com/article/10.1186/s12938-019-0667-9
- NC State wearable canine heart monitor (ECG+PPG+IMU): https://ciigar.csc.ncsu.edu/files/bib/Brugarolas2015-DogHeartMonitor.pdf

### Future Hardware Migration Path

When ready to move beyond the Polar H10 prototype:

- **Movesense HR+** — OEM-ready sensor pod, customizable firmware, 1-wire extension connector for adding sensors
- **CareSix Coton Sense 1** — Only commercial BCG-for-dogs device, partnership opportunity
- **Chinese OEM** (J-Style, iSmarch) — Custom sensor pod at $15-30/unit at 1000+ MOQ for production
