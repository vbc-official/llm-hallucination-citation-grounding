<#
.SYNOPSIS
PowerShell runner for standalone skill repository llm-hallucination-citation-grounding.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/llm-hallucination-citation-grounding'
)

$ErrorActionPreference = 'Stop'
$SkillId = '185'
$SkillSlug = 'llm-hallucination-citation-grounding'
$RepoUrl = 'https://github.com/vbc-official/llm-hallucination-citation-grounding.git'

$RequiredInputs = @(
    @{ Field = 'Retrieved Evidence Set'; Detail = 'Ranked source chunks with unique IDs, titles, URLs, and timestamps.' },
    @{ Field = 'Grounding Strictness'; Detail = 'Closed-book (strictly sources only) vs. hybrid (sources + clearly labeled general context).' },
    @{ Field = 'Abstention Policy'; Detail = 'Exact fallback message or escalation path when evidence is missing or conflicting.' },
    @{ Field = 'Latency Budget'; Detail = 'Whether post-generation claim verification runs inline (sync) or offline (async audit).' }
)
$Checklist = @(
    'Closed-book grounding prompt with explicit abstention and conflict rules.',
    'Programmatic citation-ID and URL allowlist validator.',
    'Claim-level faithfulness verifier (inline or async audit).',
    'Unanswerable-query eval slice measuring hallucination vs. false-refusal rates.'
)

$WorkflowSteps = @(
    @{ Step = 'Enforce Closed-Book Grounding Instructions'; Actions = @('Instruct the model to answer using ONLY the `<evidence>` blocks provided and to state clearly what is missing when evidence is insufficient.', 'Forbid extrapolating numbers, dates, policy exceptions, or URLs not verbatim in the evidence.') },
    @{ Step = 'Require Fine-Grained Inline Citations'; Actions = @('Require `[Cn]` citation tags at the end of every sentence or bullet containing a factual claim.', 'Validate programmatically that every cited `[Cn]` exists in the retrieved evidence set.') },
    @{ Step = 'Handle Conflicting or Stale Evidence Explicitly'; Actions = @('Include `effective_date` or `version` metadata on each evidence chunk.', 'Instruct the model to surface contradictions between sources rather than silently picking one.') },
    @{ Step = 'Run Claim-Level Faithfulness Verification'; Actions = @('Decompose the draft answer into atomic claims (or run an NLI / verifier pass) and check each claim against its cited `[Cn]` chunk.', 'Strip, rewrite, or flag any claim rated `UNSUPPORTED` or `CONTRADICTED`.') },
    @{ Step = 'Measure Groundedness and Abstention Precision'; Actions = @('Test the pipeline on unanswerable queries to measure false-answer rate (hallucination on missing context).', 'Test on answerable queries to ensure strict grounding does not cause excessive false refusals.') }
)
$Rules = @(
    'Faithfulness Metric: `Faithfulness = Supported_Claims / Total_Claims` (target >= 0.95 for high-trust enterprise RAG).',
    'Citation Integrity Rule: Any response containing a nonexistent citation ID (for example, `[C9]` when only 5 chunks were provided) must be rejected or stripped.',
    'URL/ID Allowlist Rule: Never allow the model to output a URL, SKU, or case ID unless it appears verbatim in retrieved evidence or tool output.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Grounding LLM Responses in Retrieved Evidence to Cut Hallucinations'
            Category = 'AI, LLM & Agent Engineering'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
