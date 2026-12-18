# Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations (Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác)

> **Category / Danh mục:** AI, LLM & Agent Engineering | **Repository:** `vbc-official/llm-hallucination-citation-grounding` | **License:** MIT

- **EN:** Reduces factual hallucinations in LLM outputs using strict evidence-only prompting, inline span citations, automated claim-level faithfulness verification, and calibrated abstention.
- **VI:** **Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác** - Giảm ảo giác thông tin trong đầu ra LLM bằng kỹ thuật chỉ trả lời từ bằng chứng, trích dẫn đoạn nội dòng, kiểm chứng độ trung thực cấp mệnh đề và từ chối khi thiếu dữ liệu.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations** (**Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Deploying assistants in legal, medical, financial, compliance, or enterprise support domains where fabricated facts are unacceptable.
- Fixing a RAG assistant that blends retrieved facts with unverified pre-trained memory.
- Building an automated post-generation verification gate that catches unsupported claims before showing them to users.

**Sample Prompts (EN / VI):**
- *"Use `llm-hallucination-citation-grounding` to execute Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations for my current project."*
- *"Áp dụng skill `llm-hallucination-citation-grounding` (Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Explicitly authorize and reward abstention ('Not found in the provided sources') over guessing.
- Bind every factual claim to a specific retrieved source ID (`[C1]`, `[C2]`) so claims are auditable.
- Verify faithfulness at the atomic-claim level rather than trusting overall answer fluency.
- Separate retrieved-evidence synthesis from general world knowledge whenever strict grounding is required.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Retrieved Evidence Set** | Ranked source chunks with unique IDs, titles, URLs, and timestamps. |
| **Grounding Strictness** | Closed-book (strictly sources only) vs. hybrid (sources + clearly labeled general context). |
| **Abstention Policy** | Exact fallback message or escalation path when evidence is missing or conflicting. |
| **Latency Budget** | Whether post-generation claim verification runs inline (sync) or offline (async audit). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Retrieved Evidence Set": "<Ranked source chunks with unique IDs, titles, UR>",
  "Grounding Strictness": "<Closed-book (strictly sources only) vs. hybrid (>",
  "Abstention Policy": "<Exact fallback message or escalation path when e>",
  "Latency Budget": "<Whether post-generation claim verification runs >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Enforce Closed-Book Grounding Instructions
  - Instruct the model to answer using ONLY the `<evidence>` blocks provided and to state clearly what is missing when evidence is insufficient.
  - Forbid extrapolating numbers, dates, policy exceptions, or URLs not verbatim in the evidence.

### Step 2: Require Fine-Grained Inline Citations
  - Require `[Cn]` citation tags at the end of every sentence or bullet containing a factual claim.
  - Validate programmatically that every cited `[Cn]` exists in the retrieved evidence set.

### Step 3: Handle Conflicting or Stale Evidence Explicitly
  - Include `effective_date` or `version` metadata on each evidence chunk.
  - Instruct the model to surface contradictions between sources rather than silently picking one.

### Step 4: Run Claim-Level Faithfulness Verification
  - Decompose the draft answer into atomic claims (or run an NLI / verifier pass) and check each claim against its cited `[Cn]` chunk.
  - Strip, rewrite, or flag any claim rated `UNSUPPORTED` or `CONTRADICTED`.

### Step 5: Measure Groundedness and Abstention Precision
  - Test the pipeline on unanswerable queries to measure false-answer rate (hallucination on missing context).
  - Test on answerable queries to ensure strict grounding does not cause excessive false refusals.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Faithfulness Metric: `Faithfulness = Supported_Claims / Total_Claims` (target >= 0.95 for high-trust enterprise RAG).
- Citation Integrity Rule: Any response containing a nonexistent citation ID (for example, `[C9]` when only 5 chunks were provided) must be rejected or stripped.
- URL/ID Allowlist Rule: Never allow the model to output a URL, SKU, or case ID unless it appears verbatim in retrieved evidence or tool output.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Telling the model 'be helpful and accurate' without explicitly giving it permission to say 'I do not have enough information'.
- [!] Checking only whether the final answer is 'plausible' rather than verifying whether it is entailed by the retrieved chunks.
- [!] Attaching a list of source links at the bottom of the response without per-claim inline mapping.

### Verification Checklist
- [ ] Closed-book grounding prompt with explicit abstention and conflict rules.
- [ ] Programmatic citation-ID and URL allowlist validator.
- [ ] Claim-level faithfulness verifier (inline or async audit).
- [ ] Unanswerable-query eval slice measuring hallucination vs. false-refusal rates.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/llm-hallucination-citation-grounding.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\llm-hallucination-citation-grounding` (Windows) or `~/.gemini/config/plugins/llm-hallucination-citation-grounding` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/llm-hallucination-citation-grounding/` into `.agents/skills/llm-hallucination-citation-grounding` or `.claude/skills/llm-hallucination-citation-grounding`.

### Repository Layout / Cấu trúc tệp
```text
llm-hallucination-citation-grounding/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/llm-hallucination-citation-grounding/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
