import csv
from pathlib import Path

import numpy as np
from bert_score import BERTScorer

# Character limit fed to the tokenizer to stay under the 512-token budget
MAX_CHARS = 1800


def load_csv_pairs(filepath: Path) -> list[tuple[str, str]]:
    pairs = []
    with open(filepath, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            ref = row["reference"].strip()
            cand = row["candidate"].strip()
            if ref and cand:
                pairs.append((ref, cand))
    return pairs


def refine_dataset(
    input_csv: str, output_csv: str, f1_threshold, model: str = "roberta-large"
) -> None:
    """
    Evaluates pairs in a CSV, calculates the mean F1 score, and writes a new CSV
    containing only the pairs that scored higher than the supplied F1 threshold.
    """
    input_path = Path(input_csv)
    if not input_path.exists():
        print(f"Error: File not found at {input_path}")
        return

    pairs = load_csv_pairs(input_path)
    if not pairs:
        print(f"Error: No valid pairs found in {input_path}")
        return

    # Truncate strings to the max character limit before encoding
    references = [ref[:MAX_CHARS] for ref, cand in pairs]
    candidates = [cand[:MAX_CHARS] for ref, cand in pairs]

    print(f"Initializing BERTScorer with {model}...")
    scorer = BERTScorer(
        model_type=model,
        device="cpu",
        all_layers=False,
        rescale_with_baseline=True,
        lang="en",
    )

    # Clamp token length to prevent overflow exceptions
    tok = scorer._tokenizer
    if tok.model_max_length > 512:
        tok.model_max_length = 512

    print(f"Scoring {len(pairs)} pairs from {input_csv}...")

    # Batch processing
    P_all, R_all, F1_all = scorer.score(candidates, references, verbose=False)

    # Convert tensor items to standard floats
    f1_values = [float(v.item()) for v in F1_all]
    # mean_f1 = float(np.mean(f1_values))

    # print(f"Mean F1 Score for {input_path.name}: {mean_f1:.4f}")
    print(f"Checking pairing scores are above f1 threshold of {f1_threshold}")
    print("-" * 50)
    print("Pairs scoring and above/below the mean F1:\n")

    refined_rows = []
    for i, (ref, cand) in enumerate(pairs):
        f1 = f1_values[i]
        above = f1 > f1_threshold

        print(f"[F1: {f1:.4f}]\nRef:  {ref}\nCand: {cand}\n")
        refined_rows.append(
            {
                "reference": ref,
                "candidate": cand,
                "f1_score": round(f1, 4),
                "above_f1": above,
            }
        )

    # Write the refined output to a new file
    with open(output_csv, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(
            f, fieldnames=["reference", "candidate", "f1_score", "above_f1"]
        )
        writer.writeheader()
        writer.writerows(refined_rows)

    print(f"Saved {len(refined_rows)} refined pairs to {output_csv}")


if __name__ == "__main__":
    # Refine the 'unrelated' dataset with F1 threshold baseline of 0.15
    refine_dataset(
        input_csv="unrelated.csv",
        output_csv="refined_unrelated.csv",
        model="roberta-large",
        f1_threshold=0.20,
    )

    # Refine the 'paraphrased' dataset with F1 threshold of 0.85
    refine_dataset(
        input_csv="paraphrased.csv",
        output_csv="refined_paraphrased.csv",
        model="roberta-large",
        f1_threshold=0.85,
    )
    pass
