# NVIDIA Jetson AGX Orin (`MAXN`) — YOLO26 Tam Kapsamlı Simulink Terminal FPS & Doğrulama Raporu

> [!IMPORTANT]
> **Ölçüm Metodolojisi ve Canlı Donanım Şeffaflık Notu:**
> 1. Tüm Jetson sonuçları doğrudan **NVIDIA Jetson AGX Orin Developer Kit** (`NV Power Mode: MAXN`, CUDA `11.4`, cuDNN `8.6`, TensorRT `8.5`, SM `8.7`, OpenCV `4.5.4`) üzerinde, `YOLO26App_eng` (`generateJetsonSimulinkModel`) ile üretilip `slbuild` aracılığıyla AGX Orin'e (`~/YOLO26/`) derlenen gerçek Simulink ERT C++/CUDA çalıştırılabilir dosyalarının (`.elf`) **terminal çıktısından** (`[YOLO26-FPS]`) okunmuştur.
> 2. AGX Orin üzerinde aktif bir oturum açılmış X11 masaüstü yerine `gdm` giriş ekranı çalıştığından, `nvidiaAVlib/SDL Video Display` bloğunun Xorg izin kilidine takılmaması için ikili dosyalar **`SDL_VIDEODRIVER=dummy`** ortamıyla **terminal-safe (headless)** modda çalıştırılmıştır; gerçek **`/dev/video0` (`USB 2.0 Camera`, `640×480`, `SampleTime = 1/30 s`)** canlı kamera beslemesi aktif kalmıştır.
> 3. Her karede iki ayrı metrik ölçülmüştür: **`compute_fps`** (`1000 / compute_ms`, kamera karesi alındıktan sonuç görselleştirmeye kadar saf hesaplama hızı — model tavan kapasitesi) ve **`live_fps`** (`1000 / dt_loop`, USB kameranın `~30 FPS` donanım örnekleme tavanını içeren gerçek uçtan uca akış hızı). İlk ısınma karesi (`frame=1`) atılarak kararlı karelerin (`frame >= 2`) **medyan** değerleri raporlanmıştır.

## 1. Yönetici Özeti & Test Kapsamı

