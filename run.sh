#!/bin/bash
set -e

CSV_FILE="/app/selected_50_modules.csv"

while IFS=',' read -r project_path module_name; do
    module_name="${module_name%%$'\r'}"
    project_path="${project_path%%$'\r'}"
    echo "==> Running: $module_name"

    PYNGUIN_DANGER_AWARE=1 python -m pytlm \
            --project_path "/test-apps/${project_path#test-apps/}" \
            --module_name "$module_name" \
            --output_path /results \
            --maximum_search_time 180 \
            --large_language_model_seeding True \
            --authorization_key "$DEEPSEEK_API_KEY" \
            --model_name deepseek-coder \
            --model_base_url https://api.deepseek.com/v1 \
            --assertion_generation NONE \
            --run_error_repair True \
            -v || echo "WARN: failed on $module_name, continuing..."

done < "$CSV_FILE"

echo "All done. Results in /results/"
