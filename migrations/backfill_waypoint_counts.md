# Migration: Backfill `human_waypoint_count` and `ai_paragraph_count` on Evaluation nodes

## Context

`human_waypoint_count` and `ai_paragraph_count` were added to `Evaluation` nodes to detect
when the AI generated a different number of paragraphs than the human recorded waypoints.
Existing `Evaluation` nodes were created before these fields existed and will have them as
`null`, which suppresses the mismatch warning on the frontend.

This migration derives the values from the text already stored on each `Evaluation` node:

| Field | Source | Logic |
|---|---|---|
| `human_waypoint_count` | `e.human_journal` | Count non-empty paragraphs split by `\n\n` |
| `ai_paragraph_count` | `e.ai_travelogue` | Count non-empty paragraphs split by `\n\n`; if that yields ≤ 1, fall back to `\n` |

This mirrors `_get_human_notes()` and `_split_ai_paragraphs()` in
`backend/api/evaluate.py` exactly.

---

## Step 1 — Inspect affected nodes

Run this first to see how many `Evaluation` nodes are missing the new fields:

```cypher
MATCH (t:Travelogue)-[:HAS_EVALUATION]->(e:Evaluation)
WHERE e.human_waypoint_count IS NULL OR e.ai_paragraph_count IS NULL
RETURN count(e) AS missing_count
```

To review the raw data before patching:

```cypher
MATCH (t:Travelogue)-[:HAS_EVALUATION]->(e:Evaluation)
WHERE e.human_waypoint_count IS NULL OR e.ai_paragraph_count IS NULL
RETURN
    t.id                        AS travelogue_id,
    e.created_at                AS evaluated_at,
    left(e.human_journal, 120)  AS human_journal_preview,
    left(e.ai_travelogue,  120) AS ai_travelogue_preview
ORDER BY e.created_at DESC
```

---

## Step 2 — Backfill (main migration)

The query below handles both the double-newline and the single-newline fallback in a
single pass. It uses the same paragraph-splitting strategy as the backend.

```cypher
// ── Backfill human_waypoint_count and ai_paragraph_count ──────────────────
MATCH (t:Travelogue)-[:HAS_EVALUATION]->(e:Evaluation)
WHERE e.human_waypoint_count IS NULL OR e.ai_paragraph_count IS NULL

WITH e,
     // Human journal: always joined with \n\n in the backend
     [p IN split(e.human_journal, '\n\n') WHERE trim(p) <> ''] AS humanParts,
     // AI travelogue: primary split on \n\n
     [p IN split(e.ai_travelogue, '\n\n') WHERE trim(p) <> ''] AS aiDoubleNewlineParts,
     // AI travelogue: fallback split on \n
     [p IN split(e.ai_travelogue, '\n')   WHERE trim(p) <> ''] AS aiSingleNewlineParts

WITH e,
     humanParts,
     // Mirror Python: use double-newline parts unless they yield <= 1 paragraph
     CASE
         WHEN size([p IN split(e.ai_travelogue, '\n\n') WHERE trim(p) <> '']) > 1
         THEN [p IN split(e.ai_travelogue, '\n\n') WHERE trim(p) <> '']
         ELSE [p IN split(e.ai_travelogue, '\n')   WHERE trim(p) <> '']
     END AS aiParts

SET e.human_waypoint_count = size(humanParts),
    e.ai_paragraph_count   = size(aiParts)

RETURN
    count(e)                      AS nodes_updated,
    collect(DISTINCT size(humanParts))[0..10] AS sample_human_counts,
    collect(DISTINCT size(aiParts))[0..10]    AS sample_ai_counts
```

---

## Step 3 — Verify

Confirm no nodes remain unpatched:

```cypher
MATCH (t:Travelogue)-[:HAS_EVALUATION]->(e:Evaluation)
WHERE e.human_waypoint_count IS NULL OR e.ai_paragraph_count IS NULL
RETURN count(e) AS still_missing
// Expected: 0
```

Review mismatches that will now surface as warnings in the frontend:

```cypher
MATCH (t:Travelogue)-[:HAS_EVALUATION]->(e:Evaluation)
WHERE e.human_waypoint_count <> e.ai_paragraph_count
RETURN
    t.id                       AS travelogue_id,
    e.human_waypoint_count     AS human_waypoints,
    e.ai_paragraph_count       AS ai_paragraphs,
    e.human_waypoint_count - e.ai_paragraph_count AS delta,
    e.created_at               AS evaluated_at
ORDER BY abs(e.human_waypoint_count - e.ai_paragraph_count) DESC
```

---

## Notes

- **Safe to re-run.** The `WHERE ... IS NULL` guard means already-patched nodes are skipped
  on subsequent runs.
- **Old evaluations won't be re-scored.** This migration only adds the count metadata; it
  does not change `bertscore_f1`, `pair_f1`, or any score fields.
- **Accuracy caveat.** The paragraph counts are derived from stored text, not from the
  original waypoint list. If the human journal stored on the Evaluation node was trimmed or
  modified between evaluation and migration, counts may be off by one. Re-running the
  evaluation via the UI is the only way to get a perfectly authoritative value.
