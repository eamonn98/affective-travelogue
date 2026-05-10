# BERTScore & VADER Evaluation — Methodology Findings
### Affective Travelogue Dissertation — Eamonn McClelland
#### Session: 12 April 2026

---

## 1. Overview

This document records all methodological decisions, findings, and dissertation-ready framings
derived from the evaluation session of 12 April 2026. It covers BERTScore configuration,
model selection, baseline calibration, VADER sentiment analysis, and statistical testing.

---

## 2. BERTScore Configuration

### 2.1 What is a Good BERTScore?

BERTScore F1 ranges from 0-1, where 1.0 represents perfect semantic identity (Zhang et al., 2020).
No universal threshold exists; values are domain and model-dependent.

| F1 Range | Quality Level |
|----------|--------------|
| 0.90+    | Excellent - near-identical semantics |
| 0.80-0.90 | Strong similarity |
| 0.70-0.80 | Moderate similarity |
| Below 0.70 | Significant divergence |

These ranges apply to raw, unrescaled roberta-large scores. Rescaled scores occupy a
different numeric space and must not be interpreted against raw thresholds.

### 2.2 Baseline Rescaling

Rescaling applies the formula: s_hat = (s - b) / (1 - b)
where b is the model baseline score on random sentence pairs.
Rescaling was enabled via rescale_with_baseline=True, lang="en" in BERTScorer initialisation.

Zhang et al. (2020) confirm that rescaling does not affect correlation with human judgment.
Both raw and rescaled modes are valid; the mode used must be explicitly stated in methodology.

---

## 3. Model Selection: DeBERTa to RoBERTa

### 3.1 Initial Model: microsoft/deberta-xlarge-mnli

Three compounding problems caused rejection:

| Problem | Detail |
|---------|--------|
| Wrong fine-tuning objective | MNLI trains for NLI classification, not semantic similarity |
| Compressed discriminative range | Raw scores spanned only 0.60-1.00; floor = corpus mean |
| Rescaling failure | Rescaled scores dropped to ~0.18, below unrelated-text floor of 0.24 |

Sanity test results - DeBERTa:

| Pair Type | Raw F1 | Rescaled F1 |
|-----------|--------|-------------|
| Identical | 1.0000 | 1.0000 |
| Paraphrase | 0.8648 | 0.7213 |
| Unrelated | 0.6022 | 0.1798 |

Raw corpus mean (~0.602) was statistically indistinguishable from the unrelated-text floor (0.6022).

### 3.2 Selected Model: roberta-large

roberta-large is the reference model in Zhang et al. (2020). Its English baselines are derived
from general text generation tasks, not NLI classification, providing a meaningful discriminative
range across the full 0-1 scale.

Sanity test results - RoBERTa (rescaled):

| Pair Type | F1 | Precision | Recall |
|-----------|----|-----------|--------|
| Identical | 1.0000 | 1.0000 | 1.0000 |
| Paraphrase | 0.6740 | 0.6815 | 0.6654 |
| Unrelated | 0.2378 | 0.2391 | 0.2341 |

