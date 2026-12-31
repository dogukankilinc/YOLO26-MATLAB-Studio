<div align="center">

🌐 **Language / Dil:** **🇬🇧 English** | [🇹🇷 Türkçe Oku (MAKALE_TR.md)](MAKALE_TR.md)

<br>

<img src="app_icon.png" width="120" height="120" alt="YOLO26 Deployment Studio V2 Logo">

# From ONNX & PyTorch to NVIDIA Jetson AGX Orin in One Window: YOLO26 Deployment Studio V2

**A MATLAB, Simulink & GPU Coder Platform for Object Detection and Two-Stage Scene Text OCR (Rotated OBB + Native Latin/Turkish)**

![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-e16737)
![GPU Coder](https://img.shields.io/badge/GPU%20Coder-TensorRT%20%7C%20cuDNN-76b900)
![Targets](https://img.shields.io/badge/Targets-Windows%20%7C%20Jetson%20%7C%20DRIVE-0078d4)
![Version](https://img.shields.io/badge/Version-v2.0.0-brightgreen)

🇬🇧 **[Home (README.md)](../README.md)** · 📖 **[User Manual (EN)](USER_MANUAL.md)** · 📊 **[AGX Orin FPS Report](reports/AGX_Orin_YOLO26_Full_FPS_Report.md)** · ⬇️ **[Download v2.0.0 (Releases)](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)**

</div>

![YOLO26 Deployment Studio V2 Main Interface](screenshots/v2/ui_studio_overview.png)

---

Training a deep learning model in Python is only half the journey. The real engineering challenge is converting that model into deterministic, low-latency **C++/CUDA** code and deploying it reliably onto embedded hardware such as **NVIDIA Jetson AGX Orin** or **NVIDIA DRIVE**.

To unify that entire workflow inside the **MATLAB, Simulink, and GPU Coder** ecosystem, I am excited to release **YOLO26 Deployment Studio v2.0.0**.

While v1.0 focused solely on COCO object detection, v2.0 evolves into a **dual-task** deployment studio: both **Object Detection** and two-stage **Scene Text OCR** (with rotated bounding boxes and native Latin/Turkish character support) can now be validated, compiled, and deployed from one guided window to Windows PC, NVIDIA Jetson, and NVIDIA DRIVE targets.

---

## 1. Why I Built This

When moving vision models from prototype to edge hardware, engineering teams repeatedly hit the same friction points:

- **Export friction:** Getting PyTorch models cleanly into GPU Coder-compatible ONNX or ExportedProgram (`.pt2`) formats
- **Compatibility guesswork:** Manually matching `TensorRT / cuDNN`, `FP32 / FP16`, and `C++ / C` toolchain rules
- **Cross-compilation overhead:** Managing SSH builds, toolchains, and dependencies on NVIDIA Jetson boards
- **Simulink boilerplate:** Wiring V4L2 camera capture, preprocessing, inference, visualization, and SDL display blocks from scratch
- **Lack of real hardware numbers:** Relying on rough estimates instead of repeatable FPS and latency measurements on the target board

> [!NOTE]
> **YOLO26 Deployment Studio V2** turns that entire chain into a validated, guided, single-window MATLAB Add-On.

---

## 2. What’s New in v2.0

### Dual-Task Selector (Object Detection + Scene Text OCR)

A new **TASK** switcher at the top of the left sidebar lets you jump seamlessly between two computer vision pipelines:

- **Object Detection:** `YOLO26n / s / m / l / x` (COCO 80 classes, `640×640` input)
- **Scene Text OCR:** `YOLO26n / s / m / l / x-Text OBB` (`640×640`, `960×960`, `1280×1280`, and `1920×1920` input resolutions)

<table>
  <tr>
    <td width="50%" align="center">
      <img src="screenshots/v2/ui_realtime_objdet.png" width="100%" alt="Real-Time Object Detection Tab">
      <br>
      <sub><b>Figure 1:</b> Object Detection tab — <code>YOLO26n</code> ONNX running on <code>street1.jpg</code> with 12 detections (80.5 ms native preview).</sub>
    </td>
    <td width="50%" align="center">
      <img src="screenshots/v2/ui_realtime_ocr.png" width="100%" alt="Real-Time 2-Stage Scene Text OCR Tab">
      <br>
      <sub><b>Figure 2:</b> Two-stage Scene Text OCR tab — <code>YOLO26n-Text</code> OBB + <code>PP-OCRv5</code> with live recognized text readout (12 words).</sub>
    </td>
  </tr>
</table>

### Two-Stage Scene Text OCR (Rotated OBB + Latin/Turkish Support)

The centerpiece of V2 is its production-ready, two-stage OCR architecture:

1. **Stage 1 — Detection (`YOLO26-Text OBB`):** Detects horizontal and arbitrarily rotated words using *Oriented Bounding Boxes*.
2. **Stage 2 — Recognition (`PP-OCRv5`):** Rectifies and crops each word, then reads it through a 3-part PP-OCRv5 recognizer (`CNN` + custom CUDA **SVTR** encoder + `CTC` head). An **838-character Latin dictionary** natively supports Turkish diacritics (*ğ, ü, ş, ı, ö, ç, İ*) with automatic 180° orientation rescue on low-confidence crops.

| OCR Mode | Stage 1 (Detection) | Stage 2 (Recognition) | Recommended Use |
|---|---|---|---|
| **ONNX Full OCR** *(default)* | `YOLO26-Text` OBB (`dlnetwork`, 9 raw stride maps) | 3-part `PP-OCRv5` + custom CUDA SVTR (`[48, 320, 3, 8]`) | Peak speed & full text reading on PC and AGX Orin |
| **ONNX Det Only** | `YOLO26-Text` OBB (`dlnetwork`) | — | Highest FPS text localization (`54.56 FPS` on AGX Orin) |
| **PT2 Full OCR** | `YOLO26-Text` (`ExportedProgram`) | `PP-OCRv5` (`ExportedProgram`) | PyTorch EXIR comparison / research |
| **PT2 Det Only** | `YOLO26-Text` (`ExportedProgram`) | — | PyTorch EXIR detector-only test |

![Rotated OBB and Native Turkish Diacritics OCR Demo](screenshots/v2/demo_ocr_turkish_and_obb.png)

*Figure 3: Real two-stage OCR inference outputs — multi-orientation rotated bounding boxes on the left and native Turkish diacritics (`İSTANBUL TÜRKİYE`, `FİGES MÜHENDİSLİK`, `ÖLÇÜM ÇÖZÜMÜ`, `ŞEHİR GÜVENLİĞİ`, `ğüşıöç`) on the right.*

---

## 3. One-Click Jetson & DRIVE Simulink Pipelines + `YOLO26OCR` API

Clicking **Generate Jetson Simulink** automatically builds the complete Embedded Coder + GPU Coder Simulink model matching your active task (`YOLO26_Jetson_Auto`, `YOLO26_OCR_Jetson_Auto`, or `YOLO26_TextDet_Jetson_Auto`). V4L2 camera capture, letterbox preprocessing, TensorRT/cuDNN inference, drawing, SDL display, and **`CLOCK_MONOTONIC`** terminal FPS telemetry are wired automatically.

From the same dialog, you can target **Generic (Orin, Nano, TX2)**, **Xavier**, or **NVIDIA DRIVE** hardware boards.

![Auto-Generated NVIDIA Jetson Simulink Pipelines](screenshots/v2/simulink_jetson_pipelines.png)

*Figure 4: One-click Embedded Coder + GPU Coder Simulink pipelines — Object Detection (`YOLO26_Jetson_Auto`) on top and Two-Stage Scene Text OCR (`YOLO26_OCR_Jetson_Auto`) below.*

### Scripting Outside the UI: `YOLO26OCR` MATLAB API

Engineers can also run the OCR engine directly from MATLAB scripts or batch evaluation pipelines in just four lines:

```matlab
ocr = YOLO26OCR(Backend="auto", DetectorInputSize=640);
res = ocr.recognize(imread("sample_image.png"));
disp(res.FullText);
ocr.visualize(imread("sample_image.png"), res);
```

---

## 4. Verified NVIDIA Jetson AGX Orin Benchmarks (131/132 Live Tests)

Rather than estimating throughput, I benchmarked all model sizes (`n, s, m, l, x`), all resolutions (`640, 960, 1280, 1920`), both formats (`ONNX` and PyTorch `.pt2`), and libraries (`TensorRT FP16/FP32`, `cuDNN FP32`) directly on an **NVIDIA Jetson AGX Orin Developer Kit**.

> [!IMPORTANT]
> **Test Setup:** AGX Orin (`MAXN`, SM `8.7`, CUDA `11.4`, cuDNN `8.6`, TensorRT `8.5`, OpenCV `4.5.4`), MATLAB **R2026a Update 4**, live `/dev/video0` USB camera (`640×480 @ 30 FPS`), `SDL_VIDEODRIVER=dummy`, steady-state median `CLOCK_MONOTONIC` timing (warmup frame excluded).
> **Result:** **`131 / 132` (99.2%)** PASS; **`87 / 87` (100%)** on ONNX.

![NVIDIA Jetson AGX Orin Simulink Compute FPS Benchmarks](screenshots/v2/benchmark_agx_orin_fps.png)

*Figure 5: Verified Simulink Compute FPS on NVIDIA Jetson AGX Orin — Object Detection (`640×640`) on the left and Full 2-Stage OCR scaling (`640 → 1920`) on the right.*

### Peak AGX Orin Compute FPS Highlights

| Task | Best **ONNX** Config | Best **PT2** Config | ONNX / PT2 Speedup |
|---|---|---|---:|
| **Object Detection (`640`)** | **`33.90 FPS`** (`29.50 ms`) — `YOLO26n` TRT FP32 *(cuDNN: `31.10 FPS`, init `3.7 s`)* | **`7.78 FPS`** (`128.50 ms`) — `YOLO26n` TRT FP16 | **`3.56× – 10.23×`** |
| **Full 2-Stage OCR (`640`)** | **`24.82 FPS`** (`40.29 ms`; live `18.94 FPS`) — `YOLO26n-Text` TRT FP16 | **`7.10 FPS`** (`140.86 ms`; live `6.59 FPS`) — `YOLO26n-Text` TRT FP16 | **`3.41× – 7.25×`** |
| **Standalone Text Detection (`640`)** | **`54.56 FPS`** (`18.33 ms`; cuDNN live `29.99 FPS`, init `7.7 s`) — `YOLO26n-Text` TRT FP16 | **`10.68 FPS`** (`93.66 ms`) — `YOLO26n-Text` cuDNN FP32 | **`5.11× – 6.56×`** |

### Full OCR Resolution Scaling (`640 / 960 / 1280 / 1920` Compute FPS)

| Model | `ONNX TRT FP16` | `ONNX TRT FP32` | `ONNX cuDNN FP32` | `PT2 cuDNN FP32` |
|---|---:|---:|---:|---:|
| **`YOLO26n-Text`** | **24.82** / 20.14 / 14.52 / **8.80** | 24.62 / **20.42** / **14.84** / 8.45 | 19.62 / 17.44 / 13.10 / 7.50 | 5.60 / 4.37 / 3.20 / 1.56 |
| **`YOLO26s-Text`** | 23.42 / **17.19** / **11.63** / **6.45** | **23.55** / 16.24 / 11.27 / 5.99 | 20.66 / 14.67 / 10.32 / 5.39 | 4.20 / 2.88 / 1.89 / 1.20 |
| **`YOLO26m-Text`** | **19.34** / **12.14** / **7.95** / **4.09** | 18.43 / 11.28 / 7.20 / 3.72 | 15.65 / 9.86 / 6.36 / 2.96 | 2.73 / 1.59 / 0.99 / 0.66 |
| **`YOLO26l-Text`** | **17.24** / **10.55** / **6.94** / **3.48** | 16.12 / 9.76 / 6.09 / 3.13 | 14.18 / 8.57 / 5.47 / 2.57 | 2.41 / 1.39 / 0.87 / 0.43 |
| **`YOLO26x-Text`** | **13.77** / **7.57** / **4.89** / **2.50** | 11.96 / 6.63 / 4.18 / 2.07 | 10.31 / 5.65 / 3.40 / 1.59 | 1.47 / 0.85 / 0.52 / 0.29 |

### Practical Engineering Takeaways

- **For peak steady-state FPS:** `ONNX + TensorRT (FP16/FP32)` leads clearly across every model size and resolution.
- **For rapid prototyping:** `ONNX + cuDNN FP32` boots in just `3–8` seconds while staying remarkably close to TensorRT throughput — ideal when iterating without waiting for engine warmup.
- **For small, dense text:** `1280×1280` or `1920×1920` ONNX TRT FP16 still sustains **`8.8 – 14.5 FPS`** full 2-stage OCR on AGX Orin.
- **Transparent limitation:** The single non-passing cell in the 132-cell matrix is MATLAB R2026a’s PT2 standalone *`YOLO26x-Text @ 1920 Det Only`* (`~11.6M`-line `.cu` codegen limit). ONNX has no such limitation.

---

## 5. Packaging, Source Protection & One-Click Setup

Compared to the `~382 MB` v1.0 installer, V2 shrinks to a lean **`96.5 MB`** smart starter package:

- **14 Nano starter models bundled:** `YOLO26n` ObjDet + `YOLO26n-Text` (`640/960/1280/1920` ONNX + `640` PT2) + `PP-OCRv5` work offline immediately. Larger `s / m / l / x` models download and export automatically on demand.
- **Source-protected distribution (P-code):** All **17** core UI, workflow, and orchestration modules are locked into MATLAB P-code (`.p`). Only the 13 `%#codegen` helpers, timing header (`yolo26_clock.h`), and 6 Python export scripts required by MathWorks toolchains remain readable.
- **Space-safe Add-On execution:** Builds automatically stage into a writable, space-free directory outside *MATLAB Add-Ons* (`tempdir\YOLO26_Studio_V2_Work`), and Windows `cmd.exe` Python invocations are safely quoted.
- **Automated 7-step setup:** `install_requirements.m` verifies MATLAB toolboxes, MSVC, TensorRT, Python `3.9–3.13` packages, and installs the `.mlappinstall` package automatically (supports both space- and dot-separated filenames).

> [!TIP]
> **Upgrading from v1.0?** Uninstall any older v1.0 YOLO26 Add-On via MATLAB’s **Add-On Manager** before installing V2 to avoid path shadowing.

---

## 6. Download, Documentation & Benchmarks

- **GitHub Repository (EN & TR Docs + Reports):** [dogukankilinc/YOLO26-MATLAB-Studio](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio)
- **Direct v2.0.0 Installer (`.mlappinstall` — `96.5 MB`):** [releases/tag/v2.0.0](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)
- **English Home:** [README.md](../README.md) · **Türkçe Ana Sayfa:** [README_TR.md](../README_TR.md)
- **User Manual (EN):** [USER_MANUAL.md](USER_MANUAL.md) · **Kullanım Kılavuzu (TR):** [KULLANIM_KILAVUZU.md](KULLANIM_KILAVUZU.md)
- **Full AGX Orin FPS Report:** [AGX_Orin_YOLO26_Full_FPS_Report.md](reports/AGX_Orin_YOLO26_Full_FPS_Report.md) · [Interactive HTML Report](reports/AGX_Orin_YOLO26_Full_FPS_Report.html)
- **Türkçe Makale:** [MAKALE_TR.md](MAKALE_TR.md)

Feedback, benchmark results on other Jetson boards, and feature requests are always welcome!

---

<div align="center">

**Doğukan M. KILINÇ** — [LinkedIn](https://www.linkedin.com/in/dgkilinc/)

*#MATLAB #Simulink #GPUCoder #YOLO26 #NVIDIAJetson #AGXOrin #TensorRT #cuDNN #ComputerVision #OCR #SceneTextRecognition #EdgeAI #EmbeddedAI #DeepLearning #AIoT*

</div>
