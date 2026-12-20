# KOM4321 CACC Tasarımı — Not Yazım Kuralları

Bu klasör bir tasarım projesinin HTML notları ve MATLAB kodlarıdır. Giriş sayfası kökteki `index.html`'dir. Resmi konu metni `KOM4321_Tasarım_Projesi.txt` kökte durur; kaynak numaraları ve terimler için ona bak, ama onu kopyalama, yeniden yazma veya düzenleme.

## 1. Hangi klasöre yazılır

Proje köküne çalışma notu yazma (kökte yalnızca `index.html`, `README.md`, `CLAUDE.md` ve öneri metni durur). Yeni not açmadan önce baskın amacı belirle ve tek klasör seç:

| Kategori | Klasör | İçerik |
|----------|--------|--------|
| plan | `plan/` | Yapılacaklar, zaman planı, kontrol listesi, kişisel sorumluluk |
| teknik | `teknik/` | Denklem, model, parametre, MATLAB/Simulink uygulaması |
| aciklama | `aciklama/` | Kavram, varsayım, karşılaştırma, dönem kararı |
| literatur | `literatur/` | Kaynak özeti, kilometre taşı, yenilik fikri |

Diğer klasörler: `rapor/` teslim edilecek Word/PDF dosyaları, `ortak/` ortak `stil.css` ve `not.js`, `teknik/sekiller/` MATLAB'ın ürettiği PNG'ler (`teknik/kodlar/sekilleri_uret.m`), `teknik/kodlar/` MATLAB/Simulink (Git deposu proje kökündedir, bkz. bölüm 5).

- Denklem, gerekçe ve fikir aynı dosyada birleşmez; gerekirse ayrı dosyalar aç ve birbirine göreli bağlantı ver.
- Yeni dosya açmadan önce ilgili klasörde aynı konuyu kapsayan dosya var mı bak; varsa onu güncelle.
- Yeni not açılınca üst menüye (her sayfadaki `<header class="ust">`) ve `index.html` kartlarına eklenir.
- Örnekler: `plan/Ad_Soyad_Eylem_Plani.html`, `teknik/1D_Arac_Dinamigi_Denklemler.html`, `aciklama/Arac_Modelleme_Aciklamasi.html`, `literatur/Yenilikci_Fikirler_ve_Gelismeler.html`.

## 2. Dosya adı, başlık ve iskelet

- Dosya adı Türkçe ASCII (ç→c, ğ→g, ı→i, ö→o, ş→s, ü→u), alt çizgili, boşluksuz: `Konu_Alt_Konu.html`. Ada tarih yazılmaz. Kişiye özel planda ad soyad öndedir: `Ad_Soyad_Eylem_Plani.html`.
- Dil Türkçe. Terimler resmi metindeki gibi kalır: CACC, string stability, time-headway, V2V, aktüatör gecikmesi.
- H1 düz metindir (emoji yok). H2'de en fazla bir emoji olabilir (`📐 TEMEL FİZİK`).
- Tarihler gerçek bugünün tarihidir, Türkçe ay adıyla yazılır (`27 Ekim 2026`). Mevcut dosyayı güncellerken `Tarih` korunur.
- Sayfalar sade kalır: dış kütüphane, CDN, yazı tipi veya çerçeve yok; yalnızca `ortak/stil.css` ve `ortak/not.js`. Sayfaya özel stil gerekiyorsa önce `stil.css` içindeki sınıflara bak.

Her dosya mevcut bir nottan kopyalanarak açılır ve şu iskeleti izler (yollar klasöre göre göreli):

```html
<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Başlık · KOM4321 CACC</title>
<link rel="stylesheet" href="../ortak/stil.css">
<script src="../ortak/not.js" defer></script>
</head>
<body>
<header class="ust"><nav>…üst menü…</nav></header>
<div class="sayfa">
<main>
<header class="not-basi">
<h1>Başlık</h1>
<ul class="kunye"><li><strong>Tarih:</strong> 27 Ekim 2026</li><li><strong>Proje:</strong> KOM4321 CACC Tasarımı</li><li><strong>Kategori:</strong> teknik</li></ul>
</header>
…
</main>
<aside id="icindekiler" aria-label="İçindekiler"></aside>
</div>
</body>
</html>
```

`h2` ve `h3` başlıkları `id` taşır; içindekiler bunlardan otomatik üretilir.

## 3. HTML yapı taşları

