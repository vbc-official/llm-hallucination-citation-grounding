#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "185",
  "slug": "llm-hallucination-citation-grounding",
  "title": "Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations",
  "description": "Reduces factual hallucinations in LLM outputs using strict evidence-only prompting, inline span citations, automated claim-level faithfulness verification, and calibrated abstention.",
  "category": "AI, LLM & Agent Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Retrieved Evidence Set",
      "detail": "Ranked source chunks with unique IDs, titles, URLs, and timestamps."
    },
    {
      "field": "Grounding Strictness",
      "detail": "Closed-book (strictly sources only) vs. hybrid (sources + clearly labeled general context)."
    },
    {
      "field": "Abstention Policy",
      "detail": "Exact fallback message or escalation path when evidence is missing or conflicting."
    },
    {
      "field": "Latency Budget",
      "detail": "Whether post-generation claim verification runs inline (sync) or offline (async audit)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Enforce Closed-Book Grounding Instructions",
      "actions": [
        "Instruct the model to answer using ONLY the `<evidence>` blocks provided and to state clearly what is missing when evidence is insufficient.",
        "Forbid extrapolating numbers, dates, policy exceptions, or URLs not verbatim in the evidence."
      ]
    },
    {
      "stepTitle": "Require Fine-Grained Inline Citations",
      "actions": [
        "Require `[Cn]` citation tags at the end of every sentence or bullet containing a factual claim.",
        "Validate programmatically that every cited `[Cn]` exists in the retrieved evidence set."
      ]
    },
    {
      "stepTitle": "Handle Conflicting or Stale Evidence Explicitly",
      "actions": [
        "Include `effective_date` or `version` metadata on each evidence chunk.",
        "Instruct the model to surface contradictions between sources rather than silently picking one."
      ]
    },
    {
      "stepTitle": "Run Claim-Level Faithfulness Verification",
      "actions": [
        "Decompose the draft answer into atomic claims (or run an NLI / verifier pass) and check each claim against its cited `[Cn]` chunk.",
        "Strip, rewrite, or flag any claim rated `UNSUPPORTED` or `CONTRADICTED`."
      ]
    },
    {
      "stepTitle": "Measure Groundedness and Abstention Precision",
      "actions": [
        "Test the pipeline on unanswerable queries to measure false-answer rate (hallucination on missing context).",
        "Test on answerable queries to ensure strict grounding does not cause excessive false refusals."
      ]
    }
  ],
  "rules": [
    "Faithfulness Metric: `Faithfulness = Supported_Claims / Total_Claims` (target >= 0.95 for high-trust enterprise RAG).",
    "Citation Integrity Rule: Any response containing a nonexistent citation ID (for example, `[C9]` when only 5 chunks were provided) must be rejected or stripped.",
    "URL/ID Allowlist Rule: Never allow the model to output a URL, SKU, or case ID unless it appears verbatim in retrieved evidence or tool output."
  ],
  "pitfalls": [
    "Telling the model 'be helpful and accurate' without explicitly giving it permission to say 'I do not have enough information'.",
    "Checking only whether the final answer is 'plausible' rather than verifying whether it is entailed by the retrieved chunks.",
    "Attaching a list of source links at the bottom of the response without per-claim inline mapping."
  ],
  "checklist": [
    "Closed-book grounding prompt with explicit abstention and conflict rules.",
    "Programmatic citation-ID and URL allowlist validator.",
    "Claim-level faithfulness verifier (inline or async audit).",
    "Unanswerable-query eval slice measuring hallucination vs. false-refusal rates."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
