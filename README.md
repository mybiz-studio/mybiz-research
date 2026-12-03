# MyBiz Research (`mybiz-research`)

> **Part of [MyBiz Studio](https://github.com/mybiz-studio)** — Modular AI Agent Plugins for End-to-End Business & Product Building.

`mybiz-research` adalah plugin riset & validasi bisnis/produk berbasis bukti (*evidence-first*) untuk **Antigravity** (dengan seluruh 8 `skills/` juga kompatibel di Claude Code; catatan: allowlist `tools:` pada `agents/*.md` menggunakan nama tool native Antigravity). Plugin ini dirancang sebagai **Tahap 1** ekosistem **MyBiz Studio** — tidak terbatas pada SaaS, bisa digunakan untuk aplikasi mobile, marketplace, commerce, agency, produk digital, maupun bisnis konvensional/hybrid.

Semua hasil riset otomatis disimpan di folder **`docs/research/<topic-slug>/`** di dalam project tempat plugin dipanggil (agar menjadi *single source of truth* yang siap dilanjutkan ke tahap bisnis berikutnya).

---

## Apa yang Ada di Dalam Plugin Ini?

### 1. 8 Skills Terintegrasi (`skills/`)
- **`research-orchestrator`** *(Entry Point Utama)* — Koordinator workflow 5 fase (*Framing → Parallel Retrieval → Adversarial Red-Teaming → Synthesis → Automated Quality Gate*) dengan verifikasi otomatis (`validate_report.py` & `verify_citations.py`)
- **`deep-research`** *(Sub-Mode / Evidence Backend)* — Pipeline riset teknis/SOTA jangka panjang dengan registry sumber (`sources.jsonl`), bukti (`evidence.jsonl`), verifikasi klaim (`claims.jsonl`), dan skrip Python 3.9+ stdlib
- **`market-research`** *(Sub-Mode Komersial)* — Riset pasar terfokus (TAM/SAM/SOM), audit kompetitor, uji tuntas investor/vendor, dan *downside/contrarian analysis*
- **`research-ops`** *(Sub-Mode Triage Cepat)* — Fact-checking cepat & pemisahan fakta bersumber, inferensi, dan rekomendasi sebelum eskalasi ke riset berat
- **`product-lens`** — 4 diagnostik produk ala YC (*Product Diagnostic, Founder Review, User Journey Audit, ICE Prioritization*)
- **`jobs-to-be-done`** — Analisis alasan pelanggan menyewa atau berhenti berlangganan (*churn*)
- **`mom-test`** — Kerangka validasi non-leading untuk memisahkan *Fake Pain* vs *Real Pain*
- **`monetizing-innovation`** — Validasi *willingness-to-pay* dan desain *pricing/packaging* sebelum membangun produk

### 2. 5 Subagents Spesialis (`agents/`)
1. **`academic-literature-researcher`** — Menggali & memverifikasi jurnal ilmiah (ACM, IEEE, ScienceDirect, Springer, OpenAlex, Crossref)
2. **`market-competitor-analyst`** — Mengaudit data pasar, harga & keluhan *churn* kompetitor, serta risiko API/regulasi
3. **`community-pain-miner`** — Memetakan workflow nyata & *workaround* dari komunitas/review (memisahkan *Fake Pain* vs *Real Pain*)
4. **`devils-advocate-critic`** — Gerbang *red-team* anti-*sycophancy* (*pre-mortem*, cek *unit economics*, vonis `GO / PIVOT / NO-GO`)
5. **`research-report-synthesizer`** — Menyusun laporan akhir + rencana eksperimen validasi 14 hari ala *Mom Test*

### 3. Scoped Rules (`rules/AGENTS.md`)
Aturan hanya aktif saat menjalankan workflow riset/validasi bisnis (tidak mengganggu sesi coding biasa), menegakkan:
- Anti-*sycophancy* (membantah asumsi lemah berbasis data)
- Pemisahan label `[Fakta Ilmiah / Jurnal]`, `[Data Pasar / Komunitas]`, dan `[Estimasi / Hipotesis]`
- Output otomatis tersimpan ke `<workspace-root>/docs/research/<topic-slug>/`

### 4. MCP Servers (`mcp_config.json` & `mcp_config.optional.json`)
- **Core Zero-Auth MCP (`mybiz-research-core` — aktif otomatis via `mcp_config.json`, 0 API key, Python 3.9+ stdlib only):**
  - `search_academic_papers` — Pencarian jurnal ilmiah di **OpenAlex** (filter tahun, minimum sitasi, open-access)
  - `verify_doi` — Verifikasi DOI resmi via **Crossref** (anti-halusinasi sitasi)
  - `search_hackernews` — Mining *pain point* founder/tech di **Hacker News (Algolia API)**
  - `search_reddit_public` — Pencarian thread komunitas **Reddit** publik (JSON dengan fallback Atom/RSS)
  - `fetch_webpage_markdown` — Fetch halaman web statis (pricing/docs) ke Markdown bersih dengan proteksi SSRF
  - *(Catatan Windows: pastikan `python3` tersedia di `PATH`, atau arahkan `command` di `mcp_config.json` lokal ke `python`.)*
- **Optional Tier 2 BYOK MCPs (`mcp_config.optional.json` — opt-in untuk power user):**
  Template siap pakai untuk disalin ke `~/.gemini/config/mcp_config.json` jika Anda memiliki API key:
  - **Exa (`mybiz-exa`)** — *Neural/semantic search* untuk laporan industri & kompetitor serupa
  - **Firecrawl (`mybiz-firecrawl`)** — Scraping halaman pricing/docs berbasis JS ke Markdown
  - **Apify (`mybiz-apify`)** — Mining review bintang 1/2 dari **Google Play, App Store, Google Maps, G2, Trustpilot, TikTok** (sangat efektif untuk pasar Indonesia/SEA)
  - **Tavily (`mybiz-tavily`)** — Real-time web search & content extraction

---

## Konvensi Output di Project (`docs/`)

Saat dijalankan di dalam project aktif, plugin menulis ke:

```text
<project-root>/
└── docs/
    └── research/
        └── <topic-slug>/
            ├── notes/
            │   ├── 01-academic-literature.md
            │   ├── 02-market-competitors.md
            │   ├── 03-community-pains.md
            │   └── 04-red-team-critique.md
            ├── sources.jsonl
            ├── evidence.jsonl
            ├── claims.jsonl
            └── report.md
```

Jika dipanggil tanpa project/workspace aktif, output otomatis *fallback* ke `~/.gemini/antigravity/scratch/docs/research/<topic-slug>/`.

---

## Instalasi

### Prasyarat
- **Git** (untuk clone & update otomatis)
- **Python 3.9+** (`python3` di macOS/Linux atau `python` di Windows) — dibutuhkan untuk MCP core (`mybiz-research-core`) dan skrip verifikasi `deep-research`. Tidak perlu `pip install`.

---

### Pilih Mode Instalasi: Global vs Project-Scoped

| Aspek | **Global Installation** *(Rekomendasi)* | **Project-Scoped Installation** |
| :--- | :--- | :--- |
| **Lokasi Folder** | `~/.gemini/config/plugins/mybiz-research` | `<folder-project-anda>/.agents/plugins/mybiz-research` |
| **Aktif di Mana?** | Otomatis aktif di **SEMUA** project di komputer Anda | Hanya aktif saat membuka **1 project** tersebut |
| **Cocok untuk** | Pemakaian pribadi (cukup install sekali) | Repo tim (ingin semua anggota tim memakai plugin yang sama) |
| **Ikut Git Project?** | Tidak (tersimpan di home directory lokal) | Opsional (bisa di-commit atau masuk `.gitignore`) |
| **Perlu `cd` ke project dulu?** | **Tidak** (bisa dijalankan dari folder mana saja) | **Wajib `cd` ke root folder project Anda dulu** |

> **Bingung pilih yang mana?** Pilih **Global** kalau untuk pemakaian sendiri — cukup install 1 kali dan langsung bisa dipakai di semua workspace.

---

### Opsi 1 — Instalasi Interaktif (Dipandu Pilihan `[1]` / `[2]`)

Jalankan perintah di bawah, lalu ketik `1` (Global) atau `2` (Project-Scoped) saat diminta:

**macOS / Linux / WSL / Git Bash:**
```bash
curl -fsSL https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.ps1 | iex
```

---

### Opsi 2 — Langsung Install Mode **Global** (Tanpa Prompt)

Bisa dijalankan dari folder mana saja. Plugin dipasang ke `~/.gemini/config/plugins/mybiz-research`:

**macOS / Linux / WSL / Git Bash:**
```bash
curl -fsSL https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.sh | bash -s -- global
```

**Windows (PowerShell):**
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.ps1))) -Scope global -NonInteractive
```

---

### Opsi 3 — Langsung Install Mode **Project-Scoped** (Khusus 1 Project)

**Penting:** pindah (`cd`) dulu ke root folder project target Anda, baru jalankan installer. Plugin dipasang ke `<project-anda>/.agents/plugins/mybiz-research`:

**macOS / Linux / WSL / Git Bash:**
```bash
cd /path/ke/project-anda
curl -fsSL https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.sh | bash -s -- project
```

**Windows (PowerShell):**
```powershell
cd C:\path\ke\project-anda
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.ps1))) -Scope project -NonInteractive
```

---

### Verifikasi Setelah Terpasang

1. **Reload / buka ulang** Antigravity jika plugin belum langsung muncul.
2. Buka halaman **Customizations → Plugins** — pastikan **MyBiz Research** aktif.
3. Buka **Additional Options (`...`) → MCP Servers** — pastikan `mybiz-research-core` berstatus terhubung (5 tools: `search_academic_papers`, `verify_doi`, `search_hackernews`, `search_reddit_public`, `fetch_webpage_markdown`).

---

### Mengaktifkan MCP Opsional Tier 2 (Exa, Firecrawl, Apify, Tavily)

MCP Tier 2 bersifat **opsional** dan butuh API key masing-masing. Untuk mengaktifkannya:
1. Buka file [mcp_config.optional.json](./mcp_config.optional.json).
2. Salin **hanya** blok server yang ingin Anda pakai ke konfigurasi global Anda di `~/.gemini/config/mcp_config.json`.
3. Ganti placeholder `YOUR_*_API_KEY` dengan API key asli Anda.

---

### Update & Uninstall

**Update ke versi terbaru** (jalankan ulang installer dengan mode yang sama, atau `git pull` langsung):
```bash
# Jika install Global:
git -C ~/.gemini/config/plugins/mybiz-research pull --rebase

