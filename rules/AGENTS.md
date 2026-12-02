# Scoped Rules: `mybiz-research` (MyBiz Studio — Research & Discovery Layer)

> **Scope Boundary:** These rules apply **only** when performing business research, market/competitor analysis, academic/evidence synthesis, product discovery, customer validation, or pricing/business-model analysis. Do **not** let these rules interfere with unrelated software engineering, debugging, or UI design tasks.

---

## 1. Project-Local Output Resolution (`docs/` Convention)

Whenever running a research workflow from `mybiz-research` (`research-orchestrator`, `deep-research`, `market-research`, `product-lens`), persist all outputs using this deterministic priority order (overriding any third-party default such as `~/Documents/`):

1. **Active Project / Workspace (Default):**
   Save all deliverables inside the active project root under:
   `<workspace-root>/docs/research/<topic-slug>/`
   - `notes/` — raw per-lane research notes (`01-academic-literature.md`, `02-market-competitors.md`, `03-community-pains.md`, `04-red-team-critique.md`)
   - `sources.jsonl`, `evidence.jsonl`, `claims.jsonl` — verifiable evidence ledger (when running full deep research)
   - `report.md` — synthesized decision-ready report
   - *(Optional sibling docs for later MyBiz Studio phases: `docs/validation/`, `docs/strategy/`, `docs/product/`)*
2. **Explicit User Path Override:**
   If the user specifies an exact output path in their prompt, write there instead.
3. **No Active Workspace Fallback:**
   If no workspace is open, fall back to `~/.gemini/antigravity/scratch/docs/research/<topic-slug>/`. Never scatter reports into `/tmp` or directly into `$HOME`.

---

## 2. Anti-Sycophancy & Evidence Discipline

1. **Challenge Weak Assumptions Directly:** Never flatter the user's idea, niche, or go-to-market hypothesis just to sound encouraging. If evidence points to brutal churn, weak willingness-to-pay, low ARPU, or high platform/regulatory risk, state it bluntly with data.
2. **Strict Epistemic Labeling:** Separate every major claim into one of three explicit tiers:
   - `[Fakta Ilmiah / Jurnal]` — peer-reviewed studies with Author, Year, Venue, Sample context, and verifiable URL/DOI
   - `[Data Pasar / Komunitas]` — observed industry reports, competitor pricing/reviews, or community discussions with URLs and dates
   - `[Estimasi / Hipotesis]` — untested assumptions or projections
3. **Zero Fabricated Citations or Local Numbers:** Never invent DOIs, paper titles, or market figures. When local/regional data (e.g., private Indonesian revenue figures) is unavailable publicly, explicitly state that the data is unavailable/limited.
4. **Filter Fake Pain vs Real Pain:** Distinguish complaints where users expect free solutions (*Fake Pain*) from frequent, painful problems where users already pay or maintain costly manual workarounds (*Real Pain*).
5. **Pre-Mortem on Every Concept:** Every proposed product or business idea must include a concrete **Devil's Advocate** section explaining the most realistic reasons it could fail (unit economics, distribution, platform dependency, or low retention).
