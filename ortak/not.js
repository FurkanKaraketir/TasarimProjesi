// KOM4321 CACC Tasarımı - ortak not betiği (bağımlılık yok, çevrimdışı çalışır)
(function () {
  "use strict";
  const sayfaAnahtari = "kom4321:" + location.pathname.split("/").slice(-2).join("/");

  // 1. İçindekiler: h2 ve h3 başlıklarından üretilir
  const icindekiler = document.getElementById("icindekiler");
  const basliklar = [...document.querySelectorAll("main h2[id], main h3[id]")];
  if (icindekiler && basliklar.length > 2) {
    const kok = document.createElement("ol");
    let altListe = null;
    for (const b of basliklar) {
      const li = document.createElement("li");
      const a = document.createElement("a");
      a.href = "#" + b.id;
      a.textContent = b.dataset.kisa || b.textContent.replace("#", "").trim();
      li.append(a);
      if (b.tagName === "H2") {
        kok.append(li);
        altListe = null;
      } else {
        if (!altListe) {
          altListe = document.createElement("ol");
          (kok.lastElementChild || kok).append(altListe);
        }
        altListe.append(li);
      }
    }
    icindekiler.innerHTML = "<h2>İçindekiler</h2>";
    icindekiler.append(kok);

    // Okunan bölümü vurgula
    const baglantilar = new Map([...icindekiler.querySelectorAll("a")].map((a) => [a.hash.slice(1), a]));
    const gozcu = new IntersectionObserver(
      (girdiler) => {
        for (const g of girdiler) {
          if (!g.isIntersecting) continue;
          icindekiler.querySelectorAll("a.etkin").forEach((a) => a.classList.remove("etkin"));
          baglantilar.get(g.target.id)?.classList.add("etkin");
        }
      },
      { rootMargin: "0px 0px -75% 0px" }
    );
    basliklar.forEach((b) => gozcu.observe(b));
  } else if (icindekiler) {
    icindekiler.remove();
  }

  // 2. Kod bloklarına kopyala düğmesi
  for (const pre of document.querySelectorAll("pre")) {
    const dugme = document.createElement("button");
    dugme.type = "button";
    dugme.className = "kopyala";
    dugme.textContent = "Kopyala";
    dugme.addEventListener("click", async () => {
      const metin = (pre.querySelector("code") || pre).innerText;
      try {
        await navigator.clipboard.writeText(metin);
        dugme.textContent = "Kopyalandı";
      } catch {
        dugme.textContent = "Kopyalanamadı";
      }
      setTimeout(() => (dugme.textContent = "Kopyala"), 1500);
    });
    pre.append(dugme);
  }

  // 3. Onay kutuları tarayıcıda hatırlanır (yalnızca bu bilgisayarda)
  const kutular = [...document.querySelectorAll("ul.gorevler input[type=checkbox]")];
  const kayitli = JSON.parse(localStorage.getItem(sayfaAnahtari) || "{}");
  kutular.forEach((k, i) => {
    const anahtar = k.dataset.id || String(i);
    if (anahtar in kayitli) k.checked = kayitli[anahtar];
    k.addEventListener("change", () => {
      kayitli[anahtar] = k.checked;
      localStorage.setItem(sayfaAnahtari, JSON.stringify(kayitli));
      ilerlemeyiGuncelle();
    });
  });
  function ilerlemeyiGuncelle() {
    for (const liste of document.querySelectorAll("ul.gorevler[data-ilerleme]")) {
      const hepsi = liste.querySelectorAll("input[type=checkbox]");
      const biten = liste.querySelectorAll("input[type=checkbox]:checked");
      let cubuk = liste.previousElementSibling;
      if (!cubuk || !cubuk.classList.contains("ilerleme")) {
        cubuk = document.createElement("div");
        cubuk.className = "ilerleme";
        cubuk.innerHTML = "<progress></progress><span></span>";
        liste.before(cubuk);
      }
      cubuk.querySelector("progress").max = hepsi.length;
      cubuk.querySelector("progress").value = biten.length;
      cubuk.querySelector("span").textContent = `${biten.length} / ${hepsi.length} tamam`;
    }
  }
  ilerlemeyiGuncelle();

  // 4. "doğrulanacak" sayacı başlıkta gösterilir
  const dogrulanacak = document.querySelectorAll("mark.dogrulanacak").length;
  const kunye = document.querySelector(".kunye");
  if (kunye && dogrulanacak) {
    const li = document.createElement("li");
    li.innerHTML = `<strong>${dogrulanacak}</strong> doğrulanacak madde`;
    li.title = "Kaynağı henüz kontrol edilmemiş iddialar";
    kunye.append(li);
  }

  // 5. Sıralanabilir tablolar: başlığa tıkla
  for (const tablo of document.querySelectorAll("table.siralanabilir")) {
    const govde = tablo.tBodies[0];
    [...tablo.tHead.rows[0].cells].forEach((th, sutun) => {
      th.tabIndex = 0;
      const sirala = () => {
        const artan = th.getAttribute("aria-sort") !== "ascending";
        tablo.querySelectorAll("th").forEach((x) => x.removeAttribute("aria-sort"));
        th.setAttribute("aria-sort", artan ? "ascending" : "descending");
        const deger = (tr) => {
          const m = tr.cells[sutun].textContent.trim();
          const s = parseFloat(m.replace(",", "."));
          return isNaN(s) ? m : s;
        };
        const satirlar = [...govde.rows].sort((a, b) => {
          const x = deger(a), y = deger(b);
          const f = typeof x === "number" && typeof y === "number" ? x - y : String(x).localeCompare(String(y), "tr");
          return artan ? f : -f;
        });
        govde.append(...satirlar);
      };
      th.addEventListener("click", sirala);
      th.addEventListener("keydown", (e) => (e.key === "Enter" || e.key === " ") && (e.preventDefault(), sirala()));
    });
  }

  // 6. Eksik şekil: yer tutucu göster
  for (const img of document.querySelectorAll("figure img")) {
    const isaretle = () => img.closest("figure").classList.add("yok");
    if (img.complete && img.naturalWidth === 0) isaretle();
    else img.addEventListener("error", isaretle);
  }

  // 7. Geri sayım: <div class="geri-sayim" data-hedef="2026-11-30T10:00:00+03:00">
  for (const kutu of document.querySelectorAll(".geri-sayim[data-hedef]")) {
    const hedef = new Date(kutu.dataset.hedef);
    const ciz = () => {
      let kalan = Math.max(0, hedef - Date.now());
      const parca = [["gün", 864e5], ["saat", 36e5], ["dakika", 6e4]].map(([ad, ms]) => {
        const n = Math.floor(kalan / ms);
        kalan -= n * ms;
        return `<div><b>${n}</b><span>${ad}</span></div>`;
      });
      kutu.innerHTML = hedef > Date.now() ? parca.join("") : "<div><b>Süre doldu</b></div>";
    };
    ciz();
    setInterval(ciz, 30e3);
  }

  // 8. İş-zaman çizelgesi: <table class="cizelge" data-baslangic="YYYY-AA-GG">
  //    Hafta tarihlerini yazar, geçerli haftayı vurgular, geçmiş haftaları soldurur.
  for (const tablo of document.querySelectorAll("table.cizelge[data-baslangic]")) {
    const baslangic = new Date(tablo.dataset.baslangic + "T00:00:00");
    const gun = (d) => d.toLocaleDateString("tr-TR", { day: "numeric", month: "short" });
    for (const th of tablo.querySelectorAll("th[data-hafta]")) {
      const d = new Date(baslangic);
      d.setDate(d.getDate() + 7 * (th.dataset.hafta - 1));
      th.insertAdjacentHTML("beforeend", `<small>${gun(d)}</small>`);
    }
    const hafta = Math.floor((Date.now() - baslangic) / 6048e5) + 1;
    tablo.querySelectorAll("[data-hafta]").forEach((h) => {
      const n = Number(h.dataset.hafta);
      if (n === hafta) h.classList.add("bu-hafta");
      if (n < hafta && h.classList.contains("dolu")) h.classList.add("gecmis");
    });
    const etiket = document.getElementById("bu-hafta");
    if (etiket) {
      const bas = new Date(baslangic);
      bas.setDate(bas.getDate() + 7 * (hafta - 1));
      const son = new Date(bas);
      son.setDate(son.getDate() + 6);
      etiket.textContent = hafta >= 1 && hafta <= 14 ? `${hafta}. hafta (${gun(bas)} – ${gun(son)})` : "dönem dışında";
    }
  }

  // 9. Yazdırırken açılır blokları aç
  window.addEventListener("beforeprint", () => {
    document.querySelectorAll("details:not([open])").forEach((d) => {
      d.dataset.kapali = "1";
      d.open = true;
    });
  });
  window.addEventListener("afterprint", () => {
    document.querySelectorAll("details[data-kapali]").forEach((d) => {
      d.open = false;
      delete d.dataset.kapali;
    });
  });
})();