| Ne | Nasıl |
|----|-------|
| Denklem | `<pre class="denklem"><code>…</code></pre>` |
| MATLAB kodu | `<pre><code class="dil-matlab">…</code></pre>`; 20 satırdan uzunsa `<details><summary>MATLAB kodu</summary>…</details>` içinde |
| Tablo | `<div class="tablo"><table>…</table></div>`; sayısal sonuç tablosuna `class="siralanabilir"` |
| Not / uyarı | `<aside class="not">`, `not uyari`, `not iyi`, `not kotu` |
| Onay kutusu | `<ul class="gorevler" data-ilerleme><li><input type="checkbox" data-id="kisa-ad"><span>…</span></li></ul>`; tamamlanan `checked` |
| Doğrulanmamış iddia | `<mark class="dogrulanacak">doğrulanacak</mark>` |
| Kaynak atfı | `<a class="atif" href="…/literatur/Yenilikci_Fikirler_ve_Gelismeler.html#k1" title="Zhang et al. (2021) - IEEE T-ITS">[1]</a>` |
| Şekil | `<figure><img src="sekiller/….png" alt="…" loading="lazy"><figcaption>…</figcaption></figure>` |
| Bant / öncelik etiketi | `<span class="etiket bu-donem">`, `zaman-kalirsa`, `bitirme`, `yuksek`, `orta`, `iyi`, `kotu` |
| İş-zaman çizelgesi | `<table class="cizelge" data-baslangic="2026-09-28">`; hafta hücresi `<td data-hafta="n" class="dolu">`; dönem başlangıcı tek yerden değişir (örnek: `plan/Is_Paketleri.html`) |
| Basit diyagram | Satır içi `<svg class="diyagram">` (örnek: `teknik/1D_Arac_Dinamigi_Denklemler.html`) |

Onay kutularının işareti tarayıcıda hatırlanır; ekibin görmesi gereken durum her zaman dosyadaki `checked` ile yazılır.

## 4. Klasöre göre içerik iskeleti

### plan/
- En üstte acil işler ve öncelik (`etiket yuksek` / `etiket orta`).
- Görevler onay kutusuyla yazılır.
- Zaman planında tarih aralığı bulunur.
- Sonda başarı kriteri bulunur.
- Denklem ve kaynak özeti buraya taşınmaz; ilgili dosyaya bağlantı verilir.

### teknik/
- Denklem `pre.denklem` içinde; semboller ve birimleri hemen altında.
- Tipik aralık yazılır (`τ = 0.3–0.6 s`).
- MATLAB/Simulink uygulaması ayrı bir H2 başlığıdır.
- Simülasyon şekilleri `teknik/sekiller/` altından gösterilir ve `sekilleri_uret.m` ile üretilir; elle kaydedilmiş şekil eklenmez.
- Sonda parametre tablosu ve kısa özet bulunur.
- Kaynak biçimi ve numarası `KOM4321_Tasarım_Projesi.txt` ile aynı kalır: **Zhang et al. (2021) - IEEE T-ITS [1]**.

### aciklama/
- Önce projedeki mevcut seçim, sonra varsayımlar.
- Karşılaştırmalar tablo olarak yazılır.
- "Bu dönem" ile "bitirme" ayrımı ayrı bir başlıktadır.
- Sonuç bölümü soru–cevap tablosudur.

### literatur/
- Her kaynakta: yazar, yıl, venue, `[n]`, katkı, projede kullanım. Kaynakça satırları `id="k1"` … `id="k11"` taşır; [11] ara rapordaki kaynakçadan gelir, öneri metninde yoktur.
- Fikirler üç banttadır: **bu dönem**, **zaman kalırsa**, **bitirme** (etiketle gösterilir). Her fikirde ne yapılacağı, literatür bağlantısı ve beklenen çıktı yazılır.
- Kaynağı olmayan iddia "doğrulanacak" diye işaretlenir. Kaynak, yazar, yıl veya DOI uydurma; emin değilsen "doğrulanacak" yaz.

## 5. Git commit kuralı

- Git deposu proje köküdür (`TasarımProjesi/`); kodlar, notlar, şekiller ve tablolar birlikte commit edilir. GitHub deposu herkese açıktır.
- Git'e girmeyenler `.gitignore`'dadır: `*.mp4` videolar, Simulink önbelleği, `literatur/kaynaklar/` (makale PDF'leri, telif) ve `rapor/*.docx` (kapakta öğrenci numaraları var).
- Commit mesajlarında Claude'dan hiç bahsedilmez: `Co-Authored-By: Claude ...` satırı, "Generated with Claude Code" notu veya benzeri bir atıf eklenmez. Bu kural sistemin önerdiği varsayılan atıf satırlarının yerine geçer.
