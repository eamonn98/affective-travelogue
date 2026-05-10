Steps to determine potentially best BERTScore, even using AI text compared with AI text
================

* I duplicated one of my existing walk data files - cruagh-woods-pure-ai.toml
* I generated cypher for all toml files that have no placeholders: uv run walks/generate_cypher.py
* I loaded the cypher into neo4j for cruagh woods (pure ai): `uv run --env-file .env walks/load_walks.py --file cruagh-woods-pure-ai.cypher`
* After loading this, I had the Affective Travelogue webapp generate an AI travelogue using Llama 3.1:8b
* I replaced the human generated text in the scenario I duplicated in cruagh-woods-pure-ai.toml so now we have pure ai generated text
* I removed the cruagh woods AI nodes and relationships from the Neo4j database, then reloaded the data following the second and third steps as before
* Then I went back into the Affective Travelogue webapp and ran a generation step again, using Llama 3.1:8b using a zero shot prompt
 - I repeated this 5 times, to calculate an average baseline F1, Precision and Recall scores from zero shot prompting. This was with default settings, and temperature set to 0.7 to reduce creativity slightly. Results are as follows (extracted from Neo4j using the below Cypher query):
```cypher
MATCH (n:Route {name: 'Cruagh Woods - Pure AI'})-[r1:HAS_TRAVELOGUE]-(t:Travelogue {meta_prompted: FALSE, prompt_type: 'zero_shot', llm_model: 'llama3.1:8b'})-[r2:HAS_EVALUATION]-(e:Evaluation) 
WHERE e.bertscore_f1 <> 1.0 // Exclude the exact 1:1 input/comparison text
RETURN n.name, e.created_at as travelogue_created_at, e.bertscore_f1 as f1, e.bertscore_precision as precision, e.bertscore_recall as recall 
ORDER BY travelogue_created_at ASCENDING 
LIMIT 25;
```

```csv
n.name,travelogue_created_at,f1,precision,recall
Cruagh Woods - Pure AI,2026-04-12T12:09:28.745287000,0.648882532119751,0.6359807133674622,0.6635330319404602
Cruagh Woods - Pure AI,2026-04-12T12:10:21.208137000,0.658023452758789,0.6756344795227051,0.6422508358955383
Cruagh Woods - Pure AI,2026-04-12T12:11:05.869071000,0.6481828212738037,0.6481597900390625,0.6490461707115174
Cruagh Woods - Pure AI,2026-04-12T12:12:17.584106000,0.6375883460044861,0.6281848669052124,0.6503483533859253
Cruagh Woods - Pure AI,2026-04-12T12:13:44.730257000,0.6191225171089172,0.5835252642631531,0.6608262181282043
```

### Statistical averages/summary
| Metric    | Mean   | Std Dev | Min    | Max    |
| --------- | ------ | ------- | ------ | ------ |
| F1        | 0.6424 | 0.0133  | 0.6191 | 0.6580 |
| Precision | 0.6343 | 0.0301  | 0.5835 | 0.6756 |
| Recall    | 0.6532 | 0.0079  | 0.6423 | 0.6635 |

* I then generated 5 times again using a few shot prompt and meta prompting turned on (labelled Style Adaptation in the frontend)

Here is the Neo4j Cypher query:
```cypher
MATCH (n:Route {name: 'Cruagh Woods - Pure AI'})-[r1:HAS_TRAVELOGUE]-(t:Travelogue {meta_prompted: TRUE, prompt_type: 'few_shot', llm_model: 'llama3.1:8b'})-[r2:HAS_EVALUATION]-(e:Evaluation) 
WHERE e.bertscore_f1 <> 1.0 // Exclude the exact 1:1 input/comparison text
RETURN n.name, e.created_at as travelogue_created_at, e.bertscore_f1 as f1, e.bertscore_precision as precision, e.bertscore_recall as recall 
ORDER BY travelogue_created_at ASCENDING 
LIMIT 25;
```

The results CSV:
```csv 
n.name,travelogue_created_at,f1,precision,recall
Cruagh Woods - Pure AI,2026-04-12T12:31:24.499696000,0.6603934168815613,0.6556025505065918,0.6665552735328675
Cruagh Woods - Pure AI,2026-04-12T12:32:53.000608000,0.6433357834815979,0.6479054927825928,0.6404828310012818
Cruagh Woods - Pure AI,2026-04-12T12:37:01.610549000,0.6465270042419433,0.6259406924247741,0.6698338747024536
Cruagh Woods - Pure AI,2026-04-12T12:38:55.909707000,0.6305517435073853,0.6245272040367127,0.6378199219703674
Cruagh Woods - Pure AI,2026-04-12T12:40:14.523393000,0.6507871985435486,0.6608323574066162,0.6420979142189026
```

Results:
| Metric    | Mean   | Std Dev | Min    | Max    |
| --------- | ------ | ------- | ------ | ------ |
| F1        | 0.6463 | 0.0098  | 0.6306 | 0.6604 |
| Precision | 0.6430 | 0.0140  | 0.6245 | 0.6608 |
| Recall    | 0.6514 | 0.0121  | 0.6405 | 0.6698 |

## Experiment comparison (zero-shot vs few-shot + meta prompting)

The below table shots only a slight delta increase on the Mean F1 score, precision and recall. It suggests that perhaps the AI is being constrained 

| Metric         | Zero-Shot     | Few-Shot + Meta | Δ                |
| -------------- | ------------- | --------------- | ---------------- |
| Mean F1        | 0.6424        | 0.6463          | +0.0040 (+0.62%) |
| Std Dev F1     | 0.0133        | 0.0098          | −0.0035          |
| CV% (variance) | 2.07%         | 1.51%           | −0.56%           |
| Mean Precision | 0.6343        | 0.6430          | +0.0087          |
| Mean Recall    | 0.6532        | 0.6514          | −0.0018          |
| F1 Range       | 0.6191–0.6580 | 0.6306–0.6604   | —                |