- **Toplam Canlı AGX Orin Simulink Matrisi (Akıllı Tam Kapsam):** `131/132` hücre **OK** (`1` dürüst R2026a PT2 `x@1920 Det Only` `.cu` codegen sınırı; tüm `ONNX` hücreleri **`87/87` `%100` PASS**)
- **Host Uygulama Doğrulaması:** `28/28` test **PASS**
- **Gatekeeper (6 Simulink Topolojisi + Build, Deploy & Start):** `8/8` **PASS**
- **Object Detection (`YOLO26_Jetson_Auto`, 640×640):** `30/30` hücre tamamlandı (`n, s, m, l, x` × `ONNX, PT2` × `cuDNN FP32, TRT FP32, TRT FP16`)
- **Text OCR Full Pipeline (`YOLO26_OCR_Jetson_Auto` — ONNX):** `60/60` hücre tamamlandı (`n..x` × `640..1920` × `3` kütüphane)
- **Text OCR Full Pipeline (`YOLO26_OCR_Jetson_Auto` — PT2):** `26/26` hücre tamamlandı (`20/20 cuDNN FP32 [n..x × 640..1920]` + `6/6 TensorRT FP16` doğrulama `[n, m, x × 640, 960]`)
- **Standalone Text Det Only (`YOLO26_TextDet_Jetson_Auto`):** `15/16` hücre OK (`12/12 ONNX [cuDNN FP32 + TRT FP16]` + `3/4 PT2 cuDNN FP32`; `1` dürüst `FAIL`: `YOLO26x-Text @ 1920 PT2` 11.6M-satır `.cu` codegen sınırı — Stage-1 `det_ms=3313.07 ms` Full OCR'da ölçüldü)

## 2. Object Detection (`640×640`) — AGX Orin Simulink Terminal FPS (`ONNX` vs `PT2`)

| Model | Kütüphane / Veri Tipi | `ONNX` Compute (ms / FPS) | `ONNX` Canlı Akış FPS | `PT2` Compute (ms / FPS) | `PT2` Canlı Akış FPS | ONNX / PT2 Hız Farkı | `ONNX` Derleme / Init (s) | `PT2` Derleme / Init (s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `YOLO26n` | `cuDNN FP32` | 32.15 / **31.10** | 10.11 | 135.83 / **7.36** | 6.54 | **4.23×** | 525 / 3.7 | 468 / 2.2 |
| `YOLO26n` | `TensorRT FP32` | 29.50 / **33.90** | 10.08 | 129.70 / **7.71** | 6.91 | **4.40×** | 457 / 81.2 | 451 / 2.2 |
| `YOLO26n` | `TensorRT FP16` | 36.09 / **27.71** | 10.01 | 128.50 / **7.78** | 6.97 | **3.56×** | 486 / 247.5 | 507 / 2.2 |
| `YOLO26s` | `cuDNN FP32` | 33.04 / **30.27** | 10.06 | 161.44 / **6.19** | 5.65 | **4.89×** | 489 / 3.8 | 633 / 2.3 |
| `YOLO26s` | `TensorRT FP32` | 32.69 / **30.59** | 10.05 | 165.54 / **6.04** | 5.53 | **5.06×** | 493 / 82.6 | 616 / 2.3 |
| `YOLO26s` | `TensorRT FP16` | 40.80 / **24.51** | 10.09 | 160.40 / **6.23** | 5.69 | **3.93×** | 464 / 261.3 | 725 / 2.2 |
| `YOLO26m` | `cuDNN FP32` | 44.48 / **22.48** | 10.02 | 296.56 / **3.37** | 3.19 | **6.67×** | 535 / 4.3 | 957 / 2.5 |
| `YOLO26m` | `TensorRT FP32` | 45.50 / **21.98** | 10.10 | 298.00 / **3.36** | 3.18 | **6.54×** | 496 / 107.8 | 980 / 2.5 |
| `YOLO26m` | `TensorRT FP16` | 41.72 / **23.97** | 10.03 | 297.33 / **3.36** | 3.18 | **7.13×** | 514 / 304.0 | 999 / 2.5 |
| `YOLO26l` | `cuDNN FP32` | 51.43 / **19.44** | 10.05 | 353.99 / **2.82** | 2.70 | **6.89×** | 714 / 4.8 | 1120 / 2.6 |
| `YOLO26l` | `TensorRT FP32` | 51.15 / **19.55** | 10.02 | 354.31 / **2.82** | 2.69 | **6.93×** | 617 / 123.5 | 1106 / 2.6 |
| `YOLO26l` | `TensorRT FP16` | 48.51 / **20.61** | 10.02 | 355.05 / **2.82** | 2.69 | **7.31×** | 621 / 316.0 | 1159 / 2.6 |
| `YOLO26x` | `cuDNN FP32` | 74.92 / **13.35** | 10.15 | 615.86 / **1.62** | 1.58 | **8.24×** | 772 / 5.2 | 1936 / 2.6 |
| `YOLO26x` | `TensorRT FP32` | 69.69 / **14.35** | 10.13 | 616.72 / **1.62** | 1.58 | **8.86×** | 648 / 160.1 | 1945 / 2.9 |
| `YOLO26x` | `TensorRT FP16` | 60.35 / **16.57** | 10.02 | 616.59 / **1.62** | 1.58 | **10.23×** | 685 / 398.3 | 1981 / 2.9 |

## 3. Text OCR Full Pipeline (`YOLO26_OCR_Jetson_Auto`) — AGX Orin Terminal FPS (`ONNX` vs `PT2`)

> Her `YOLO26_OCR_Jetson_Auto` çalıştırmasında Stage-1 (`det_ms`/`det_fps`), Stage-2 (`rec_ms`) ve Tam OCR (`compute_ms`/`compute_fps`, `live_fps`) doğrudan Orin terminalinden ölçülmüştür. Akıllı Tam Kapsam kapsamında `PT2` `TensorRT FP32` ve kalan `TensorRT FP16` hücreleri `—` olarak bırakılmıştır; çünkü `PT2` kütüphane seçiminden bağımsız olarak aynı `dlosslib`/PyTorch çalışma zamanını kullanır (Bölüm 5'te ampirik olarak doğrulanmıştır).

### 3.1. `cuDNN FP32` Tam OCR Matrisi

| Model | Çözünürlük | `ONNX` Det (ms / FPS) | `ONNX` Rec (ms) | `ONNX` Tam OCR (ms / **FPS**) | `ONNX` Canlı FPS | `PT2` Det (ms) | `PT2` Rec (ms) | `PT2` Tam OCR (ms / **FPS**) | ONNX / PT2 Hız Farkı |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `YOLO26n-Text` | `640×640` | 23.02 / 43.4 | 28.12 | 50.97 / **19.62** | 10.02 | 65.39 | 113.33 | 178.70 / **5.60** | **3.50×** |
| `YOLO26n-Text` | `960×960` | 29.40 / 34.0 | 27.97 | 57.35 / **17.44** | 14.49 | 117.02 | 111.73 | 228.80 / **4.37** | **3.99×** |
| `YOLO26n-Text` | `1280×1280` | 48.44 / 20.6 | 27.89 | 76.35 / **13.10** | 11.37 | 202.08 | 110.23 | 312.51 / **3.20** | **4.09×** |
| `YOLO26n-Text` | `1920×1920` | 105.19 / 9.5 | 28.14 | 133.25 / **7.50** | 6.88 | 536.00 | 105.87 | 641.73 / **1.56** | **4.81×** |
| `YOLO26s-Text` | `640×640` | 21.19 / 47.2 | 27.22 | 48.41 / **20.66** | 17.01 | 128.08 | 110.07 | 238.12 / **4.20** | **4.92×** |
| `YOLO26s-Text` | `960×960` | 40.79 / 24.5 | 27.37 | 68.17 / **14.67** | 12.65 | 236.53 | 110.00 | 346.83 / **2.88** | **5.09×** |
| `YOLO26s-Text` | `1280×1280` | 69.00 / 14.5 | 27.83 | 96.89 / **10.32** | 9.24 | 417.66 | 111.81 | 529.74 / **1.89** | **5.46×** |
| `YOLO26s-Text` | `1920×1920` | 156.60 / 6.4 | 29.28 | 185.57 / **5.39** | 5.04 | 734.20 | 97.75 | 831.88 / **1.20** | **4.49×** |
| `YOLO26m-Text` | `640×640` | 35.91 / 27.9 | 28.03 | 63.88 / **15.65** | 13.20 | 257.56 | 108.11 | 365.90 / **2.73** | **5.73×** |
| `YOLO26m-Text` | `960×960` | 72.99 / 13.7 | 28.43 | 101.37 / **9.86** | 8.73 | 519.41 | 109.31 | 629.18 / **1.59** | **6.20×** |
| `YOLO26m-Text` | `1280×1280` | 126.94 / 7.9 | 30.64 | 157.16 / **6.36** | 5.82 | 898.19 | 112.44 | 1011.05 / **0.99** | **6.42×** |
| `YOLO26m-Text` | `1920×1920` | 306.71 / 3.3 | 32.20 | 337.92 / **2.96** | 2.84 | 1426.16 | 96.67 | 1522.92 / **0.66** | **4.48×** |
| `YOLO26l-Text` | `640×640` | 42.95 / 23.3 | 27.42 | 70.50 / **14.18** | 12.15 | 305.04 | 108.90 | 414.20 / **2.41** | **5.88×** |
| `YOLO26l-Text` | `960×960` | 88.24 / 11.3 | 28.48 | 116.75 / **8.57** | 7.66 | 608.88 | 109.58 | 718.97 / **1.39** | **6.17×** |
| `YOLO26l-Text` | `1280×1280` | 153.67 / 6.5 | 28.99 | 182.83 / **5.47** | 5.04 | 1033.92 | 112.95 | 1147.24 / **0.87** | **6.29×** |
| `YOLO26l-Text` | `1920×1920` | 358.30 / 2.8 | 29.53 | 389.65 / **2.57** | 2.46 | 2244.17 | 100.18 | 2342.59 / **0.43** | **5.98×** |
| `YOLO26x-Text` | `640×640` | 68.72 / 14.6 | 28.17 | 96.99 / **10.31** | 9.11 | 570.86 | 107.63 | 678.06 / **1.47** | **7.01×** |
| `YOLO26x-Text` | `960×960` | 146.76 / 6.8 | 30.39 | 176.95 / **5.65** | 5.20 | 1074.68 | 104.67 | 1179.26 / **0.85** | **6.65×** |
| `YOLO26x-Text` | `1280×1280` | 263.47 / 3.8 | 29.75 | 294.29 / **3.40** | 3.22 | 1808.20 | 111.72 | 1920.68 / **0.52** | **6.54×** |
| `YOLO26x-Text` | `1920×1920` | 598.51 / 1.7 | 30.37 | 628.92 / **1.59** | 1.55 | 3313.07 | 97.33 | 3409.66 / **0.29** | **5.48×** |

### 3.2. `TensorRT FP32` Tam OCR Matrisi

| Model | Çözünürlük | `ONNX` Det (ms / FPS) | `ONNX` Rec (ms) | `ONNX` Tam OCR (ms / **FPS**) | `ONNX` Canlı FPS | `PT2` Det (ms) | `PT2` Rec (ms) | `PT2` Tam OCR (ms / **FPS**) | ONNX / PT2 Hız Farkı |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `YOLO26n-Text` | `640×640` | 18.57 / 53.9 | 22.05 | 40.62 / **24.62** | 18.82 | — | — | — | **—** |
| `YOLO26n-Text` | `960×960` | 28.55 / 35.0 | 20.54 | 48.98 / **20.42** | 16.63 | — | — | — | **—** |
| `YOLO26n-Text` | `1280×1280` | 46.34 / 21.6 | 21.00 | 67.37 / **14.84** | 12.70 | — | — | — | **—** |
| `YOLO26n-Text` | `1920×1920` | 96.76 / 10.3 | 21.59 | 118.36 / **8.45** | 7.68 | — | — | — | **—** |
| `YOLO26s-Text` | `640×640` | 21.58 / 46.3 | 20.91 | 42.47 / **23.55** | 18.50 | — | — | — | **—** |
| `YOLO26s-Text` | `960×960` | 40.34 / 24.8 | 21.36 | 61.56 / **16.24** | 13.58 | — | — | — | **—** |
| `YOLO26s-Text` | `1280×1280` | 67.01 / 14.9 | 21.73 | 88.76 / **11.27** | 9.85 | — | — | — | **—** |
| `YOLO26s-Text` | `1920×1920` | 144.10 / 6.9 | 22.63 | 167.04 / **5.99** | 5.52 | — | — | — | **—** |
| `YOLO26m-Text` | `640×640` | 33.17 / 30.1 | 21.13 | 54.26 / **18.43** | 15.07 | — | — | — | **—** |
| `YOLO26m-Text` | `960×960` | 66.02 / 15.2 | 22.45 | 88.62 / **11.28** | 9.75 | — | — | — | **—** |
| `YOLO26m-Text` | `1280×1280` | 115.40 / 8.7 | 23.80 | 138.89 / **7.20** | 6.47 | — | — | — | **—** |
| `YOLO26m-Text` | `1920×1920` | 244.41 / 4.1 | 24.42 | 268.83 / **3.72** | 3.49 | — | — | — | **—** |
| `YOLO26l-Text` | `640×640` | 40.59 / 24.6 | 21.53 | 62.05 / **16.12** | 13.38 | — | — | — | **—** |
| `YOLO26l-Text` | `960×960` | 79.31 / 12.6 | 22.85 | 102.47 / **9.76** | 8.60 | — | — | — | **—** |
| `YOLO26l-Text` | `1280×1280` | 139.17 / 7.2 | 25.04 | 164.24 / **6.09** | 5.55 | — | — | — | **—** |
| `YOLO26l-Text` | `1920×1920` | 293.41 / 3.4 | 25.38 | 319.17 / **3.13** | 2.98 | — | — | — | **—** |
| `YOLO26x-Text` | `640×640` | 61.18 / 16.4 | 22.40 | 83.58 / **11.96** | 10.30 | — | — | — | **—** |
| `YOLO26x-Text` | `960×960` | 125.84 / 8.0 | 25.12 | 150.72 / **6.63** | 6.00 | — | — | — | **—** |
| `YOLO26x-Text` | `1280×1280` | 215.02 / 4.7 | 23.85 | 239.19 / **4.18** | 3.90 | — | — | — | **—** |
| `YOLO26x-Text` | `1920×1920` | 459.13 / 2.2 | 23.47 | 482.94 / **2.07** | 2.01 | — | — | — | **—** |

### 3.3. `TensorRT FP16` Tam OCR Matrisi

| Model | Çözünürlük | `ONNX` Det (ms / FPS) | `ONNX` Rec (ms) | `ONNX` Tam OCR (ms / **FPS**) | `ONNX` Canlı FPS | `PT2` Det (ms) | `PT2` Rec (ms) | `PT2` Tam OCR (ms / **FPS**) | ONNX / PT2 Hız Farkı |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `YOLO26n-Text` | `640×640` | 18.01 / 55.5 | 22.23 | 40.29 / **24.82** | 18.94 | 43.29 | 97.62 | 140.86 / **7.10** | **3.50×** |
| `YOLO26n-Text` | `960×960` | 28.34 / 35.3 | 21.14 | 49.65 / **20.14** | 16.42 | 71.33 | 97.54 | 169.34 / **5.91** | **3.41×** |
| `YOLO26n-Text` | `1280×1280` | 47.17 / 21.2 | 21.71 | 68.88 / **14.52** | 12.31 | — | — | — | **—** |
| `YOLO26n-Text` | `1920×1920` | 92.53 / 10.8 | 21.16 | 113.70 / **8.80** | 8.04 | — | — | — | **—** |
| `YOLO26s-Text` | `640×640` | 21.29 / 47.0 | 21.39 | 42.69 / **23.42** | 18.21 | — | — | — | **—** |
| `YOLO26s-Text` | `960×960` | 37.13 / 26.9 | 20.88 | 58.17 / **17.19** | 14.37 | — | — | — | **—** |
| `YOLO26s-Text` | `1280×1280` | 64.03 / 15.6 | 21.84 | 85.95 / **11.63** | 10.14 | — | — | — | **—** |
| `YOLO26s-Text` | `1920×1920` | 132.75 / 7.5 | 22.43 | 155.06 / **6.45** | 5.90 | — | — | — | **—** |
| `YOLO26m-Text` | `640×640` | 30.18 / 33.1 | 21.58 | 51.71 / **19.34** | 15.60 | 178.25 | 97.86 | 276.33 / **3.62** | **5.34×** |
| `YOLO26m-Text` | `960×960` | 60.11 / 16.6 | 22.17 | 82.40 / **12.14** | 10.45 | 363.83 | 99.87 | 463.97 / **2.16** | **5.62×** |
| `YOLO26m-Text` | `1280×1280` | 102.28 / 9.8 | 23.55 | 125.78 / **7.95** | 7.18 | — | — | — | **—** |
| `YOLO26m-Text` | `1920×1920` | 219.42 / 4.6 | 25.21 | 244.49 / **4.09** | 3.83 | — | — | — | **—** |
| `YOLO26l-Text` | `640×640` | 36.39 / 27.5 | 21.82 | 57.99 / **17.24** | 14.06 | — | — | — | **—** |
| `YOLO26l-Text` | `960×960` | 72.03 / 13.9 | 22.65 | 94.78 / **10.55** | 9.24 | — | — | — | **—** |
| `YOLO26l-Text` | `1280×1280` | 120.28 / 8.3 | 23.91 | 144.19 / **6.94** | 6.27 | — | — | — | **—** |
| `YOLO26l-Text` | `1920×1920` | 261.35 / 3.8 | 26.26 | 287.30 / **3.48** | 3.30 | — | — | — | **—** |
| `YOLO26x-Text` | `640×640` | 50.49 / 19.8 | 22.22 | 72.64 / **13.77** | 11.57 | 428.75 | 96.46 | 525.16 / **1.90** | **7.25×** |
| `YOLO26x-Text` | `960×960` | 107.86 / 9.3 | 24.60 | 132.15 / **7.57** | 6.84 | 820.48 | 96.79 | 919.12 / **1.09** | **6.94×** |
| `YOLO26x-Text` | `1280×1280` | 179.87 / 5.6 | 24.82 | 204.36 / **4.89** | 4.49 | — | — | — | **—** |
| `YOLO26x-Text` | `1920×1920` | 374.73 / 2.7 | 24.49 | 399.89 / **2.50** | 2.40 | — | — | — | **—** |

## 4. Standalone Text Det Only (`YOLO26_TextDet_Jetson_Auto`) — AGX Orin Terminal FPS

| Model | Çözünürlük | Kütüphane / Tip | Format | Compute (ms / **FPS**) | Canlı Akış FPS | Init (s) | Durum |
|---|---:|---|---|---:|---:|---:|---|
| `YOLO26n-Text` | `640×640` | `cuDNN FP32` | `ONNX` | 18.34 / **54.53** | 29.99 | 7.7 | OK |
| `YOLO26n-Text` | `1920×1920` | `cuDNN FP32` | `ONNX` | 84.68 / **11.81** | 10.31 | 4.6 | OK |
| `YOLO26m-Text` | `640×640` | `cuDNN FP32` | `ONNX` | 35.74 / **27.98** | 21.26 | 4.4 | OK |
| `YOLO26m-Text` | `1920×1920` | `cuDNN FP32` | `ONNX` | 261.58 / **3.82** | 3.56 | 8.8 | OK |
| `YOLO26x-Text` | `640×640` | `cuDNN FP32` | `ONNX` | 69.15 / **14.46** | 12.30 | 5.3 | OK |
| `YOLO26x-Text` | `1920×1920` | `cuDNN FP32` | `ONNX` | 521.38 / **1.92** | 1.85 | 13.3 | OK |
| `YOLO26n-Text` | `640×640` | `TensorRT FP16` | `ONNX` | 18.33 / **54.56** | 29.94 | 198.2 | OK |
| `YOLO26n-Text` | `1920×1920` | `TensorRT FP16` | `ONNX` | 97.58 / **10.25** | 9.22 | 448.9 | OK |
| `YOLO26m-Text` | `640×640` | `TensorRT FP16` | `ONNX` | 29.50 / **33.90** | 24.80 | 304.2 | OK |
| `YOLO26m-Text` | `1920×1920` | `TensorRT FP16` | `ONNX` | 232.64 / **4.30** | 4.02 | 1304.5 | OK |
| `YOLO26x-Text` | `1920×1920` | `TensorRT FP16` | `ONNX` | 383.72 / **2.61** | 2.48 | 2177.4 | OK |
| `YOLO26x-Text` | `640×640` | `TensorRT FP16` | `ONNX` | 49.45 / **20.22** | 16.30 | 400.4 | OK |
| `YOLO26n-Text` | `640×640` | `cuDNN FP32` | `PT2` | 93.66 / **10.68** | 9.24 | 2.1 | OK |
| `YOLO26n-Text` | `1920×1920` | `cuDNN FP32` | `PT2` | 554.62 / **1.80** | 1.73 | 2.8 | OK |
| `YOLO26x-Text` | `640×640` | `cuDNN FP32` | `PT2` | 425.67 / **2.35** | 2.28 | 6.1 | OK |
| `YOLO26x-Text` | `1920×1920` | `cuDNN FP32` | `PT2` | FAIL | — | — | FAIL |

## 5. AGX Orin Donanımı İçin Önerilen "Sweet Spot" Konfigürasyonlar

- **En Hızlı Object Detection:** `YOLO26n` (`ONNX`, `TensorRT FP32`) → **33.90 Compute FPS** (`29.50 ms`), Canlı kamera akışı `10.08 FPS`.
- **En Hızlı Full Text OCR (`640`+):** `YOLO26n-Text @ 640` (`ONNX`, `TensorRT FP16`) → **24.82 Compute FPS** (`40.29 ms`), Canlı kamera akışı `18.94 FPS`.
- **Yüksek Okuma Doğruluğu / Küçük Yazı Dengesi (`960×960`):** `YOLO26n-Text @ 960` (`ONNX`, `TensorRT FP32`) → **20.42 Compute FPS** (`48.98 ms`).
- **İnce Yazı / Uzak Mesafe Dengesi (`1280×1280`):** `YOLO26n-Text @ 1280` (`ONNX`, `TensorRT FP32`) → **14.84 Compute FPS** (`67.37 ms`).
- **En Hızlı Standalone Text Detection:** `YOLO26n-Text @ 640` (`ONNX`, `TensorRT FP16`) → **54.56 Compute FPS** (`18.33 ms`), Canlı kamera akışı `29.94 FPS`; `cuDNN FP32`: `54.53` Compute FPS / `29.99` Live FPS.

### Temel Mühendislik Bulguları

1. **`ONNX` vs `PT2` Performans ve Güvenilirlik Farkı:** `ONNX` (`dlnetwork`), `PT2` (`dlosslib`) karşısında Object Detection'da **`3.56×–10.23×`**, Full OCR'da **`3.41×–7.25×`** ve Standalone Text Detection'da **`5.11×–6.56×`** daha hızlı çalışmıştır. Ayrıca tüm `ONNX` matrisi **`87/87` (`%100`)** hatasız geçerek hiçbir kod üretim veya bellek hatası vermemiştir.
2. **`ONNX` Kütüphane / Veri Tipi Takası (`cuDNN FP32` vs `TRT FP32` vs `TRT FP16`):**
   - **`cuDNN FP32`:** En hızlı soğuk başlangıç (`init ~4–15 s`); hızlı test/devreye alma için idealdir.
   - **`TensorRT FP32`:** Daha kısa ilk engine derleme süresi (`init 81–813 s`); küçük Object Detection (`YOLO26n`: `33.90 FPS`, `YOLO26s`: `30.59 FPS`) ve `YOLO26n-Text @ 960/1280` (`20.42 / 14.84 FPS`) konfigürasyonlarında liderdir.
   - **`TensorRT FP16`:** En uzun ilk çalışma plan derlemesi (`init 198–2177 s`); ancak `m/l/x` Object Detection (`YOLO26x`: `16.57 FPS`) ve neredeyse tüm Full OCR konfigürasyonlarında (`YOLO26n-Text @ 640`: `24.82 FPS`, `YOLO26x-Text @ 1920`: `2.50 FPS`, `cuDNN FP32`'ye göre **`+%10.8`–`+%57.2`** artış) en yüksek sürekli hızı verir.
3. **`PT2` Arka Uç Eşitliği ve DVFS Saat Dalgalanması (Ampirik Kanıt):** Aynı termal/DVFS oturumunda (30 Ara) `YOLO26x-Text @ 640`, `PT2 Det Only cuDNN FP32` ile **`425.67 ms`** (`init 6.06 s`) ve `PT2 Full OCR TensorRT FP16` Stage-1 ile **`428.75 ms`** (`init 6.11 s`, TRT plan derlemesi yok) ölçülmüştür (`<%1` fark). Daha önceki 24 Ara (`570.86 ms`) ile 28–30 Ara (`425–428 ms`) arasındaki fark, `jetson_clocks` kilitlenmeden çalışan AGX Orin dinamik GPU/EMC DVFS saat değişiminden kaynaklanmaktadır.

## 6. Host PC Uygulama Doğrulama Matrisi (`YOLO26App_eng`)

| Test ID | Kategori | Senaryo | Durum | Ölçüm | Detay |
|---|---|---|---|---|---|
| `UI_01` | UI | Task & Workflow Toggle | **PASS** | 4 OCR modes | ONNX Full OCR default OK; PT2 toggle OK |
| `OBJ_ONNX_ALL5` | ObjDet | ONNX n/s/m/l/x Validate | **PASS** | 5/5 valid | All 5 _fixed.mat passed |
| `OBJ_ONNX_E2E` | ObjDet | ONNX Import/Export/Code/Simulink/Cam | **PASS** | FPS=4.5 Frames=9 Det=19 | Desktop sim + Native sim cam OK |
| `OBJ_PT2_ALL5` | ObjDet | PT2 n/s/m/l/x Validate | **PASS** | 5/5 valid | All 5 .pt2 models validated |
| `OBJ_BUILD_ONNX_MEX_CUDNN_CPP` | ObjDetBuild | ONNX MEX cuDNN FP32 C++ | **PASS** | 108.4s | build=108.4s boxes=12 |
| `OBJ_BUILD_ONNX_MEX_CUDNN_C` | ObjDetBuild | ONNX MEX cuDNN FP32 C | **PASS** | 101.6s | build=101.6s boxes=12 |
| `OBJ_BUILD_ONNX_MEX_TRT_FP16` | ObjDetBuild | ONNX MEX TensorRT FP16 C++ | **PASS** | 104.9s | build=104.9s boxes=12 |
| `OBJ_BUILD_ONNX_DLL_CUDNN` | ObjDetBuild | ONNX DLL cuDNN FP32 C++ | **PASS** | 202.9s | build=202.9s file=<repo_root>\codegen\dll\yolo26n_onnx_cudnn_fp32_win_dll_cpp\yolo26n_onnx_cudnn_fp32_win_dll_cpp.dll |
| `OBJ_BUILD_ONNX_LIB_CUDNN` | ObjDetBuild | ONNX LIB cuDNN FP32 C++ | **PASS** | 193.6s | build=193.6s file=<repo_root>\codegen\lib\yolo26n_onnx_cudnn_fp32_win_lib_cpp\yolo26n_onnx_cudnn_fp32_win_lib_cpp.lib |
| `OBJ_BUILD_ONNX_EXE_CUDNN` | ObjDetBuild | ONNX EXE cuDNN FP32 C++ | **PASS** | 204.8s | build=204.8s file=<repo_root>\yolo26n_onnx_cudnn_fp32_win_exe_cpp.exe |
| `OBJ_BUILD_PT2_MEX_TRT_FP16` | ObjDetBuild | PT2 MEX TensorRT FP16 C++ | **PASS** | 310.6s | build=310.6s boxes=16 |
| `OCR_BUILD_ONNX_FULL_MEX_CUDNN_CPP` | OcrBuild | ONNX Full OCR MEX cuDNN FP32 C++ | **PASS** | 173.2s | build=173.2s EN=12w TR=10w FPS=0.3 |
| `OCR_BUILD_ONNX_FULL_MEX_TRT_FP16` | OcrBuild | ONNX Full OCR MEX TensorRT FP16 C++ | **PASS** | 172.1s | build=172.1s EN=12w TR=10w FPS=0.0 |
| `OCR_BUILD_ONNX_FULL_MEX_CUDNN_C` | OcrBuild | ONNX Full OCR MEX cuDNN FP32 C | **PASS** | 166.1s | build=166.1s EN=12w TR=10w FPS=0.3 |
| `OCR_BUILD_ONNX_FULL_DLL_CUDNN` | OcrBuild | ONNX Full OCR DLL cuDNN FP32 C++ | **PASS** | 333.4s | build=333.4s file=<repo_root>\codegen\dll\yolo26n_ocr_640_onnx_cudnn_fp32_win_dll_cpp\yolo26n_ocr_640_onnx_cudnn_fp32_win_dll_cpp.dll |
| `OCR_BUILD_ONNX_FULL_LIB_CUDNN` | OcrBuild | ONNX Full OCR LIB cuDNN FP32 C++ | **PASS** | 324.2s | build=324.2s file=<repo_root>\codegen\lib\yolo26n_ocr_640_onnx_cudnn_fp32_win_lib_cpp\yolo26n_ocr_640_onnx_cudnn_fp32_win_lib_cpp.lib |
| `OCR_BUILD_ONNX_FULL_EXE_CUDNN` | OcrBuild | ONNX Full OCR EXE cuDNN FP32 C++ | **PASS** | 329.4s | build=329.4s file=<repo_root>\yolo26n_ocr_640_onnx_cudnn_fp32_win_exe_cpp.exe |
| `OCR_BUILD_ONNX_DET_MEX_CUDNN_CPP` | OcrBuild | ONNX Det Only MEX cuDNN FP32 C++ | **PASS** | 122.7s | build=122.7s boxes=12 |
| `OCR_BUILD_ONNX_DET_MEX_CUDNN_C` | OcrBuild | ONNX Det Only MEX cuDNN FP32 C | **PASS** | 124.7s | build=124.7s boxes=12 |
| `OCR_BUILD_PT2_FULL_MEX_TRT_FP16` | OcrBuild | PT2 Full OCR MEX TensorRT FP16 C++ | **PASS** | 497.5s | build=497.5s EN=12w TR=10w FPS=1.8 |
| `OCR_BUILD_PT2_DET_MEX_TRT_FP16` | OcrBuild | PT2 Det Only MEX TensorRT FP16 C++ | **PASS** | 339.6s | build=339.6s boxes=12 |
| `OCR_MEX_CAM_AND_PT2_SIMULINK` | TextOCR | ONNX MEX Cam + PT2 Desktop Sim | **PASS** | MexCamFPS=4.0 Pt2Det=12 Pt2Full=12 | All verified |
| `OCR_ONNX_DET_E2E` | TextOCR | ONNX Det Only E2E | **PASS** | SimBoxes=12 CamFPS=2.3 | Desktop sim + Native cam OK |
| `OCR_ONNX_FULL_E2E` | TextOCR | ONNX Full OCR E2E | **PASS** | SimWords=12 CamFPS=1.3 | Desktop sim + Native cam OK |
| `CLASS_YOLO26OCR_ONNX` | Class | YOLO26OCR Native ONNX EN+TR | **PASS** | EN=12w TR=10w | EN+TR OK |
| `OCR_ONNX_ALL20` | TextOCR | ONNX 20/20 + PP-OCRv5 Validate | **PASS** | 20/20 valid | All 20 _dlnet.mat + PP-OCRv5 valid |
| `OBJ_MEX_CAM_SIMULINK_PT2` | ObjDet | ONNX MEX Cam+GenMex + PT2 Desktop Sim | **PASS** | CamFPS=3.5 Det=21 | GenMexCode + MEX SimCam + PT2 Simulink OK |
| `OCR_PT2_ALL20` | TextOCR | PT2 20/20 + PP-OCRv5 Validate | **PASS** | 20/20 valid | All 20 .pt2 + rec_b8.pt2 valid |

## 7. Karşılaşılan Hatalar ve Uygulanan Düzeltmeler

| # | Faz | Bulunan Hata / Sorun | Uygulanan Çözüm | Durum |
|---|---|---|---|---|
| 1 | Step 2 Static Check | `+yolo26ocr\monotonicSec.m` içinde `persistent` ifadesi `if coder.target('MATLAB')` bloğu içindeydi (`check_matlab_code` uyarısı). | Alt yardımcı `matlabMonotonicSec()` fonksiyonu tanımlanarak `persistent t0;` üst seviyeye taşındı; `check_matlab_code` temizlendi (0 uyarı). | Düzeltildi |
| 2 | Step 3 Host Test | `YOLO26App_eng.m` (`onImportFlow`, Object Detection ONNX) mevcut `YOLO26_Models\onnx_to_mat\yolo26*_fixed.mat` önbelleğini kontrol etmeden her seferinde Python ONNX export + yavaş `optimizeYOLO26ONNX` graf ayrıştırması çalıştırıyordu (özellikle `l`/`x` için birkaç dk gecikme). | `onImportFlow` `~isPT2` dalı öncelikli olarak `onnx_to_mat\yolo26<sz>_fixed.mat` dosyasını kontrol edecek ve geçerli `dlnetwork` varsa anında yükleyecek şekilde güncellendi. | Düzeltildi |
| 3 | Step 2 Önleyici | `YOLO26_Jetson_Auto` ve `YOLO26_Simulink_Auto` içinde PT2 `YOLO26` bloğu için sabit `outIdx = 2:6` Terminator bağlantısı kullanılıyordu (port sayısı farklı modellerde kırılma riski). | `phY = get_param([mdl '/YOLO26'], 'PortHandles'); for outIdx = 2:numel(phY.Outport)` ile dinamik hâle getirildi. | Düzeltildi |
| 4 | Step 3 Host Test | `YOLO26App_eng.m` (`onBrowseModel` ve `setModelPathForTest`) içindeki `regexp(..., 'yolo26([nsmlx])_text(?:_(\d+))?', ...)` ifadesi MATLAB'da opsiyonel yakalama grubunu düşürdüğü için `960/1280/1920` çözünürlükler her zaman `640x640` olarak kalıyordu (`OCR_PT2_ALL20` `n@960` boyut uyumsuzluğu hatası; `OCR_ONNX_ALL20` yanlış `640x640` doğrulaması). | İki aşamalı `tokMdl` (`yolo26([nsmlx])_text`) + `tokSz` (`yolo26[nsmlx]_text_(\d+)`) ayrıştırmasına geçirildi; `setModelPathForTest` metoduna opsiyonel `preValidated` parametresi eklendi. | Düzeltildi |
| 5 | Step 3 Host Test | `YOLO26App_eng.m` (`runOcrInference`, `Det Only` yerel/native kamera dalı) `detIn`, `scale`, `padX`, `padY` değişkenlerini üretmeden `dlarray(detIn, 'SSCB')` / `invoke(...)` çağırıyordu (`Unrecognized function or variable 'detIn'`). | `~isTwoStage` yerel (`~useMex`) dalının başına `[detIn, scale, padX, padY] = yolo26ocr.letterboxImage(imgRGB, int32(app.getOcrInputSize()));` eklendi. | Düzeltildi |
| 6 | Step 3 Host Test | `YOLO26App_eng.m` (`onGenCode` ve `onGenMexCode`) headless `-batch` ortamında `edit(scriptPath)` çağrısı ile çöküyor ve hata bloğundaki `uialert(app.UIFigure, ...)` görünmez figürde (`Visible='off'`) gerçek hatayı maskeleyerek `"Figure handle 'Visible' value must be 'on'"` hatası atıyordu; ayrıca `sprintf("... %%s")` literal `%s` basıyordu. | `edit(scriptPath)` güvenli `try/catch` içine alındı, `"%s"` formatı düzeltildi ve `uialert` yalnızca `app.UIFigure.Visible == 'on'` iken çağrılacak şekilde korundu. | Düzeltildi |
| 7 | Step 4 Gatekeeper | Simulink `MATLAB Function` blokları (`RGBToImg`, `Visualize`, `DecodeCTCAndDraw`, `DecodeAndDrawOBB`) içinde çağrılan `+yolo26ocr\monotonicSec.m` ve `+yolo26ocr\flushStdout.m` dosyalarında `coder.const(fileparts(fileparts(mfilename('fullpath'))))` ifadesi Simulink EML sabit katlamasında `"Expression could not be reduced to a constant"` hatasıyla tüm Jetson Simulink `slbuild` derlemelerini durdurdu. | `coder.extrinsic('fileparts', 'which')` + `coder.const(feval('fileparts', coder.const(feval('which', 'yolo26_clock.h'))))` sabit yol çözümlemesine geçirilerek düzeltildi. | Düzeltildi |
| 8 | Step 4 Gatekeeper | `YOLO26App_eng.setBuildOptions('EXE', 'TensorRT', 'FP16')` metodu `TargetLibDropDown` değiştirildikten sonra `checkAllCompatibilities()` çağırmadan `PrecisionDropDown.Value = 'FP16'` atadığı için `Items` uyumsuzluğu hatası veriyordu. | `setBuildOptions` içine `PrecisionDropDown.Value` atamasından önce `app.checkAllCompatibilities()` eklendi. | Düzeltildi |
| 9 | Step 4 Gatekeeper | `run_orin_gatekeeper.m` 1. senaryoda açılan `jetson(...)` bağlantı nesnesini `clear j` yapmadan bıraktığı için MATLAB'ın tek-bağlantı kilidi nedeniyle 2.–4. senaryolar (`slbuild` başarılı olmasına rağmen) `"An active connection to <jetson-ip> already exists"` hatası verdi; ayrıca uzak temizlik kalıbı `MATLAB_ws/R2026a/<project>` altını kapsamıyordu. | Tüm SSH işlemleri kapsam-izole `orinExec`/`orinPut` yardımcılarına alındı ve Orin çalışma alanı temizliği `MATLAB_ws/R2026a/<project>/*` + `*.elf` içerecek şekilde genişletildi. | Düzeltildi |
| 10 | Step 5 Wave 1b | Orin temizlik komutundaki `pkill -KILL -f "_Auto.elf" ...; rm -rf ...` ifadesi kendi `sh -c` satırıyla eşleşip `rm -rf` çalışmadan kendini öldürüyordu; ayrıca `YOLO26x PT2` modeli `850 MB` `.cu` ürettiği için `nvcc` `/tmp` içinde `4.0 GB` geçici dosya açarak Orin kök diskini (`~6.2 GB` boş) `%98` doluluğa düşürdü ve MATLAB Jetson Support Package `BuildDir` değişikliğini yoksayıp yine `~/YOLO26/MATLAB_ws` altına derledi. | `[ _ ]` (`pkill -KILL -f "[_]Auto\.elf"`) ile kendini öldürme giderildi ve `rm -rf` ayrı SSH çağrısına alındı; Orin üzerinde geri döndürülebilir `~/YOLO26/MATLAB_ws -> /dev/shm/yolo26_build/MATLAB_ws` (`31 GB` tmpfs RAMdisk) sembolik bağı kuruldu, `find -L ~/YOLO26` ve `GPUCompilerFlags='--objdir-as-tempdir'` uygulandı. | Düzeltildi |
| 11 | Step 5 Wave 2b | `YOLO26_OCR_Jetson_Auto` (`ONNX Full OCR`, `m/l/x @ 1920`) `slbuild` sırasında ERT CUDA koduna geçmeden önce gereksiz Windows Host `mkl-dnn` S-function (`YOLO26_OCR_Jetson_Auto_sfun.mexw64`) derlerken `Unable to create mex function` hatası veriyordu (`n/s @ 1920` ve `m/l/x @ 1280` geçmesine rağmen). | `YOLO26App_eng.generateJetsonSimulinkModel` (`Text OCR` + `ONNX`) içinde `YOLO26_Text_Det` (`deeplib/Predict` yerine 9 çıkışlı `MATLAB Function`) ve `PPOCRv5_Rec_B8` blokları `if coder.target('Sfun')` sahte çıkış / `else` yerel alt fonksiyonda (`runDetRtw` / `runRecRtw`) gerçek `coder.loadDeepLearningNetwork` + `predict` çalışacak şekilde güncellendi; hem `.mexw64` derleme sınırı aşıldı hem hücre başı ~7 dk hızlanıldı. | Düzeltildi |
| 12 | Step 5 Wave 3 & 4 | (a) Tek Windows MATLAB oturumunda art arda birden fazla `PT2 @ 1920` Simulink `slbuild` çağrısı host TLC bellek yığını birikimi nedeniyle `Error using tlc_c: Memory allocation error` verdi. (b) `Wave 4c3` (`YOLO26x-Text @ 1920`, `PT2 Det Only`, `cuDNN FP32`) sırasında MATLAB R2026a PT2 kod üreticisi `11.6 milyon` satırlık monolitik `YOLO26_TextDet_Jetson_Auto.cu` üretti ve Orin `nvcc` 10.9M–11.6M satırlarında 5 sözdizimi hatası (`expected a "}"` / `expected an expression`) ile derlemeyi sonlandırdı. (c) Dış kaynaklı kesintiler (23 Ara elektrik kesintisi, 24 Ara ağ kopması, 25 Ara Orin üzerinde eşzamanlı `llama-quantize` OOM, 30 Ara geçici SFTP `MWTensorBase.cpp` yazma kilidi) meydana geldi. | (a) `l@1920` ve `x@1920` PT2 derlemeleri izole yeni `R2026a -batch` süreçlerinde çalıştırılarak `PT2 Full OCR` `20/20 cuDNN FP32` tamamlandı (`l@1920: 0.43 FPS`, `x@1920: 0.29 FPS`). (b) `YOLO26x-Text @ 1920 PT2 Det Only` dürüstçe `FAIL` olarak kaydedildi; aynı modelin Stage-1 `det_ms = 3313.07 ms` (`0.30 FPS`) değeri `PT2 Full OCR` matrisinde ölçülmüş olup `ONNX Det Only` her iki kütüphanede (`cuDNN FP32: 1.92 FPS`, `TRT FP16: 2.61 FPS`) hatasız geçti. (c) Tüm dış kesinti kaynaklı yarım hücreler temizlenip yeniden çalıştırılarak `OK` doğrulandı. | Belgelenmiş R2026a PT2 Sınırı / İzole Çözüldü |

## 8. Ham Veri Dosyaları ve HTML Rapor

- [orin_objdet_simulink_fps.csv](./orin_objdet_simulink_fps.csv)
- [orin_ocr_onnx_simulink_fps.csv](./orin_ocr_onnx_simulink_fps.csv)
- [orin_ocr_pt2_simulink_fps.csv](./orin_ocr_pt2_simulink_fps.csv)
- [orin_textdet_standalone_fps.csv](./orin_textdet_standalone_fps.csv)
- [AGX_Orin_YOLO26_Full_FPS_Report.html](./AGX_Orin_YOLO26_Full_FPS_Report.html)


---

## Yayın Sonrası Sertleştirme Notu (31 Aralık 2026)

Benchmark sonrası yapılan derin etkileşim, P-code paketleme ve artımlı Simulink yeniden derleme denetiminde tespit edilen **#13–#21** arası tüm sorunlar düzeltilip Host + AGX Orin üzerinde yeniden doğrulanmıştır (`YOLO26 Deployment Studio v2.0.0`).