# Jika install Project-Scoped (jalankan dari root project):
git -C .agents/plugins/mybiz-research pull --rebase
```

**Uninstall:**
- **Global:**
  ```bash
  # Cara resmi (menghapus file & membersihkan registry)
  agy plugin uninstall mybiz-research

  # Jika perintah di atas menjawab "not found" (plugin dipasang via git clone), hapus foldernya langsung:
  rm -rf ~/.gemini/config/plugins/mybiz-research
  ```
  Alternatif lewat UI: **Customizations → Plugins → MyBiz Research → ⋮ → Uninstall**.
- **Project-Scoped:** Jalankan `rm -rf .agents/plugins/mybiz-research` di root project Anda.
- **Nonaktifkan sementara (tanpa menghapus file):** `agy plugin disable mybiz-research` (aktifkan lagi dengan `agy plugin enable mybiz-research`).

Verifikasi dengan `agy plugin list`.

---

### Troubleshooting: Plugin Project-Scoped Tidak Muncul

Menurut [dokumentasi Antigravity](https://antigravity.google/docs/plugins?tab=ide), plugin project-scoped hanya dibaca dari `.agents/plugins/` di **root workspace yang dibuka**. Jika tidak muncul:
1. Pastikan folder yang dibuka di Antigravity adalah **tepat** folder project tempat `.agents/plugins/mybiz-research` berada (bukan folder induk atau subfolder).
2. **Quit penuh** Antigravity (Cmd+Q / tutup semua jendela), lalu buka lagi — reload biasa kadang belum cukup.
3. Cek validitas plugin: `agy plugin validate --strict .agents/plugins/mybiz-research`.
4. Jika masih belum muncul, gunakan **Install Global** (Opsi 2) — jalur ini yang paling andal.

---

## Roadmap Ekosistem MyBiz Studio

- `mybiz-research` *(v1.0 — tersedia sekarang)*: Research, Academic Grounding, Competitive Audit, Red-Teaming, Mom Test & WTP Pricing (`docs/research/`)
- Modul lanjutan *(rencana di org MyBiz Studio)*: Strategy & Business Model (`docs/strategy/`), Validation Runner (`docs/validation/`), GTM & Launch (`docs/gtm/`).
