---
name: llm-hallucination-citation-grounding
description: >-
  Use when: Deploying assistants in legal, medical, financial, compliance, or enterprise support domains where fabricated facts are unacceptable. Reduces factual hallucinations in LLM outputs using strict evidence-only prompting, inline span citations, automated claim-level faithfulness verification, and calibrated abstention. Produces: Closed-book grounding prompt with explicit abstention and conflict rules. | Kích hoạt khi cần: Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác - Giảm ảo giác thông tin trong đầu ra LLM bằng kỹ thuật chỉ trả lời từ bằng chứng, trích dẫn đoạn nội dòng, kiểm chứng độ trung thực cấp mệnh đề và từ chối khi thiếu dữ liệu..
---

# Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations (Neo câu trả lời LLM vào bằng chứng truy xuất để giảm ảo giác)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** AI, LLM & Agent Engineering | **Repository:** `vbc-official/llm-hallucination-citation-grounding`
> **VI Summary:** Giảm ảo giác thông tin trong đầu ra LLM bằng kỹ thuật chỉ trả lời từ bằng chứng, trích dẫn đoạn nội dòng, kiểm chứng độ trung thực cấp mệnh đề và từ chối khi thiếu dữ liệu.

## 1. When to Use / Khi nào kích hoạt
- Deploying assistants in legal, medical, financial, compliance, or enterprise support domains where fabricated facts are unacceptable.
- Fixing a RAG assistant that blends retrieved facts with unverified pre-trained memory.
- Building an automated post-generation verification gate that catches unsupported claims before showing them to users.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Explicitly authorize and reward abstention ('Not found in the provided sources') over guessing.
- Bind every factual claim to a specific retrieved source ID (`[C1]`, `[C2]`) so claims are auditable.
- Verify faithfulness at the atomic-claim level rather than trusting overall answer fluency.
- Separate retrieved-evidence synthesis from general world knowledge whenever strict grounding is required.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Retrieved Evidence Set** | Ranked source chunks with unique IDs, titles, URLs, and timestamps. |
| **Grounding Strictness** | Closed-book (strictly sources only) vs. hybrid (sources + clearly labeled general context). |
| **Abstention Policy** | Exact fallback message or escalation path when evidence is missing or conflicting. |
| **Latency Budget** | Whether post-generation claim verification runs inline (sync) or offline (async audit). |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Faithfulness Metric: `Faithfulness = Supported_Claims / Total_Claims` (target >= 0.95 for high-trust enterprise RAG).
- Citation Integrity Rule: Any response containing a nonexistent citation ID (for example, `[C9]` when only 5 chunks were provided) must be rejected or stripped.
- URL/ID Allowlist Rule: Never allow the model to output a URL, SKU, or case ID unless it appears verbatim in retrieved evidence or tool output.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Telling the model 'be helpful and accurate' without explicitly giving it permission to say 'I do not have enough information'.
- [!] Checking only whether the final answer is 'plausible' rather than verifying whether it is entailed by the retrieved chunks.
- [!] Attaching a list of source links at the bottom of the response without per-claim inline mapping.

### Verification Checklist
- [ ] Closed-book grounding prompt with explicit abstention and conflict rules.
- [ ] Programmatic citation-ID and URL allowlist validator.
- [ ] Claim-level faithfulness verifier (inline or async audit).
- [ ] Unanswerable-query eval slice measuring hallucination vs. false-refusal rates.