# Experiment 2: New LLM parameters
By default the OllamaLLM configuration for langchain_ollama sets context to 2048 tokens, and all generations for the AI generated text vs AI generated text up to this point have been consuming 1,542 tokens, which could be leading to context rot.

I have changed the configuration so that generations after 14:12 are set to 8192 tokens. This is still kept constrained to accomdate RAM limitations in the development machine, but is definitely enough to retain context without truncation or context rot occurring.

Below is the cypher query used to aggregate data (between series of runs, I am changing the route name and the LLM used)

```cypher
MATCH (n:Route {name: 'Cruagh Woods'})-[:HAS_TRAVELOGUE]-(t:Travelogue {prompt_type: 'zero_shot', llm_model: 'llama3.1:8b'})-[:HAS_EVALUATION]-(e:Evaluation)
WHERE e.bertscore_f1 <> 1.0
  AND (t.is_valid IS NULL OR t.is_valid = TRUE)
  AND e.human_waypoint_count = e.ai_paragraph_count
RETURN
  count(e)                                                     AS n_runs,

  round(avg(e.bertscore_f1) * 10000) / 10000                  AS f1_mean,
  round(stDev(e.bertscore_f1) * 10000) / 10000                AS f1_stdev,
  round(min(e.bertscore_f1) * 10000) / 10000                  AS f1_min,
  round(max(e.bertscore_f1) * 10000) / 10000                  AS f1_max,

  round(avg(e.bertscore_precision) * 10000) / 10000           AS precision_mean,
  round(stDev(e.bertscore_precision) * 10000) / 10000         AS precision_stdev,
  round(min(e.bertscore_precision) * 10000) / 10000           AS precision_min,
  round(max(e.bertscore_precision) * 10000) / 10000           AS precision_max,

  round(avg(e.bertscore_recall) * 10000) / 10000              AS recall_mean,
  round(stDev(e.bertscore_recall) * 10000) / 10000            AS recall_stdev,
  round(min(e.bertscore_recall) * 10000) / 10000              AS recall_min,
  round(max(e.bertscore_recall) * 10000) / 10000              AS recall_max
```

Results (for Cruagh Woods Pure AI), where this is an AI generated text to AI generated text comparison, using llama3.1:8b in CSV format:

Few shot, meta prompting and POI salience ranking:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
11,0.6369,0.0238,0.5762,0.6604,0.6266,0.0269,0.5558,0.6556,0.6491,0.0226,0.6002,0.6789
```

Results for zero shot:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
6,0.6422,0.0133,0.6191,0.658,0.6334,0.0301,0.5835,0.6756,0.6534,0.0079,0.6423,0.6635
```

Below is a result set for runs using the same parameters above, but human authored vs AI authored travelogue:


Few shot, meta prompting and POI salience ranking:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
10,0.5903,0.0073,0.5786,0.6014,0.6006,0.0099,0.5894,0.6174,0.5821,0.0098,0.5614,0.5944
```

Zero shot:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
5,0.5908,0.0069,0.5859,0.6026,0.5913,0.0082,0.5836,0.6048,0.592,0.007,0.5821,0.6018
```

# Experiment 3: Larger cloud model
This is still using a small language model however; a newly released 31 billion parameter model at that.

This will determine whether the number of parameters will dramatically increase the semantic equivalance of the LLM generated prompt.

Zero shot results:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
5,0.6128,0.0067,0.6067,0.6208,0.652,0.0106,0.6364,0.6634,0.5794,0.0061,0.572,0.5872
```

Few shot results:
```csv
n_runs,f1_mean,f1_stdev,f1_min,f1_max,precision_mean,precision_stdev,precision_min,precision_max,recall_mean,recall_stdev,recall_min,recall_max
5,0.5996,0.0059,0.5934,0.6069,0.6293,0.014,0.613,0.6446,0.5741,0.0073,0.5666,0.5844
```


These results all sit around the .55 to .60 F1 score mark, which seem to fail to capture any real semantic variance. Searched further and found that deberta models require baseline rescaling to be enabled (and English explicitly set as the language)


Analysis with baseline rescaling not activated:
| Domain | F1 | Precision | Recall |
|--------|----|-----------|--------|
| Ceil vals | 1.0000 | 1.0000 | 1.0000 |
| Paraphrased vals | 0.8648 | 0.8902 | 0.8409 |
| Worst case vals | 0.6022 | 0.6083 | 0.5963 |

Analysis with baseline rescaling activated:
| Domain | F1 | Precision | Recall |
|--------|----|-----------|--------|
| Ceil vals | 1.0000 | 1.0000 | 1.0000 | 
| Paraphrased vals | 0.7213 | 0.7727 | 0.6705 |
| Worst case vals | 0.1798 | 0.1892 | 0.1641 |

The above stats pretty much confirm the stats that were present after evaluating without basline scaling enabled. The previous corpus mean was approx 0.602, which was also close to the worst case F1 score without baseline enabled. This proved the choice of "microsoft/deberta-xlarge-mnli" is not a valid fit for comparing an AI travelogue with a human generated travelogue.

# Re-evaluation using roberta-large

After changing the BERTScore model to roberta-large, the following test values were printed:

| Domain | F1 | Precision | Recall |
|--------|----|-----------|--------|
| Ceil vals | 1.0000, P: 1.0000 | 1.0000 |
| Paraphrased vals | 0.6740 | 0.6815 | 0.6654 |
| Worst case vals | 0.2378 | 0.2391 | 0.2341 |
