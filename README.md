<div align="center">

🌐 **Language / Dil:** **🇬🇧 English** | [🇹🇷 Türkçe (README_TR.md)](README_TR.md) · [📝 Türkçe Detaylı Makale](docs/MAKALE_TR.md)

<br>

<img src="docs/app_icon.png" width="136" height="136" alt="YOLO26 Deployment Studio V2 Logo">

# YOLO26 Deployment Studio V2

**From YOLO26 weights to GPU code for Object Detection & two-stage Scene Text OCR — on your PC, NVIDIA Jetson, or NVIDIA DRIVE in one MATLAB app.**

![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-e16737)
![GPU Coder](https://img.shields.io/badge/GPU%20Coder-TensorRT%20%7C%20cuDNN-76b900)
![Tasks](https://img.shields.io/badge/Tasks-Object%20Detection%20%7C%20Scene%20Text%20OCR-2563eb)
![Targets](https://img.shields.io/badge/Targets-Windows%20%7C%20Jetson%20%7C%20DRIVE-0078d4)
![Version](https://img.shields.io/badge/Version-v2.0.0-brightgreen)
![License](https://img.shields.io/badge/License-MIT-green.svg)

📝 **[Article (EN)](docs/ARTICLE_EN.md)** · 📝 **[Makale (TR)](docs/MAKALE_TR.md)** · 📖 **[User Manual (EN)](docs/USER_MANUAL.md)** · 📖 **[Kullanım Kılavuzu (TR)](docs/KULLANIM_KILAVUZU.md)** · 📊 **[AGX Orin FPS Report](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md)** · ⬇️ **[Download V2 (Releases)](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases)**

</div>

![YOLO26 Deployment Studio V2 Main Interface](docs/screenshots/v2/ui_studio_overview.png)

---

## What's New in V2.0

- **Dual-Task Studio Selector:** Switch seamlessly in the left sidebar between **Object Detection** (`YOLO26n–x`, COCO 80 classes @ `640×640`) and **Scene Text OCR** (`YOLO26n–x-Text` OBB @ `640 / 960 / 1280 / 1920`).
- **Two-Stage Scene Text OCR (Latin & Turkish):** Combines rotated oriented bounding-box detection (`YOLO26-Text OBB`) with a 3-part **`PP-OCRv5`** recognizer (838 characters including native Turkish `ğ ü ş ı ö ç İ`, custom CUDA SVTR kernel). Supports `ONNX Full OCR`, `ONNX Det Only`, `PT2 Full OCR`, and `PT2 Det Only`.
- **ONNX-First Performance (`3.4× – 10.2×` Faster):** Default ONNX workflow delivers up to **33.90 FPS** Object Detection, **24.82 FPS** Full 2-Stage OCR, and **54.56 FPS** Standalone Text Detection on **NVIDIA Jetson AGX Orin** — **131 / 132** live Simulink terminal benchmark cells verified (`87/87` ONNX `100%`).
- **Compact Starter Installer (`96.5 MB` vs. `382 MB` v1):** `YOLO26 Deployment Studio V2.mlappinstall` locks all 17 core UI/orchestration modules into MATLAB P-code (`.p`), bundles **14 Nano starter models** (`ObjDet` + `Text OCR 640/960/1280/1920 ONNX` + `640 PT2` + `PP-OCRv5`) for immediate offline use, and downloads/exports larger `s / m / l / x` variants on demand.
- **Space-Safe Add-On Execution & Custom V2 Branding:** Automatically compiles inside a writable, space-free build directory (`tempdir\YOLO26_Studio_V2_Work`) when installed under `MATLAB Add-Ons`, safely quotes Windows `cmd.exe` Python invocations, prevents stale Simulink cache collisions, and ships with a custom V2 app icon.

---

## What is YOLO26 Deployment Studio?

A guided MATLAB app that takes **Ultralytics YOLO26** Object Detection and **Scene Text OCR** models and turns them into production **GPU code** with MATLAB GPU Coder — for your **Windows PC**, an **NVIDIA Jetson** board, or an **NVIDIA DRIVE** platform — without writing deployment boilerplate.

| You want to… | The app gives you… |
|---|---|
| **Detect COCO objects (80 classes)** | `YOLO26n / s / m / l / x @ 640×640` with both `ONNX` and `PT2` GPU Coder workflows. |
| **Read rotated & Turkish scene text** | Two-stage **`YOLO26-Text OBB` + `PP-OCRv5`** (838 Latin/Turkish chars) at `640 / 960 / 1280 / 1920`, in Full OCR or Det-Only mode, plus the standalone `YOLO26OCR` MATLAB API. |
| **Run on NVIDIA Jetson** (robot, drone, smart camera) | SSH connection, cross-compiled CUDA/C++ (`EXE` / `DLL` / `LIB`), and ready-to-deploy **Jetson Simulink models** with `CLOCK_MONOTONIC` FPS telemetry. |
| **Target NVIDIA DRIVE** (autonomous-vehicle compute) | A Simulink model configured for the **NVIDIA DRIVE** hardware board from the same dialog. |
| **Speed up inference on your PC** | **TensorRT** or **cuDNN** `MEX` callable from MATLAB, with automatic FPS / latency testing. |
| **Embed models in external software** | **`EXE / DLL / LIB`** builds with generated C++ sources for C++, C#, Python, and more. |
| **Compare engines and precisions** | One-click `TensorRT` ↔ `cuDNN`, `FP32` ↔ `FP16`, `C++` ↔ `C` with automatic compatibility checks. |
| **Test & learn immediately** | Real-time webcam / built-in simulation mode, one-click GPU Coder reports, and *Basic* / *Professional* **`?`** help panels on every setting. |

---

## Visual Tour

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/v2/ui_realtime_objdet.png" width="100%" alt="Real-Time Object Detection Tab">
      <br>
      <sub><b>Real-Time Object Detection</b> — <code>YOLO26n</code> ONNX (COCO 80-class, 12 detections on <code>street1.jpg</code>)</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/v2/ui_realtime_ocr.png" width="100%" alt="Real-Time 2-Stage Scene Text OCR Tab">
      <br>
      <sub><b>Real-Time 2-Stage Scene Text OCR</b> — <code>YOLO26n-Text</code> OBB + <code>PP-OCRv5</code> with live text readout</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/v2/demo_ocr_turkish_and_obb.png" width="100%" alt="Rotated OBB and Native Turkish Diacritics OCR Demo">
  <br>
  <em>Real two-stage OCR outputs demonstrating multi-orientation rotated bounding boxes (OBB) and native Turkish diacritics (<code>ğ ü ş ı ö ç İ</code>, 838-character Latin dictionary).</em>
</p>

### Auto-Generated Jetson Simulink Pipelines

<p align="center">
  <img src="docs/screenshots/v2/simulink_jetson_pipelines.png" width="100%" alt="Auto-Generated NVIDIA Jetson Simulink Pipelines">
  <br>
  <em>One-click Embedded Coder + GPU Coder Simulink models (<code>YOLO26_Jetson_Auto</code> and <code>YOLO26_OCR_Jetson_Auto</code>) with V4L2 camera capture, TensorRT/cuDNN inference, SDL display, and <code>CLOCK_MONOTONIC</code> telemetry.</em>
</p>

| Host Windows build | NVIDIA Jetson connected | Jetson / DRIVE board family |
|---|---|---|
| ![Build](docs/screenshots/14_build_done.png) | ![Jetson](docs/screenshots/26_jetson_connected.png) | ![Board family](docs/screenshots/32_soc_family_list.png) |

---

## Verified AGX Orin Simulink Benchmarks

![NVIDIA Jetson AGX Orin Simulink Compute FPS Benchmarks](docs/screenshots/v2/benchmark_agx_orin_fps.png)

**Hardware & Protocol:** NVIDIA Jetson AGX Orin Developer Kit (`MAXN`, SM `8.7`, CUDA `11.4`, cuDNN `8.6`, TensorRT `8.5`, OpenCV `4.5.4`), MATLAB **R2026a Update 4**, live `/dev/video0` USB camera (`640×480 @ 30 FPS`), `SDL_VIDEODRIVER=dummy`, `CLOCK_MONOTONIC` terminal telemetry (steady-state median, warmup frame excluded).

- **Full Matrix:** **`131 / 132` OK (`99.2%`)** (`87 / 87` ONNX **`100%`**, `44 / 45` PT2 `97.8%`; single documented R2026a PT2 `YOLO26x-Text @ 1920 Det Only` `.cu` codegen limit)
- **QA & Hardening:** Host PC QA **`28 / 28` PASS** · AGX Orin Gatekeeper **`8 / 8` PASS** · Post-Release Hardening Gates `1–6.11` PASS

### Best FPS Summary (AGX Orin Compute FPS)

| Task | Best **ONNX** Config | Best **PT2** Config | ONNX / PT2 Speedup |
|---|---|---|---:|
| **Object Detection (`640`)** | **`33.90 FPS`** (`29.50 ms`) — `YOLO26n` TRT FP32 *(cuDNN: `31.10 FPS`, init `3.7 s`)* | **`7.78 FPS`** (`128.50 ms`) — `YOLO26n` TRT FP16 | **`3.56× – 10.23×`** |
| **Full Scene Text OCR (2-Stage)** | **`24.82 FPS`** (`40.29 ms`; live `18.94 FPS`) — `YOLO26n-Text @ 640` TRT FP16 | **`7.10 FPS`** (`140.86 ms`; live `6.59 FPS`) — `YOLO26n-Text @ 640` TRT FP16 | **`3.41× – 7.25×`** |
| **Standalone Text Detection** | **`54.56 FPS`** (`18.33 ms`; live `29.99 FPS` on cuDNN) — `YOLO26n-Text @ 640` TRT FP16 | **`10.68 FPS`** (`93.66 ms`) — `YOLO26n-Text @ 640` cuDNN FP32 | **`5.11× – 6.56×`** |

### Full OCR Resolution Scaling (`640 / 960 / 1280 / 1920` Compute FPS)

| Model | `ONNX TRT FP16` | `ONNX TRT FP32` | `ONNX cuDNN FP32` | `PT2 cuDNN FP32` |
|---|---:|---:|---:|---:|
| **`YOLO26n-Text`** | **24.82** / 20.14 / 14.52 / **8.80** | 24.62 / **20.42** / **14.84** / 8.45 | 19.62 / 17.44 / 13.10 / 7.50 | 5.60 / 4.37 / 3.20 / 1.56 |
| **`YOLO26s-Text`** | 23.42 / **17.19** / **11.63** / **6.45** | **23.55** / 16.24 / 11.27 / 5.99 | 20.66 / 14.67 / 10.32 / 5.39 | 4.20 / 2.88 / 1.89 / 1.20 |
| **`YOLO26m-Text`** | **19.34** / **12.14** / **7.95** / **4.09** | 18.43 / 11.28 / 7.20 / 3.72 | 15.65 / 9.86 / 6.36 / 2.96 | 2.73 / 1.59 / 0.99 / 0.66 |
| **`YOLO26l-Text`** | **17.24** / **10.55** / **6.94** / **3.48** | 16.12 / 9.76 / 6.09 / 3.13 | 14.18 / 8.57 / 5.47 / 2.57 | 2.41 / 1.39 / 0.87 / 0.43 |
| **`YOLO26x-Text`** | **13.77** / **7.57** / **4.89** / **2.50** | 11.96 / 6.63 / 4.18 / 2.07 | 10.31 / 5.65 / 3.40 / 1.59 | 1.47 / 0.85 / 0.52 / 0.29 |

*Full report, cold-start init timings, raw CSV datasets, and interactive HTML viewer:* [`docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md`](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md) · [`AGX_Orin_YOLO26_Full_FPS_Report.html`](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.html)

*Host PC reference (RTX 4050 Laptop GPU · YOLO26n · TensorRT FP32 · MEX):* **25.2 FPS · 39.6 ms** per inference.

---

## What's in this repository

> This is the **public distribution & documentation repository**. Core application source code is source-protected (`.p` P-code) inside the `.mlappinstall` package on the Releases page.

| File / Folder | Purpose |
|---|---|
| `README.md` | English overview, visual tour, benchmarks, and quick start (this page). |
| `README_TR.md` | Turkish overview, visual tour, benchmarks, and quick start. |
| `docs/ARTICLE_EN.md` | Illustrated V2 technical article (English). |
| `docs/MAKALE_TR.md` | Illustrated V2 technical article (Turkish). |
| `install_requirements.m` | One-click environment setup and V2 app installer (auto-detects `.mlappinstall` with spaces or dots). |
| `docs/USER_MANUAL.md` | Complete illustrated user manual (English, Parts I–VIII incl. V2 OCR & benchmarks). |
| `docs/KULLANIM_KILAVUZU.md` | Complete illustrated user manual (Turkish, Bölüm I–VIII incl. V2 OCR & benchmarks). |
| `docs/reports/` | Verified AGX Orin Simulink FPS report (MD + interactive HTML) and raw CSV datasets. |
| **Releases → `v2.0.0` (Latest)** | **`YOLO26.Deployment.Studio.V2.mlappinstall`** (`96.5 MB`, P-code protected, 14 Nano starter models bundled). |
| **Releases → `v1.0.0` (Archive)** | `YOLO26.Deployment.Studio.mlappinstall` (`382.2 MB`, original COCO Object Detection v1). |

---

## Requirements

### Host PC

| Item | Requirement |
|---|---|
| Operating system | Windows 10 / 11, 64-bit |
| GPU | NVIDIA GPU with CUDA support (compute capability ≥ 6.0; Tensor Cores ≥ 7.0 recommended for FP16) |
| Driver | NVIDIA driver supporting the CUDA version of MATLAB R2026a |
| MATLAB | **R2026a** (tested with R2026a Update 4) |
| C/C++ compiler | **Microsoft Visual C++ 2019 / 2022** (required by GPU Coder; MinGW is not supported) |
| Python *(only for exporting `s/m/l/x` models)* | **Python 3.9 – 3.13** (3.11 recommended) with `torch`, `torchvision`, `ultralytics`, `onnx>=1.12.0,<2.0.0`, `scipy`, `numpy` — installed automatically by `install_requirements.m` |

### MathWorks products

| Product | Needed for |
|---|---|
| Deep Learning Toolbox, MATLAB Coder, GPU Coder, Parallel Computing Toolbox, Computer Vision Toolbox, Image Processing Toolbox | **Always** |
| GPU Coder Interface for Deep Learning | **Always** (TensorRT / cuDNN) |
| Deep Learning Toolbox Converter for ONNX Model Format | ONNX workflow (Object Detection & Text OCR) |
| MATLAB Coder Support Package for PyTorch and LiteRT Models *(+ run `coder.torchSetup` once)* | PT2 workflow *(Torch-MLIR runtime required for `loadPyTorchExportedProgram`; `Converter for PyTorch Model Format` is optional/legacy)* |
| MATLAB Coder Interface for Deep Learning | Recommended (host Simulink ONNX S-function compilation) |
| MATLAB Support Package for USB Webcams | Camera tests (otherwise simulation mode only) |
| Simulink, Simulink Coder | Simulink models |
| Embedded Coder, MATLAB Coder Support Package for NVIDIA Jetson and NVIDIA DRIVE Platforms | **Jetson / DRIVE** targets |

### NVIDIA Jetson / DRIVE board *(only for embedded targets)*

| Item | Requirement |
|---|---|
| Board | NVIDIA Jetson (tested: **Jetson AGX Orin**) or NVIDIA DRIVE AGX |
| Software | JetPack / DRIVE OS supported by MATLAB R2026a, with CUDA, cuDNN and TensorRT |
| Simulink model | `sudo apt install libsdl1.2-dev libopencv-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev pkg-config v4l-utils`, USB/CSI camera on `/dev/video0` *(set `SDL_VIDEODRIVER=dummy` when running headless over SSH without an active X11 desktop)* |
| Environment | CUDA on `PATH` / `LD_LIBRARY_PATH` for **non-interactive** SSH shells (place exports above the interactive guard in `~/.bashrc`, or in `~/.profile` / `/etc/environment`) |
| Network | Board and PC on the same network, SSH enabled (IP address, username, password) |

---

## Installation

> [!IMPORTANT]
> **Upgrading from v1.0?** Uninstall any older v1.0 YOLO26 Add-On (`YOLO26 GPU Coder Deployment Studio`, `YOLO26 GPU Coder Studio`, or `YOLO26 GPU Studio TR`) via MATLAB's **Add-On Manager** before installing V2 to avoid path shadowing.

1. **Download** `YOLO26.Deployment.Studio.V2.mlappinstall` (`96.5 MB`) from **[Releases → v2.0.0](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)** and `install_requirements.m` from this repository.
2. Put **both files in the same folder**.
3. **Run** `install_requirements.m` in MATLAB (open it and click **Run**). It automates seven checks:

   | Step | What it does |
   |---|---|
   | 1 | Checks the MATLAB release (tested: R2026a). |
   | 2 | Checks all required toolboxes and support packages; opens **Add-On Explorer** for missing items. |
   | 3 | Checks Microsoft Visual C++; configures it for MEX or offers Visual Studio 2022 Build Tools. |
   | 4 | Checks the NVIDIA GPU and driver; installs GPU Coder's **TensorRT** library if missing. |
   | 5 | Finds Python 3.9–3.13; installs Python 3.11.9 for the current user if missing (no admin rights needed). |
   | 6 | Installs required Python packages (`torch`, `torchvision`, `ultralytics`, `onnx`, `scipy`, `numpy`). |
   | 7 | Detects and installs **YOLO26 Deployment Studio V2** (works with both space- and dot-separated `.mlappinstall` filenames). |

   > [!NOTE]
   > Want a read-only status report? Run `install_requirements("CheckOnly")` — nothing is downloaded or modified.

4. **Restart MATLAB** if prompted (e.g. after compiler installation).
5. **Launch** from **APPS → YOLO26 Deployment Studio V2**.

> [!TIP]
> The installer already bundles **14 Nano starter models** (`YOLO26n` ObjDet + `YOLO26n-Text` @ `640/960/1280/1920` ONNX + `640` PT2 + `PP-OCRv5`). Larger `s / m / l / x` variants download and convert automatically on demand. Inside the app, **⚙ System Scan** re-checks your environment anytime.

---

## Quick Start

| Goal | Steps |
|---|---|
| **Object Detection MEX (PC)** | Task **Object Detection** → **ONNX Workflow** → **ONNX** → **Validate Model** → *Host Windows*, *MEX*, *TensorRT*, *FP32* → **Start Build** → **Real-time Test → MEX Test** |
| **Scene Text OCR MEX (PC)** | Task **Text OCR** → **ONNX Full OCR**, `640×640` (or up to `1920×1920`) → **ONNX** → **Validate Model** → *Host Windows*, *MEX*, *TensorRT*, *FP16* → **Start Build** → **Real-time Test** |
| **Jetson Executable (ObjDet or OCR)** | Load + validate → *NVIDIA Jetson* (enter IP / user / password) → *EXE*, *TensorRT*, *FP16* (or *cuDNN FP32* for ~3–5 s fast boot) → **Start Build** |
| **Jetson / DRIVE Simulink Model** | Connected Jetson → **Generate Jetson Simulink** → library, precision, **SoC / Board Family** (*Generic*, *Xavier*, or *Drive*) → **Generate** |
| **Desktop Simulink Model** | Validate → **Generate Simulink Model** |

### Standalone `YOLO26OCR` MATLAB API

```matlab
ocr = YOLO26OCR(Backend="auto", DetectorInputSize=640);
res = ocr.recognize(imread("sample_image.png"));
disp(res.FullText);
ocr.visualize(imread("sample_image.png"), res);
```

Every screen and workflow is explained step by step in the **[User Manual (EN)](docs/USER_MANUAL.md)** and **[Kullanım Kılavuzu (TR)](docs/KULLANIM_KILAVUZU.md)**.

---

## Known Limitations

- The ONNX workflow simplifies the attention branch of PSA blocks for GPU Coder compatibility; accuracy may differ slightly from the original Ultralytics model.
- Object Detection uses fixed `640×640×3` input (batch 1); Scene Text OCR supports `640`, `960`, `1280`, and `1920` square inputs (batch 1) with PP-OCRv5 recognizer fixed at `[48, 320, 3, 8]`.
- In MATLAB R2026a, the PT2 standalone cell `YOLO26x-Text @ 1920 Det Only` hits a `.cu` codegen limit (`~11.6M` lines); use **ONNX** (recommended, `3.4×–10.2×` faster) or Full OCR `PT2` / lower resolution.
- TensorRT engines are bound to the GPU architecture they are compiled on; first-run engine warmup takes longer than subsequent launches (use `cuDNN FP32` for instant startup during prototyping).
- *Start Build* cross-compiles for NVIDIA Jetson (Orin SM `8.7`); NVIDIA DRIVE is targeted through the generated Simulink model.

## License & Disclaimers

This project documentation and setup utility are licensed under the [MIT License](LICENSE).  
MATLAB® and Simulink® are registered trademarks of The MathWorks, Inc. YOLO is a trademark of Ultralytics Inc. NVIDIA®, CUDA®, TensorRT™, and Jetson™ are trademarks of NVIDIA Corporation. This is an independent community development tool.

---

<div align="center">

**Doğukan M. KILINÇ** — [LinkedIn](https://www.linkedin.com/in/dgkilinc/)

</div>
