<div align="center">

🌐 **Dil / Language:** [🇬🇧 Read in English (ARTICLE_EN.md)](ARTICLE_EN.md) | **🇹🇷 Türkçe**

<br>

<img src="app_icon.png" width="120" height="120" alt="YOLO26 Deployment Studio V2 Logo">

# ONNX ve PyTorch’tan NVIDIA Jetson AGX Orin’e Tek Pencerede: YOLO26 Deployment Studio V2

**Nesne Tespiti (Object Detection) ve Eğik / Türkçe Karakter Destekli İki Aşamalı Sahne Metni Okuma (Scene Text OCR) için MATLAB, Simulink ve GPU Coder Platformu**

![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-e16737)
![GPU Coder](https://img.shields.io/badge/GPU%20Coder-TensorRT%20%7C%20cuDNN-76b900)
![Hedefler](https://img.shields.io/badge/Hedefler-Windows%20%7C%20Jetson%20%7C%20DRIVE-0078d4)
![Sürüm](https://img.shields.io/badge/S%C3%BCr%C3%BCm-v2.0.0-brightgreen)

🇹🇷 **[Ana Sayfa (README_TR.md)](../README_TR.md)** · 📖 **[Kullanım Kılavuzu (TR)](KULLANIM_KILAVUZU.md)** · 📊 **[AGX Orin FPS Raporu](reports/AGX_Orin_YOLO26_Full_FPS_Report.md)** · ⬇️ **[v2.0.0 İndir (Releases)](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)**

</div>

![YOLO26 Deployment Studio V2 Ana Arayüz](screenshots/v2/ui_studio_overview.png)

---

Bir yapay zekâ modelini Python ortamında eğitmek işin ilk yarısıdır; asıl mühendislik mücadelesi o modeli gerçek zamanlı çalışan, kararlı ve düşük gecikmeli bir **C++/CUDA** uygulamasına dönüştürüp gömülü bir GPU üzerinde (örneğin **NVIDIA Jetson AGX Orin** veya **NVIDIA DRIVE**) sahaya indirmektir.

Bu süreci **MATLAB, Simulink ve GPU Coder** ekosistemi içinde tek bir araçta toplamak için geliştirdiğim **YOLO26 Deployment Studio**’nun **v2.0.0** sürümünü açık olarak paylaştım.

v1.0 sürümünde yalnızca COCO nesne tespiti sunan bu çalışma, v2.0 ile birlikte çift görevli (*Dual-Task*) bir platforma dönüştü: hem **Nesne Tespiti (Object Detection)** hem de eğik ve Türkçe karakter destekli **İki Aşamalı Sahne Metni Okuma (Scene Text OCR)** artık aynı arayüzden tek akışla Windows PC, NVIDIA Jetson ve NVIDIA DRIVE hedeflerine derlenebiliyor.

---

## 1. Neden Böyle Bir Araç Geliştirdim?

Modelden gömülü donanıma giden yolda ekiplerin en çok vakit kaybettiği noktalar genellikle aynıdır:

- **Dışa aktarma sürtünmesi:** PyTorch modellerinin GPU Coder uyumlu ONNX veya ExportedProgram (`.pt2`) biçimine sorunsuz dönüştürülmesi
- **Uyumluluk karmaşası:** `TensorRT / cuDNN`, `FP32 / FP16` ve `C++ / C` kurallarının tek tek eşleştirilmesi
- **Çapraz derleme:** NVIDIA Jetson’a SSH üzerinden uzaktan derleme ve bağımlılık yönetimi
- **Simulink kurulumu:** V4L2 kamera yakalama, ön işleme, çıkarım, görselleştirme ve SDL ekran bloğunu içeren modellerin sıfırdan oluşturulması
- **Gerçek ölçüm eksikliği:** Tahmini rakamlar yerine gerçek donanım üzerinde güvenilir FPS ve gecikme ölçümü yapılması

> [!NOTE]
> **YOLO26 Deployment Studio V2**, bu zincirin tamamını yönlendirmeli ve doğrulanmış adımlarla tek bir MATLAB uygulaması (Add-On) içine topluyor.

---

## 2. v2.0 ile Gelen Başlıca Yenilikler

### Çift Görev Seçici (Object Detection + Scene Text OCR)

Sol paneldeki yeni **TASK** seçici sayesinde tek tıkla iki farklı bilgisayarlı görü görevi arasında geçiş yapılabiliyor:

- **Object Detection:** `YOLO26n / s / m / l / x` (COCO 80 sınıf, `640×640` giriş)
- **Scene Text OCR:** `YOLO26n / s / m / l / x-Text OBB` (`640×640`, `960×960`, `1280×1280` ve `1920×1920` çözünürlük seçenekleriyle)

<table>
  <tr>
    <td width="50%" align="center">
      <img src="screenshots/v2/ui_realtime_objdet.png" width="100%" alt="Gerçek Zamanlı Object Detection Sekmesi">
      <br>
      <sub><b>Şekil 1:</b> Object Detection sekmesi — <code>YOLO26n</code> ONNX ile <code>street1.jpg</code> üzerinde 12 gerçek tespit (80,5 ms native).</sub>
    </td>
    <td width="50%" align="center">
      <img src="screenshots/v2/ui_realtime_ocr.png" width="100%" alt="Gerçek Zamanlı 2 Aşamalı Text OCR Sekmesi">
      <br>
      <sub><b>Şekil 2:</b> 2 Aşamalı Scene Text OCR sekmesi — <code>YOLO26n-Text</code> OBB + <code>PP-OCRv5</code> ile 12 kelimenin canlı metin dökümü.</sub>
    </td>
  </tr>
</table>

### İki Aşamalı Sahne Metni OCR Mimarisi (Eğik Metin + Türkçe Destek)

V2’nin en kapsamlı yeniliği olan sahne metni okuma hattı iki aşamadan oluşuyor:

1. **Aşama 1 — Tespit (`YOLO26-Text OBB`):** Sahnedeki yatay veya açılı/eğik metinleri döndürülmüş sınırlayıcı kutularla (*Oriented Bounding Box*) tespit ediyor.
2. **Aşama 2 — Tanıma (`PP-OCRv5`):** Tespit edilen her kelime kırpılıp düzeltiliyor ve 3 parçalı PP-OCRv5 tanıyıcı (`CNN` + özel CUDA **SVTR** kodlayıcı + `CTC` başlığı) ile okunuyor. **838 karakterlik Latin sözlüğü** sayesinde *ğ, ü, ş, ı, ö, ç, İ* dahil tüm Türkçe karakterler yerel olarak tanınıyor ve düşük güvende otomatik 180° yön düzeltmesi uygulanıyor.

| OCR Modu | Aşama 1 (Tespit) | Aşama 2 (Tanıma) | Önerilen Kullanım |
|---|---|---|---|
| **ONNX Full OCR** *(varsayılan)* | `YOLO26-Text` OBB (`dlnetwork`, 9 ham stride haritası) | 3 parçalı `PP-OCRv5` + özel CUDA SVTR (`[48, 320, 3, 8]`) | PC ve AGX Orin’de en yüksek hız ve tam metin okuma |
| **ONNX Det Only** | `YOLO26-Text` OBB (`dlnetwork`) | — | En yüksek FPS metin yeri tespiti (AGX Orin’de `54,56 FPS`) |
| **PT2 Full OCR** | `YOLO26-Text` (`ExportedProgram`) | `PP-OCRv5` (`ExportedProgram`) | PyTorch EXIR karşılaştırma / araştırma |
| **PT2 Det Only** | `YOLO26-Text` (`ExportedProgram`) | — | PyTorch EXIR salt tespit testi |

![Eğik OBB ve Yerel Türkçe Karakterler OCR Demosu](screenshots/v2/demo_ocr_turkish_and_obb.png)

*Şekil 3: Gerçek iki aşamalı OCR çıktıları — solda çok yönlü eğik metin kutuları (OBB), sağda yerel Türkçe diakritikler (`İSTANBUL TÜRKİYE`, `FİGES MÜHENDİSLİK`, `ÖLÇÜM ÇÖZÜMÜ`, `ŞEHİR GÜVENLİĞİ`, `ğüşıöç`).*

---

## 3. Tek Tıkla Jetson & DRIVE Simulink Boru Hatları ve `YOLO26OCR` API

**Generate Jetson Simulink** düğmesi aktif göreve uygun Embedded Coder + GPU Coder Simulink modelini (`YOLO26_Jetson_Auto`, `YOLO26_OCR_Jetson_Auto` veya `YOLO26_TextDet_Jetson_Auto`) otomatik oluşturuyor. Üretilen modellerde V4L2 kamera yakalama, letterbox ön işleme, TensorRT/cuDNN çıkarım, sonuç çizimi, SDL ekran bloğu ve **`CLOCK_MONOTONIC`** tabanlı terminal FPS telemetrisi hazır geliyor.

Aynı iletişim penceresinden **Generic (Orin, Nano, TX2)**, **Xavier** veya **NVIDIA DRIVE** donanım ailesi seçilebiliyor.

![Otomatik Üretilen NVIDIA Jetson Simulink Boru Hatları](screenshots/v2/simulink_jetson_pipelines.png)

*Şekil 4: Tek tıkla üretilen Embedded Coder + GPU Coder Simulink modelleri — üstte Nesne Tespiti (`YOLO26_Jetson_Auto`), altta İki Aşamalı OCR (`YOLO26_OCR_Jetson_Auto`).*

### Arayüz Dışında Kullanım: `YOLO26OCR` MATLAB API

Uygulamayı kuran kullanıcılar OCR motorunu kendi MATLAB betiklerinden yalnızca 4 satırla çağırabilir:

```matlab
ocr = YOLO26OCR(Backend="auto", DetectorInputSize=640);
res = ocr.recognize(imread("ornek_gorsel.png"));
disp(res.FullText);
ocr.visualize(imread("ornek_gorsel.png"), res);
```

---

## 4. NVIDIA Jetson AGX Orin Canlı Performans Sonuçları (131/132 Test)

Teorik tahminler yerine tüm model boyutlarını (`n, s, m, l, x`), tüm çözünürlükleri (`640, 960, 1280, 1920`), her iki formatı (`ONNX` ve PyTorch `.pt2`) ve kütüphaneleri (`TensorRT FP16/FP32`, `cuDNN FP32`) doğrudan **NVIDIA Jetson AGX Orin Developer Kit** üzerinde test ettim.

> [!IMPORTANT]
> **Test ortamı:** AGX Orin (`MAXN`, SM `8.7`, CUDA `11.4`, cuDNN `8.6`, TensorRT `8.5`, OpenCV `4.5.4`), MATLAB **R2026a Update 4**, canlı `/dev/video0` USB kamera (`640×480 @ 30 FPS`), `SDL_VIDEODRIVER=dummy`, ilk ısınma karesi hariç `CLOCK_MONOTONIC` kararlı medyan ölçümleri.
> **Sonuç:** **`131 / 132` (%99,2)** başarı; tüm ONNX kombinasyonlarında **`87 / 87` (%100)** başarı.

![NVIDIA Jetson AGX Orin Simulink Compute FPS Benchmarkları](screenshots/v2/benchmark_agx_orin_fps.png)

*Şekil 5: NVIDIA Jetson AGX Orin üzerinde ölçülen gerçek Simulink Compute FPS sonuçları — solda Object Detection (`640×640`), sağda Tam 2 Aşamalı OCR (`640 → 1920`).*

### En İyi AGX Orin Compute FPS Değerleri

| Görev | En İyi **ONNX** Yapılandırması | En İyi **PT2** Yapılandırması | ONNX / PT2 Hız Farkı |
|---|---|---|---:|
| **Object Detection (`640`)** | **`33,90 FPS`** (`29,50 ms`) — `YOLO26n` TRT FP32 *(cuDNN: `31,10 FPS`, ilk açılış `3,7 s`)* | **`7,78 FPS`** (`128,50 ms`) — `YOLO26n` TRT FP16 | **`3,56× – 10,23×`** |
| **Tam 2 Aşamalı OCR (`640`)** | **`24,82 FPS`** (`40,29 ms`; canlı akış `18,94 FPS`) — `YOLO26n-Text` TRT FP16 | **`7,10 FPS`** (`140,86 ms`; canlı `6,59 FPS`) — `YOLO26n-Text` TRT FP16 | **`3,41× – 7,25×`** |
| **Salt Metin Tespiti (`640`)** | **`54,56 FPS`** (`18,33 ms`; cuDNN canlı `29,99 FPS`, init `7,7 s`) — `YOLO26n-Text` TRT FP16 | **`10,68 FPS`** (`93,66 ms`) — `YOLO26n-Text` cuDNN FP32 | **`5,11× – 6,56×`** |

### Tam OCR Çözünürlük Ölçeklemesi (`640 / 960 / 1280 / 1920` Compute FPS)

| Model | `ONNX TRT FP16` | `ONNX TRT FP32` | `ONNX cuDNN FP32` | `PT2 cuDNN FP32` |
|---|---:|---:|---:|---:|
| **`YOLO26n-Text`** | **24,82** / 20,14 / 14,52 / **8,80** | 24,62 / **20,42** / **14,84** / 8,45 | 19,62 / 17,44 / 13,10 / 7,50 | 5,60 / 4,37 / 3,20 / 1,56 |
| **`YOLO26s-Text`** | 23,42 / **17,19** / **11,63** / **6,45** | **23,55** / 16,24 / 11,27 / 5,99 | 20,66 / 14,67 / 10,32 / 5,39 | 4,20 / 2,88 / 1,89 / 1,20 |
| **`YOLO26m-Text`** | **19,34** / **12,14** / **7,95** / **4,09** | 18,43 / 11,28 / 7,20 / 3,72 | 15,65 / 9,86 / 6,36 / 2,96 | 2,73 / 1,59 / 0,99 / 0,66 |
| **`YOLO26l-Text`** | **17,24** / **10,55** / **6,94** / **3,48** | 16,12 / 9,76 / 6,09 / 3,13 | 14,18 / 8,57 / 5,47 / 2,57 | 2,41 / 1,39 / 0,87 / 0,43 |
| **`YOLO26x-Text`** | **13,77** / **7,57** / **4,89** / **2,50** | 11,96 / 6,63 / 4,18 / 2,07 | 10,31 / 5,65 / 3,40 / 1,59 | 1,47 / 0,85 / 0,52 / 0,29 |

### Pratik Mühendislik Çıkarımları

- **Maksimum kararlı FPS için:** `ONNX + TensorRT (FP16/FP32)` açık ara önde.
- **Hızlı prototipleme için:** `3–8` saniyede anında açılan `ONNX + cuDNN FP32`, TensorRT’ye çok yakın hızları uzun engine-build beklemesi olmadan sunuyor.
- **Küçük ve yoğun metinlerde:** `1280×1280` veya `1920×1920` ONNX TRT FP16 ile AGX Orin’de hâlâ **`8,8 – 14,5 FPS`** bandında tam 2 aşamalı OCR alınabiliyor.
- **Şeffaf kısıt notu:** Matristeki tek istisna, MATLAB R2026a’nın PT2 tarafındaki *`YOLO26x-Text @ 1920 Det Only`* hücresinde karşılaşılan `~11,6M` satırlık `.cu` kod üretim sınırıdır; ONNX kullanıldığında bu sınır yoktur.

---

## 5. Paketleme, Kaynak Koruma ve Tek Tıkla Kurulum

v1.0 sürümünde `~382 MB` olan kurulum paketi, V2’de akıllı başlangıç paketi yapısıyla **`96,5 MB`**’a indirildi:

- **14 Nano başlangıç modeli dahil:** Çevrimdışı anında deneme için `YOLO26n` ObjDet + `YOLO26n-Text` (`640/960/1280/1920` ONNX + `640` PT2) + `PP-OCRv5` hazır geliyor. Daha büyük `s / m / l / x` modelleri ilk seçimde otomatik indirilip dönüştürülüyor.
- **Kaynak koruma (P-code):** Çekirdek arayüz, iş akışı ve orkestrasyon dosyaları (**17 modül**) MATLAB P-code (`.p`) ile korunmuştur. Yalnızca GPU Coder / Simulink’in teknik olarak zorunlu kıldığı 13 codegen çekirdeği, zamanlama başlığı (`yolo26_clock.h`) ve 6 Python dönüşüm betiği okunabilir bırakılmıştır.
- **Boşluklu Add-On yolu koruması:** `MATLAB Add-Ons` altındaki boşluklu yollar ve Windows `cmd.exe` tırnak sorunları otomatik çözüldü; derlemeler güvenli ve boşluksuz bir dizinde (`tempdir\YOLO26_Studio_V2_Work`) yürütülüyor.
- **Tek tıkla ortam kurulumu:** `install_requirements.m` betiği MATLAB sürümü, toolboxlar, MSVC, TensorRT, Python `3.9–3.13` paketleri ve `.mlappinstall` kurulumunu 7 adımda otomatik yönetiyor (boşluklu ve noktalı dosya adlarını destekler).

> [!TIP]
> **v1.0’dan Geçiş Notu:** Daha önce v1.0 sürümünü kurduysanız, yol (path) çakışmasını önlemek için V2’yi kurmadan önce MATLAB **Add-On Manager**’dan eski v1.0 eklentilerini kaldırmanız önerilir.

---

## 6. İndirme, Dokümantasyon ve Kaynaklar

- **GitHub Deposu (EN & TR Dokümantasyon + Raporlar):** [dogukankilinc/YOLO26-MATLAB-Studio](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio)
- **Doğrudan v2.0.0 Kurulum Paketi (`.mlappinstall` — `96,5 MB`):** [releases/tag/v2.0.0](https://github.com/dogukankilinc/YOLO26-MATLAB-Studio/releases/tag/v2.0.0)
- **Türkçe Ana Sayfa:** [README_TR.md](../README_TR.md) · **English Home:** [README.md](../README.md)
- **Türkçe Kullanım Kılavuzu:** [KULLANIM_KILAVUZU.md](KULLANIM_KILAVUZU.md) · **English Manual:** [USER_MANUAL.md](USER_MANUAL.md)
- **Tam AGX Orin FPS Raporu:** [AGX_Orin_YOLO26_Full_FPS_Report.md](reports/AGX_Orin_YOLO26_Full_FPS_Report.md) · [Etkileşimli HTML Rapor](reports/AGX_Orin_YOLO26_Full_FPS_Report.html)
- **İngilizce Makale:** [ARTICLE_EN.md](ARTICLE_EN.md)

Geri bildirimlerinizi, farklı Jetson kartlarındaki test deneyimlerinizi veya yeni özellik önerilerinizi paylaşabilirsiniz.

---

<div align="center">

**Doğukan M. KILINÇ** — [LinkedIn](https://www.linkedin.com/in/dgkilinc/)

*#MATLAB #Simulink #GPUCoder #YOLO26 #NVIDIAJetson #AGXOrin #TensorRT #cuDNN #ComputerVision #OCR #SceneTextRecognition #EdgeAI #EmbeddedAI #DeepLearning #AIoT*

</div>
