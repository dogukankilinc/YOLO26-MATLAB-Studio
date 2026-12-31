<div align="center">

🌐 **Dil / Language:** [🇬🇧 English (README.md)](README.md) | **🇹🇷 Türkçe** · [📝 Detaylı Türkçe Makale](docs/MAKALE_TR.md)

<br>

<img src="docs/app_icon.png" width="136" height="136" alt="YOLO26 Deployment Studio V2 Logo">

# YOLO26 Deployment Studio V2

**Nesne Tespiti (Object Detection) ve İki Aşamalı Sahne Metni Okuma (Scene Text OCR) için — PyTorch ağırlıklarından Windows PC, NVIDIA Jetson ve NVIDIA DRIVE GPU koduna tek bir MATLAB uygulamasıyla.**

![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-e16737)
![GPU Coder](https://img.shields.io/badge/GPU%20Coder-TensorRT%20%7C%20cuDNN-76b900)
![Görevler](https://img.shields.io/badge/G%C3%B6revler-Object%20Detection%20%7C%20Scene%20Text%20OCR-2563eb)
![Hedefler](https://img.shields.io/badge/Hedefler-Windows%20%7C%20Jetson%20%7C%20DRIVE-0078d4)
![Sürüm](https://img.shields.io/badge/S%C3%BCr%C3%BCm-v2.0.0-brightgreen)
![Lisans](https://img.shields.io/badge/Lisans-MIT-green.svg)

📝 **[Makale (TR)](docs/MAKALE_TR.md)** · 📝 **[Article (EN)](docs/ARTICLE_EN.md)** · 📖 **[Kullanım Kılavuzu (TR)](docs/KULLANIM_KILAVUZU.md)** · 📖 **[User Manual (EN)](docs/USER_MANUAL.md)** · 📊 **[AGX Orin FPS Raporu](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md)** · ⬇️ **[V2 İndir (Releases)](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases)**

</div>

![YOLO26 Deployment Studio V2 Ana Arayüz](docs/screenshots/v2/ui_studio_overview.png)

---

## V2.0 ile Neler Yeni?

- **Çift Görev Seçici (Dual-Task):** Sol panelden tek tıkla **Object Detection** (`YOLO26n–x`, COCO 80 sınıf @ `640×640`) ve **Text OCR** (`YOLO26n–x-Text` OBB @ `640 / 960 / 1280 / 1920`) arasında geçiş yapın.
- **İki Aşamalı Sahne Metni OCR (Latin & Türkçe):** Eğik/döndürülmüş metin tespiti (`YOLO26-Text OBB`) ile 3 parçalı **`PP-OCRv5`** tanıyıcıyı (yerel Türkçe `ğ ü ş ı ö ç İ` dahil **838 karakter**, özel CUDA SVTR çekirdeği) birleştirir. `ONNX Full OCR`, `ONNX Det Only`, `PT2 Full OCR` ve `PT2 Det Only` modlarını destekler.
- **ONNX Öncelikli Performans (`3,4× – 10,2×` Daha Hızlı):** Varsayılan ONNX iş akışı **NVIDIA Jetson AGX Orin** üzerinde **33,90 FPS** Nesne Tespiti, **24,82 FPS** Tam 2 Aşamalı OCR ve **54,56 FPS** Salt Metin Tespiti hızına ulaşır — canlı Simulink terminal testlerinde **`131 / 132` hücre OK** (`87/87` ONNX `%100`).
- **Hafif Başlangıç Paketi (`96,5 MB` vs. `382 MB` v1):** `YOLO26 Deployment Studio V2.mlappinstall` çekirdek arayüz ve orkestrasyon modüllerini (17 dosya) MATLAB P-code (`.p`) ile korur; çevrimdışı anında deneme için **14 Nano başlangıç modeli** içerir (`ObjDet` + `Text OCR 640/960/1280/1920 ONNX` + `640 PT2` + `PP-OCRv5`). Daha büyük `s / m / l / x` modelleri ihtiyaç anında otomatik indirilir ve dönüştürülür.
- **Boşluklu Add-On Yolu Koruması & Özel V2 Logo:** `MATLAB Add-Ons` altına kurulduğunda derlemeleri otomatik olarak boşluksuz ve yazılabilir dizinde (`tempdir\YOLO26_Studio_V2_Work`) yapar, Windows `cmd.exe` Python çağrılarını güvenle tırnaklar, eski Simulink önbellek çakışmalarını temizler ve özel V2 uygulama ikonuyla gelir.

---

## YOLO26 Deployment Studio Nedir?

Bir nesne dedektörünü veya sahne metni okuma (OCR) modelini eğitim ortamından gömülü bir GPU'ya taşımak genellikle Python betikleri, ONNX dönüşümleri, GPU Coder yapılandırmaları, derleyici yolları, TensorRT ayarları, SSH bağlantıları ve Simulink şemalarıyla uğraşmak demektir. **YOLO26 Deployment Studio V2** bu zincirin tamamını doğrulanmış ve yönlendirmeli adımlarla tek bir pencereye toplar:

| Ne yapmak istiyorsunuz? | Uygulama size ne sağlar? |
|---|---|
| **COCO nesnelerini tespit etmek (80 sınıf)** | Hem `ONNX` hem `PT2` GPU Coder iş akışlarıyla `YOLO26n / s / m / l / x @ 640×640`. |
| **Eğik ve Türkçe sahne metinlerini okumak** | `640 / 960 / 1280 / 1920` çözünürlüklerde iki aşamalı **`YOLO26-Text OBB` + `PP-OCRv5`** (838 Latin/Türkçe karakter), Full OCR veya Det Only modu ve bağımsız `YOLO26OCR` MATLAB API'si. |
| **NVIDIA Jetson'da çalıştırmak** (robot, drone, akıllı kamera) | SSH bağlantısı, çapraz derlenmiş CUDA/C++ (`EXE` / `DLL` / `LIB`) ve `CLOCK_MONOTONIC` FPS telemetrili, dağıtıma hazır **Jetson Simulink modelleri**. |
| **NVIDIA DRIVE platformunu hedeflemek** (otonom araç) | Aynı pencereden **NVIDIA DRIVE** donanım kartı için yapılandırılmış Simulink modeli. |
| **PC'nizde çıkarımı hızlandırmak** | MATLAB'den çağırabileceğiniz **TensorRT** veya **cuDNN** `MEX` dosyası ve otomatik FPS / gecikme testi. |
| **Modeli dış yazılıma gömmek** | C++, C#, Python vb. projelere bağlanabilen C++ kaynaklı **`EXE / DLL / LIB`** derlemeleri. |
| **Motorları ve hassasiyetleri karşılaştırmak** | Otomatik uyumluluk kontrolüyle tek tıkla `TensorRT` ↔ `cuDNN`, `FP32` ↔ `FP16`, `C++` ↔ `C` geçişi. |
| **Hemen test edip öğrenmek** | Webcam veya yerleşik simülasyon modu, tek tıkla GPU Coder raporu ve her ayarda *Basic* / *Professional* **`?`** yardım panelleri. |

---

## Görsel Tur

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/v2/ui_realtime_objdet.png" width="100%" alt="Gerçek Zamanlı Nesne Tespiti Sekmesi">
      <br>
      <sub><b>Gerçek Zamanlı Object Detection</b> — <code>YOLO26n</code> ONNX (COCO 80 sınıf, <code>street1.jpg</code> üzerinde 12 tespit)</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/v2/ui_realtime_ocr.png" width="100%" alt="Gerçek Zamanlı 2 Aşamalı Sahne Metni OCR Sekmesi">
      <br>
      <sub><b>Gerçek Zamanlı 2 Aşamalı Text OCR</b> — <code>YOLO26n-Text</code> OBB + <code>PP-OCRv5</code> canlı metin dökümü</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/v2/demo_ocr_turkish_and_obb.png" width="100%" alt="Eğik OBB ve Yerel Türkçe Karakterler OCR Demosu">
  <br>
  <em>Çok yönlü eğik metin kutularını (OBB) ve yerel Türkçe karakterleri (<code>ğ ü ş ı ö ç İ</code>, 838 karakterlik Latin sözlük) gösteren gerçek iki aşamalı OCR çıktıları.</em>
</p>

### Otomatik Üretilen Jetson Simulink Boru Hatları

<p align="center">
  <img src="docs/screenshots/v2/simulink_jetson_pipelines.png" width="100%" alt="Otomatik Üretilen NVIDIA Jetson Simulink Modelleri">
  <br>
  <em>Tek tıkla üretilen Embedded Coder + GPU Coder Simulink modelleri (<code>YOLO26_Jetson_Auto</code> ve <code>YOLO26_OCR_Jetson_Auto</code>): V4L2 kamera yakalama, TensorRT/cuDNN çıkarım, SDL ekran ve <code>CLOCK_MONOTONIC</code> telemetri.</em>
</p>

| Host Windows derlemesi | NVIDIA Jetson bağlı | Jetson / DRIVE kart ailesi |
|---|---|---|
| ![Derleme](docs/screenshots/14_build_done.png) | ![Jetson](docs/screenshots/26_jetson_connected.png) | ![Kart ailesi](docs/screenshots/32_soc_family_list.png) |

---

## Doğrulanmış AGX Orin Simulink Performans Sonuçları

![NVIDIA Jetson AGX Orin Simulink Compute FPS Benchmarkları](docs/screenshots/v2/benchmark_agx_orin_fps.png)

**Donanım & Protokol:** NVIDIA Jetson AGX Orin Developer Kit (`MAXN`, SM `8.7`, CUDA `11.4`, cuDNN `8.6`, TensorRT `8.5`, OpenCV `4.5.4`), MATLAB **R2026a Update 4**, canlı `/dev/video0` USB kamera (`640×480 @ 30 FPS`), `SDL_VIDEODRIVER=dummy`, `CLOCK_MONOTONIC` terminal telemetrisi (ilk ısınma karesi hariç kararlı medyan).

- **Tam Matris:** **`131 / 132` OK (`%99,2`)** (`87 / 87` ONNX **`%100`**, `44 / 45` PT2 `%97,8`; tek belgeli R2026a PT2 `YOLO26x-Text @ 1920 Det Only` `.cu` codegen sınırı)
- **Kalite Güvencesi:** Host PC QA **`28 / 28` PASS** · AGX Orin Gatekeeper **`8 / 8` PASS** · Yayın Sonrası Sertleştirme Kapıları `1–6.11` PASS

### En İyi FPS Özeti (AGX Orin Compute FPS)

| Görev | En İyi **ONNX** Yapılandırması | En İyi **PT2** Yapılandırması | ONNX / PT2 Hız Farkı |
|---|---|---|---:|
| **Object Detection (`640`)** | **`33,90 FPS`** (`29,50 ms`) — `YOLO26n` TRT FP32 *(cuDNN: `31,10 FPS`, init `3,7 s`)* | **`7,78 FPS`** (`128,50 ms`) — `YOLO26n` TRT FP16 | **`3,56× – 10,23×`** |
| **Tam Scene Text OCR (2 Aşamalı)** | **`24,82 FPS`** (`40,29 ms`; canlı `18,94 FPS`) — `YOLO26n-Text @ 640` TRT FP16 | **`7,10 FPS`** (`140,86 ms`; canlı `6,59 FPS`) — `YOLO26n-Text @ 640` TRT FP16 | **`3,41× – 7,25×`** |
| **Salt Metin Tespiti (Det Only)** | **`54,56 FPS`** (`18,33 ms`; cuDNN canlı `29,99 FPS`) — `YOLO26n-Text @ 640` TRT FP16 | **`10,68 FPS`** (`93,66 ms`) — `YOLO26n-Text @ 640` cuDNN FP32 | **`5,11× – 6,56×`** |

### Tam OCR Çözünürlük Ölçeklemesi (`640 / 960 / 1280 / 1920` Compute FPS)

| Model | `ONNX TRT FP16` | `ONNX TRT FP32` | `ONNX cuDNN FP32` | `PT2 cuDNN FP32` |
|---|---:|---:|---:|---:|
| **`YOLO26n-Text`** | **24,82** / 20,14 / 14,52 / **8,80** | 24,62 / **20,42** / **14,84** / 8,45 | 19,62 / 17,44 / 13,10 / 7,50 | 5,60 / 4,37 / 3,20 / 1,56 |
| **`YOLO26s-Text`** | 23,42 / **17,19** / **11,63** / **6,45** | **23,55** / 16,24 / 11,27 / 5,99 | 20,66 / 14,67 / 10,32 / 5,39 | 4,20 / 2,88 / 1,89 / 1,20 |
| **`YOLO26m-Text`** | **19,34** / **12,14** / **7,95** / **4,09** | 18,43 / 11,28 / 7,20 / 3,72 | 15,65 / 9,86 / 6,36 / 2,96 | 2,73 / 1,59 / 0,99 / 0,66 |
| **`YOLO26l-Text`** | **17,24** / **10,55** / **6,94** / **3,48** | 16,12 / 9,76 / 6,09 / 3,13 | 14,18 / 8,57 / 5,47 / 2,57 | 2,41 / 1,39 / 0,87 / 0,43 |
| **`YOLO26x-Text`** | **13,77** / **7,57** / **4,89** / **2,50** | 11,96 / 6,63 / 4,18 / 2,07 | 10,31 / 5,65 / 3,40 / 1,59 | 1,47 / 0,85 / 0,52 / 0,29 |

*Tam rapor, ilk açılış (init) süreleri, ham CSV verileri ve etkileşimli HTML görüntüleyici:* [`docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md`](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.md) · [`AGX_Orin_YOLO26_Full_FPS_Report.html`](docs/reports/AGX_Orin_YOLO26_Full_FPS_Report.html)

*Referans PC ölçümü (RTX 4050 Laptop GPU · YOLO26n · TensorRT FP32 · MEX):* **25,2 FPS · 39,6 ms** çıkarım başına.

---

## Bu depoda neler var?

> Bu depo **herkese açık dağıtım ve dokümantasyon reposudur**. Çekirdek uygulama kaynak kodları, Releases sayfasındaki `.mlappinstall` paketinde `.p` P-code ile korunmuştur.

| Dosya / Klasör | Amaç |
|---|---|
| `README.md` | İngilizce tanıtım, görsel tur, benchmarklar ve hızlı başlangıç. |
| `README_TR.md` | Türkçe tanıtım, görsel tur, benchmarklar ve hızlı başlangıç (bu sayfa). |
| `docs/MAKALE_TR.md` | Resimli V2 teknik makalesi (Türkçe). |
| `docs/ARTICLE_EN.md` | Resimli V2 teknik makalesi (İngilizce). |
| `install_requirements.m` | Tek tıkla ortam kurulumu ve V2 uygulama yükleyicisi (boşluklu veya noktalı `.mlappinstall` adlarını otomatik bulur). |
| `docs/USER_MANUAL.md` | Resimli, kapsamlı kullanım kılavuzu (İngilizce, Parts I–VIII — V2 OCR & benchmarklar dahil). |
| `docs/KULLANIM_KILAVUZU.md` | Resimli, kapsamlı kullanım kılavuzu (Türkçe, Bölüm I–VIII — V2 OCR & benchmarklar dahil). |
| `docs/reports/` | Doğrulanmış AGX Orin Simulink FPS raporu (MD + etkileşimli HTML) ve ham CSV veri setleri. |
| **Releases → `v2.0.0` (En Güncel)** | **`YOLO26.Deployment.Studio.V2.mlappinstall`** (`96,5 MB`, P-code kilitli, 14 Nano başlangıç modeli dahil). |
| **Releases → `v1.0.0` (Arşiv)** | `YOLO26.Deployment.Studio.mlappinstall` (`382,2 MB`, ilk COCO Object Detection v1). |

---

## Gereksinimler

### Ana Bilgisayar (Host PC)

| Öğe | Gereksinim |
|---|---|
| İşletim sistemi | Windows 10 / 11, 64-bit |
| GPU | CUDA destekli NVIDIA GPU (compute capability ≥ 6.0; FP16 için Tensor Core ≥ 7.0 önerilir) |
| Sürücü | MATLAB R2026a CUDA sürümünü destekleyen NVIDIA sürücüsü |
| MATLAB | **R2026a** (R2026a Update 4 üzerinde test edildi) |
| C/C++ derleyici | **Microsoft Visual C++ 2019 / 2022** (GPU Coder için zorunludur; MinGW desteklenmez) |
| Python *(yalnızca `s/m/l/x` model dönüşümü için)* | **Python 3.9 – 3.13** (3.11 önerilir) — `torch`, `torchvision`, `ultralytics`, `onnx>=1.12.0,<2.0.0`, `scipy`, `numpy` (`install_requirements.m` otomatik kurar) |

### MathWorks ürünleri

| Ürün | Nerede gerekli? |
|---|---|
| Deep Learning Toolbox, MATLAB Coder, GPU Coder, Parallel Computing Toolbox, Computer Vision Toolbox, Image Processing Toolbox | **Her zaman** |
| GPU Coder Interface for Deep Learning | **Her zaman** (TensorRT / cuDNN) |
| Deep Learning Toolbox Converter for ONNX Model Format | ONNX iş akışı (Object Detection & Text OCR) |
| MATLAB Coder Support Package for PyTorch and LiteRT Models *(+ bir kez `coder.torchSetup`)* | PT2 iş akışı *(`loadPyTorchExportedProgram` için Torch-MLIR çalışma zamanı gereklidir; `Converter for PyTorch Model Format` opsiyonel/eskidir)* |
| MATLAB Coder Interface for Deep Learning | Önerilen (Simulink host ONNX S-function derlemesi için) |
| MATLAB Support Package for USB Webcams | Kamera testleri (yoksa yalnızca simülasyon modu) |
| Simulink, Simulink Coder | Simulink modelleri |
| Embedded Coder, MATLAB Coder Support Package for NVIDIA Jetson and NVIDIA DRIVE Platforms | **Jetson / DRIVE** hedefleri |

### NVIDIA Jetson / DRIVE kartı *(yalnızca gömülü hedefler için)*

| Öğe | Gereksinim |
|---|---|
| Kart | NVIDIA Jetson (test edilen: **Jetson AGX Orin**) veya NVIDIA DRIVE AGX |
| Yazılım | MATLAB R2026a destekli JetPack / DRIVE OS; CUDA, cuDNN ve TensorRT kurulu |
| Simulink modeli | `sudo apt install libsdl1.2-dev libopencv-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev pkg-config v4l-utils`, `/dev/video0` üzerinde USB/CSI kamera *(aktif X11 masaüstü olmadan SSH üzerinden başsız çalıştırmak için `SDL_VIDEODRIVER=dummy` kullanın)* |
| Ortam | **Non-interactive** SSH kabukları için CUDA `PATH` / `LD_LIBRARY_PATH` tanımlı olmalı (export satırlarını `~/.bashrc` dosyasındaki etkileşimli kontrol bloğunun **üstüne**, ya da `~/.profile` / `/etc/environment` içine ekleyin) |
| Ağ | Kart ve PC aynı ağda, SSH açık (IP adresi, kullanıcı adı, parola) |

---

## Kurulum

> [!IMPORTANT]
> **v1.0 sürümünden geçiş yapıyorsanız:** Yol (path) çakışmasını önlemek için V2'yi kurmadan önce MATLAB **Add-On Manager**'dan eski v1.0 eklentilerini (`YOLO26 GPU Coder Deployment Studio`, `YOLO26 GPU Coder Studio`, `YOLO26 GPU Studio TR`) kaldırın.

1. **[Releases → v2.0.0](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)** sayfasından `YOLO26.Deployment.Studio.V2.mlappinstall` (`96,5 MB`) dosyasını ve bu depodan `install_requirements.m` dosyasını **aynı klasöre** indirin.
2. MATLAB'de `install_requirements.m` dosyasını açıp **Run** tuşuna basın. 7 otomatik adım çalışır:

   | Adım | Ne yapar? |
   |---|---|
   | 1 | MATLAB sürümünü kontrol eder (test edilen: R2026a). |
   | 2 | Gerekli toolbox ve destek paketlerini kontrol eder; eksikler için **Add-On Explorer**'ı açar. |
   | 3 | Microsoft Visual C++'ı kontrol eder; MEX için ayarlar veya Visual Studio 2022 Build Tools kurulumunu önerir. |
   | 4 | NVIDIA GPU ve sürücüyü denetler; eksikse GPU Coder **TensorRT** kütüphanesini kurar. |
   | 5 | Python 3.9–3.13 arar; yoksa yönetici hakkı gerektirmeden Python 3.11.9 kurar. |
   | 6 | Gerekli Python paketlerini (`torch`, `torchvision`, `ultralytics`, `onnx`, `scipy`, `numpy`) kurar. |
   | 7 | **YOLO26 Deployment Studio V2** paketini otomatik algılayıp **APPS** sekmesine kurar (boşluklu ve noktalı dosya adlarını destekler). |

   > [!NOTE]
   > Sadece durum raporu almak için `install_requirements("CheckOnly")` çalıştırabilirsiniz — hiçbir şey indirilmez veya değiştirilmez.

3. İstenirse MATLAB'i yeniden başlatın (ör. derleyici kurulumundan sonra).
4. **APPS → YOLO26 Deployment Studio V2** ile başlatın.

> [!TIP]
> Paket **14 Nano başlangıç modelini** (`YOLO26n` ObjDet + `YOLO26n-Text` @ `640/960/1280/1920` ONNX + `640` PT2 + `PP-OCRv5`) içinde taşır. Daha büyük `s / m / l / x` modelleri ilk seçimde otomatik indirilir ve dönüştürülür. Uygulama içinde **⚙ System Scan** ortamınızı dilediğiniz an yeniden doğrular.

---

## Hızlı Başlangıç

| Hedef | Adımlar |
|---|---|
| **PC'de Object Detection MEX** | Görev **Object Detection** → **ONNX Workflow** → **ONNX** → **Validate Model** → *Host Windows*, *MEX*, *TensorRT*, *FP32* → **Start Build** → **Real-time Test → MEX Test** |
| **PC'de Sahne Metni OCR MEX** | Görev **Text OCR** → **ONNX Full OCR**, `640×640` (`1920×1920`'ye kadar) → **ONNX** → **Validate Model** → *Host Windows*, *MEX*, *TensorRT*, *FP16* → **Start Build** → **Real-time Test** |
| **Jetson Çalıştırılabilir Dosya** | Modeli yükle + doğrula → *NVIDIA Jetson* (IP / kullanıcı / parola) → *EXE*, *TensorRT*, *FP16* (veya `~3–5 s` hızlı açılış için *cuDNN FP32*) → **Start Build** |
| **Jetson / DRIVE Simulink Modeli** | Bağlı Jetson → **Generate Jetson Simulink** → kütüphane, hassasiyet, **SoC / Board Family** (*Generic*, *Xavier* veya *Drive*) → **Generate** |
| **Masaüstü Simulink Modeli** | Doğrula → **Generate Simulink Model** |

### Bağımsız `YOLO26OCR` MATLAB API'si

```matlab
ocr = YOLO26OCR(Backend="auto", DetectorInputSize=640);
res = ocr.recognize(imread("sample_image.png"));
disp(res.FullText);
ocr.visualize(imread("sample_image.png"), res);
```

Her ekran ve iş akışı **[Kullanım Kılavuzu (TR)](docs/KULLANIM_KILAVUZU.md)** ve **[User Manual (EN)](docs/USER_MANUAL.md)** dosyalarında adım adım anlatılmaktadır.

---

## Bilinen Kısıtlar

- ONNX iş akışı GPU Coder uyumluluğu için PSA bloklarındaki dikkat dalını sadeleştirir; doğruluk orijinal Ultralytics modelinden küçük ölçüde farklılık gösterebilir.
- Object Detection sabit `640×640×3` (batch 1) kullanır; Scene Text OCR `640`, `960`, `1280` ve `1920` kare girişleri (batch 1) destekler, `PP-OCRv5` tanıyıcı sabit `[48, 320, 3, 8]` boyutundadır.
- MATLAB R2026a'da PT2 salt tespit `YOLO26x-Text @ 1920 Det Only` hücresi `.cu` kod üretimi sınırına takılır (`~11,6M` satır); **ONNX** (önerilen, `3,4×–10,2×` daha hızlı) veya Full OCR / daha düşük çözünürlük kullanın.
- TensorRT motorları derlendikleri GPU mimarisine bağlıdır; ilk açılış ısınması daha uzun sürer (prototiplemede anında başlangıç için `cuDNN FP32` tercih edin).
- *Start Build* NVIDIA Jetson (Orin SM `8.7`) için çapraz derleme yapar; NVIDIA DRIVE üretilen Simulink modeli üzerinden desteklenir.

## Lisans ve Sorumluluk Reddi

Bu dokümantasyon ve kurulum aracı [MIT Lisansı](LICENSE) ile lisanslanmıştır.  
MATLAB® ve Simulink®, The MathWorks, Inc.'in tescilli ticari markalarıdır. YOLO, Ultralytics Inc.'in ticari markasıdır. NVIDIA®, CUDA®, TensorRT™ ve Jetson™, NVIDIA Corporation'ın ticari markalarıdır. Bu proje bağımsız bir topluluk geliştirme aracıdır.

---

<div align="center">

**Doğukan M. KILINÇ** — [LinkedIn](https://www.linkedin.com/in/dgkilinc/)

</div>
