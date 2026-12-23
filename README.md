# AfuGörev

**A fast, modern task manager for Windows 10/11.** Native Rust app, 14 languages.

Windows için hızlı ve modern görev yöneticisi. İşlemleri, performansı, geçmişi, hizmetleri, başlangıç uygulamalarını ve ağ bağlantılarını tek pencerede gösterir.

## İndir

[Son sürüm](https://github.com/pirncedark/AfuGorev/releases/latest) sayfasından:

| Dosya | Ne zaman |
| --- | --- |
| `AfuGorev_…_x64-setup.exe` | **Önerilen.** Kurulur, güncellemeleri kendisi alır. |
| `AfuGorev_…_x64.exe` | Kurulumsuz tek dosya. Kendini güncellemez. |

Dosyalar Windows kod imzası taşımaz; SmartScreen uyarısı çıkarsa **Ek bilgi → Yine de çalıştır** deyin. Dosyanın bozulmadığını `SHA256SUMS.txt` ile denetleyebilirsiniz.

## Görev Yöneticisi yerine kullan

1. Kurulum dosyasıyla kurun ve AfuGörev'i açın.
2. **Ayarlar → İzinler** altında ayrıcalıklı hizmeti yükleyin.
3. Aynı yerden **Görev Yöneticisi değiştirmesi**ni açın.

Artık Ctrl+Shift+Esc, Ctrl+Alt+Del → Görev Yöneticisi ve görev çubuğu menüsü AfuGörev'i açar. Aynı anahtarla Windows Görev Yöneticisi'ne geri dönebilirsiniz.

## Güncelleme ve gizlilik

- Güncellemeler yalnızca bu depodaki sürümlerden gelir; imzası doğrulanmayan dosya kurulmaz. Ayarlar'dan kapatılabilir.
- İşlem ve donanım verileri bilgisayarınızda kalır.
- Çekirdek sürücüsü indirme kapalıdır. Bu yüzden CPU sıcaklığı gibi bazı sensörler görünmeyebilir.

## Sorun giderme

- **"Başka bir değiştirme yapılandırılmış" uyarısı:** Process Explorer gibi başka bir program Görev Yöneticisi'nin yerine geçmiş. Önce o programın kendi ayarından bunu geri alın.
- **Hizmet kurulamıyor veya erişim reddedildi:** Yönetici hesabıyla deneyin, güvenlik yazılımının engellemediğini denetleyin.
- **Pencere açılmıyor:** Görev Yöneticisi'ne dönmek için `C:\Program Files\AfuGorev Privileged` klasöründeki `afugorev-taskmgr-recover.exe` dosyasını çalıştırın.
- Çözülmediyse [sorun bildirin](https://github.com/pirncedark/AfuGorev/issues).

## Derleme

Windows, Rust (MSVC), Node.js ve NSIS 3.13 gerekir: `node scripts/build.mjs --installer`

## Lisans

[AGPL-3.0-or-later](LICENSE). Bileşenler ve telif bildirimleri: [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt)
