#!/bin/bash

# Configuration
BASE_URL="http://localhost:8000/api/generate"
ITERATIONS=10

MODELS=(
    "gemma4:e4b"
)

ROUTES=(
    "route-clane-sli-na-slainte"
    "route-naas-ballycane-loop"
    "route-naas-lakelands"
    "route-naas-town-centre"
    "route-ballymore-eustace"
    "route-blessington-greenway"
    "route-howth-cliff-walk"
    "route-greystones-to-bray-head"
)

echo "Starting Mass Generation..."
echo "Total expected generations: $((${#ROUTES[@]} * ${#MODELS[@]} * 2 * ITERATIONS))"
echo "------------------------------------------------------------"

for route in "${ROUTES[@]}"; do
    for model in "${MODELS[@]}"; do
        for strategy in "zero-shot" "few-shot-meta"; do

            if [ "$strategy" == "zero-shot" ]; then
                PROMPT_TYPE="zero_shot"
                USE_META_PROMPT="false"
            else
                PROMPT_TYPE="few_shot"
                USE_META_PROMPT="true"
            fi

            echo "Executing -> Route: $route | Model: $model | Strategy: $strategy"

            for i in $(seq 1 $ITERATIONS); do
                echo "  [Iteration $i of $ITERATIONS]"

                curl -s -X POST "$BASE_URL/$route" \
                     -H "Content-Type: application/json" \
                     -d '{
                           "llm_model": "'"$model"'",
                           "prompt_type": "'"$PROMPT_TYPE"'",
                           "use_meta_prompt": '$USE_META_PROMPT',
                           "enable_thinking": true
                         }'

                echo "" # Print newline after curl output

                # Sleep to prevent overloading the local LLM/Backend (adjust as needed)
                sleep 3
            done

            echo "✓ Completed $strategy for $model on $route"
            echo "------------------------------------------------------------"
        done
    done
done

echo "Mass generation complete."