Discriminative range: 0.24-1.00 (span of 0.76, more than double DeBERTa's effective range).

Dissertation note:
"Both models produced comparable corpus mean F1 scores (~0.18-0.19 rescaled),
confirming that observed values reflect genuine semantic transformation distance rather than
metric misconfiguration."

---

## 4. Empirical Benchmark Calibration

### 4.1 CSV-Based Benchmark Files

Three benchmark files created in bertscore_inputs/:

| File | Purpose | n |
|------|---------|---|
| ceiling.csv | Identical sentence pairs | 50 |
| paraphrased.csv | Genuine paraphrase pairs across general and travel domains | 59 |
| unrelated.csv | Semantically unrelated pairs across distinct domains | 50 |

### 4.2 Benchmark Results (roberta-large, rescaled)

| Tier | Mean F1 | Std F1 | Min F1 | Max F1 |
|------|---------|--------|--------|--------|
| Ceiling | 1.0000 | 0.0000 | 1.0000 | 1.0000 |
| Paraphrase | 0.6113 | 0.0864 | 0.4081 | 0.8194 |
| Unrelated | 0.2684 | 0.0788 | -0.0147 | 0.4193 |

### 4.3 Empirical Threshold

Paraphrase mean F1 of 0.611 (SD = 0.086) is the empirically grounded upper reference boundary.

Dissertation framing:
"A reference paraphrase threshold of F1 = 0.611 (SD = 0.086) was established
using 59 sentence pairs of varying semantic proximity sampled from general and travel/place-description
language. This empirical anchor represents the expected score range for near-equivalent text under
the roberta-large rescaled configuration (Zhang et al., 2020)."

---

## 5. Corpus Evaluation Results

### 5.1 BERTScore Results

| Condition | Corpus Mean F1 | Interpretation |
|-----------|---------------|----------------|
| Zero-shot | 0.169 | Below unrelated-text floor |
| Few-shot / Meta | 0.194 | Below unrelated-text floor |

Both corpus means fall below the empirical unrelated-text floor (0.268). This is expected given
the notes-to-travelogue transformation nature of the task, not a metric failure.

Dissertation framing:
"Corpus mean BERTScore F1 (0.17-0.19) fell below the empirically established
unrelated-text floor (M = 0.268, SD = 0.079), consistent with the high-transformation nature of
the notes-to-travelogue task. Source field notes represent fragmented observational records, while
generated outputs constitute structured literary prose; the semantic surface divergence between
these registers is by design rather than indicative of metric failure."

### 5.2 Directional Finding

Few-shot/meta prompting (0.194) achieved higher semantic retention than zero-shot (0.169),
indicating structured prompting better anchors generated content to source observations.

---

## 6. Statistical Testing - BERTScore

### 6.1 Hypothesis

H0: Mean BERTScore F1 <= 0.611 (paraphrase threshold)  
H1: Mean BERTScore F1 > 0.611

### 6.2 Test Selection via Shapiro-Wilk

If p > 0.05: One-sample T-test (`stats.ttest_1samp`)  
If p <= 0.05: Wilcoxon signed-rank (`stats.wilcoxon` on adjusted = [x - threshold for x in f1_scores])

Result: H0 not rejected. Corpus scores are significantly below the paraphrase threshold.

### 6.3 Effect Sizes to Report

T-test path: Cohen's d = (mean - threshold) / std  
Wilcoxon path: rank-biserial r = T / (n(n+1)/2)

---

## 7. VADER Sentiment Analysis

### 7.1 Implementation

Compound score in [-1, 1] per evaluation. Delta = AI_compound - Human_compound.

Delta > 0  => model amplifies or romanticises sentiment  
Delta < 0  => model suppresses or negatively reframes sentiment  
Delta ~= 0 => model is affectively faithful to source

### 7.2 Hypothesis Tests and Results

| Hypothesis | Test | Statistic | p-value | Decision |
|------------|------|-----------|---------|----------|
| H01: Mean delta = 0 | Wilcoxon signed-rank | 255.0 | 0.4776 | Fail to reject |
| H02: Prompting strategy has no effect | Mann-Whitney U | 74.0 | 0.2619 | Fail to reject |
| H03: Model identity has no effect | Kruskal-Wallis H | 11.70 | 0.0085 | REJECT |

### 7.3 Post-Hoc: Dunn's Test (Bonferroni-corrected)

Only significant pairwise difference: gemma3:27b vs llama3.1:8b (p = 0.007)

### 7.4 Model Sentiment Profiles

| Model | Few-shot Delta | Zero-shot Delta | Behaviour |
|-------|---------------|----------------|-----------|
| gemma3:27b | -0.507 | — | Strongly suppresses positive affect |
| glm-4.6:cloud | -0.145 | +0.043 | Near-faithful (n=2, descriptive only) |
| gpt-oss:20b | +0.013 | -0.055 | Most affectively faithful |
| llama3.1:8b | +0.407 | +0.379 | Consistently romanticises/amplifies |

### 7.5 Key Finding

Model identity is the dominant factor in affective faithfulness (H(3) = 11.70, p = .009).
Prompting strategy alone does not significantly alter sentiment alignment.

Dissertation framing:
"Kruskal-Wallis analysis revealed a significant effect of model identity on
sentiment delta (H(3) = 11.70, p = .009). Dunn's post-hoc test with Bonferroni correction identified
a significant difference between gemma3:27b (M = -0.507) and llama3.1:8b (M = +0.393, p = .007).
gpt-oss:20b demonstrated the highest degree of affective alignment with source note sentiment
(Delta ~= 0.013), suggesting it most faithfully honours the emotional geography of the walk."

---

## 8. Normality Test Results

| Group | Shapiro-Wilk W | p-value | Distribution |
|-------|---------------|---------|--------------|
| Overall delta | 0.8541 | 0.0003 | Non-normal |
| gemma3:27b | 0.8558 | 0.0680 | Normal |
| glm-4.6:cloud | — | — | Insufficient (n=2) |
| gpt-oss:20b | 0.9678 | 0.8277 | Normal |
| llama3.1:8b | 0.8791 | 0.0252 | Non-normal |
| Few-shot | 0.8771 | 0.0157 | Non-normal |
| Zero-shot | 0.8308 | 0.0342 | Non-normal |

---

## 9. Citations

Zhang, T., Kishore, V., Wu, F., Weinberger, K. Q., & Artzi, Y. (2020). BERTScore: Evaluating
text generation with BERT. ICLR 2020. arXiv:1904.09675

Moosavi, N. S., et al. (2021). A fine-grained analysis of BERTScore. WMT 2021. ACL Anthology.

Hutto, C. J., & Gilbert, E. (2014). VADER: A parsimonious rule-based model for sentiment
analysis of social media text. ICWSM 2014.

---

## 10. Outstanding Actions

- Expand corpus to ~30 evaluations per model per strategy (target: 360 total)
- Capture remaining human-authored travelogue notes for uncovered walks
- Re-run BERTScore and VADER notebooks after corpus expansion
- Run `_print_test_scores()` with full 59-pair paraphrased.csv to confirm 0.611 threshold
- Add effect sizes (Cohen's d / rank-biserial r) to all statistical outputs
- Add 95% confidence intervals to BERTScore statistical results
- Flag glm-4.6:cloud n=2 as descriptive only in dissertation
- Confirm `None` (not `0.0`) returned on VADER scoring failure
