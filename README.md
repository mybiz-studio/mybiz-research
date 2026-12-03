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

### Linux / macOS / WSL / Git Bash
```bash
curl -fsSL https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.sh | bash
# Atau non-interaktif (global / project):
curl -fsSL https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.sh | bash -s -- global --non-interactive
```

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/mybiz-studio/mybiz-research/main/install.ps1 | iex
```

Pilih mode:
- **[1] Global** → `~/.gemini/config/plugins/mybiz-research` (aktif di semua project)
- **[2] Project-Scoped** → `.agents/plugins/mybiz-research` (khusus repo project saat ini)

Setelah terpasang, **restart / reload** Antigravity agar plugin muncul di halaman Customizations.

---

## Roadmap Ekosistem MyBiz Studio

- `mybiz-research` *(v1.0 — tersedia sekarang)*: Research, Academic Grounding, Competitive Audit, Red-Teaming, Mom Test & WTP Pricing (`docs/research/`)
- Modul lanjutan *(rencana di org MyBiz Studio)*: Strategy & Business Model (`docs/strategy/`), Validation Runner (`docs/validation/`), GTM & Launch (`docs/gtm/`).
