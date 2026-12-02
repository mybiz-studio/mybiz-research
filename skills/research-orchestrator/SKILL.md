---
name: research-orchestrator
description: >-
  Multi-agent deep research and business/product idea validation orchestrator
  from MyBiz Studio with strict anti-sycophancy, academic journal grounding,
  market/competitor auditing, community pain mining, and Mom Test validation
  planning. Works for any business or product vertical (SaaS, mobile app,
  marketplace, commerce, agency, consumer, or offline/hybrid business) and
  saves all artifacts to the active project's docs/research/<topic-slug>/
  directory.
---

# MyBiz Research Orchestrator

Orchestrates a **5-phase evidence-first research pipeline** combining academic literature, market/competitor intelligence, community pain mining, adversarial red-teaming, and decision-ready synthesis — reusable across **any** product or business vertical.

## Core Principles

1. **Domain-Agnostic & Studio-Ready:** Designed as Phase 1 of the **MyBiz Studio** lifecycle (`docs/research/` → `docs/validation/` → `docs/strategy/` → `docs/product/`). Never assume SaaS unless the user's brief is specifically SaaS.
2. **Anti-Sycophancy First:** Actively pressure-test the user's hypotheses (target segment, willingness-to-pay, geography wedge, monetization model). Never validate weak unit economics to sound encouraging.
3. **Epistemic Separation:** Tag major claims as `[Fakta Ilmiah / Jurnal]`, `[Data Pasar / Komunitas]`, or `[Estimasi / Hipotesis]`. Never fabricate citations or numbers.
4. **Bundled Skill Stack:**
   - Research rigor: `deep-research`, `research-ops`, `market-research`
   - Validation & business rigor: `product-lens`, `jobs-to-be-done`, `mom-test`, `monetizing-innovation`

---

## Output Directory Resolution (Project-First `docs/`)

Before Phase 1 starts, resolve `OUTPUT_DIR`:
1. **If inside an active project/workspace:** `<workspace-root>/docs/research/<topic-slug>/`
2. **If the user explicitly specified a folder:** use that folder.
3. **If no active workspace exists:** `~/.gemini/antigravity/scratch/docs/research/<topic-slug>/`

Directory layout inside `OUTPUT_DIR`:
```text
docs/research/<topic-slug>/
├── notes/
│   ├── 01-academic-literature.md
│   ├── 02-market-competitors.md
│   ├── 03-community-pains.md
│   └── 04-red-team-critique.md
├── sources.jsonl          # Canonical source registry (optional for quick mode)
├── evidence.jsonl         # Quotes & locators (optional for quick mode)
├── claims.jsonl           # Claim verification ledger (optional for quick mode)
└── report.md              # Final decision-ready report
```

---

## Execution Workflow (5 Phases)

### Phase 1: Framing & Hypothesis Extraction
1. Create `OUTPUT_DIR/notes/`.
2. Extract the user's explicit and implicit assumptions into testable hypotheses (e.g., **H1** Segment monetization/WTP, **H2** GTM geography/channel, **H3** Business model feasibility). Do not accept them blindly.
3. Define scope boundaries, comparison benchmarks (adjacent niches or alternatives), and target language (match the user's language, e.g. Indonesian or English).

### Phase 2: Parallel Retrieval (3 Research Lanes)
Launch the 3 specialist research subagents **in parallel** (using the plugin's bundled agents in `agents/`, or `TypeName: "self"` with their exact instructions if an agent type is unavailable):

1. **Lane A — `academic-literature-researcher`**
   - Scope: Peer-reviewed journals & empirical studies (ACM, IEEE, ScienceDirect, Springer, Google Scholar, OpenAlex/Crossref) relevant to customer psychology, behavior, adoption, retention, burnout, or market economics.
   - Output: `OUTPUT_DIR/notes/01-academic-literature.md`
2. **Lane B — `market-competitor-analyst`**
   - Scope: Quantitative market/industry data, competitor pricing & negative reviews/churn reasons, distribution realities, and platform/regulatory dependencies. Pressure-tests H1–H3 directly.
   - Output: `OUTPUT_DIR/notes/02-market-competitors.md`
3. **Lane C — `community-pain-miner`**
   - Scope: Real workflows, customer complaints, reviews, and manual workarounds from forums, Reddit, app stores, social communities, and local channels. Applies `jobs-to-be-done` & `mom-test` to separate **Fake Pain** vs **Real Pain**.
   - Output: `OUTPUT_DIR/notes/03-community-pains.md`

### Phase 3: Adversarial Red-Teaming (Sequential Anti-Sycophancy Gate)
Invoke **`devils-advocate-critic`** after Lanes A–C finish:
- Read `notes/01..03`.
- Apply `product-lens`, `monetizing-innovation`, and `mom-test` to attack H1–H3 and every candidate idea.
- Check unit economics (`CAC vs LTV`), pricing realism, churn dynamics, distribution bottlenecks, and platform/incumbent "sherlocking" risk.
- If a critical evidence gap blocks a verdict, trigger **at most 1 targeted retrieval round**, then proceed.
- Output: `OUTPUT_DIR/notes/04-red-team-critique.md`

### Phase 4: Synthesis & 14-Day Validation Plan
Invoke **`research-report-synthesizer`** to merge `notes/01..04` into `OUTPUT_DIR/report.md`:
- Executive Summary & Honest Verdict (`GO / PIVOT / NO-GO`) on the initial premise
- Synthesized Academic Evidence (verified studies + product/business implications)
- Economic Reality & Segment Comparison
- Workflow Pain Map (*Fake Pain vs Real Pain*) & Competitor Matrix
- 4–6 Concrete Product/Business Concepts (each with Target Buyer, Wedge/MVP, Pricing & Unit Economics, and a mandatory **Devil's Advocate / Why This Fails** box)
- Top 2 Recommendations + **14-Day Mom Test Validation Plan** (testing real time/money commitments, not compliments)
- Complete Bibliography / References.

### Phase 5: Quality Gate Before Delivery
Verify before responding to the user:
- [ ] All outputs are saved inside `OUTPUT_DIR` (project's `docs/research/<topic-slug>/` when in a workspace).
- [ ] Every academic citation includes real Author, Year, Title, Venue, and verifiable URL/DOI.
- [ ] User assumptions were explicitly tested and challenged where evidence disagrees.
- [ ] Missing local/private data is explicitly labeled as unavailable rather than invented.
- [ ] Summarize key takeaways concisely in chat and link directly to `OUTPUT_DIR/report.md`.
