# Running pytLMtester with energy measurements

## Setup

1. Clone this repository:
```bash
git clone 
cd pytlmtester-docker
```

2. Create the required output directories:
```bash
mkdir -p emissions results
```

3. Create  `.env` file with  DeepSeek API key:
```bash
echo "DEEPSEEK_API_KEY=your_key_here" > .env
```

4. Update the test-apps volume mount in `docker-compose.yml` to point to local CodaMOSA test-apps directory:
```yaml
- /your/path/to/codamosa/replication/test-apps:/test-apps:ro
```

## Building the image

```bash
docker compose build
```

The Dockerfile:
- Copies the included pytLMtester source from `pytLMtester/` into the container
- Installs all Python dependencies from `pytlm/requirements.txt`
- Installs pynguin 0.19.0, codecarbon, ecologits and other required packages
- Enables pytLMtester to use the modified pynguin

## Running on all 50 modules
- Before a run, make sure to clear the `/results` and `/emissions` directory.

```bash
#docker compose down
docker compose up -d
docker compose logs -f
```

To run on a single module:

```bash
docker compose run --rm pytlmtester bash -c "
PYNGUIN_DANGER_AWARE=1 python -m pytlm \
    --project_path /test-apps/flutils \
    --module_name flutils.decorators \
    --output_path /results \
    --maximum_search_time 60 \
    --large_language_model_seeding True \
    --authorization_key \$DEEPSEEK_API_KEY \
    --model_name deepseek-coder \
    --model_base_url https://api.deepseek.com/v1 \
    --assertion_generation NONE \
    --run_error_repair True \
    -v
"
```
## Energy measurement outputs

After a run, the `emissions/` directory contains:

- `energy_breakdown.csv` — one row per module per pipeline stage with kWh and g CO2eq
- Individual codecarbon `.csv` files per tracker
- Make sure to run the script inside `/emissions/` to produce the up to date carbon footprint results.
```bash
    python recompute_co2.py
```
> [!NOTE]
>The `energy_breakdown.csv` does not contain the overall pipeline total due to an oversight in the >instrumentation. The `recompute_co2.py` script recovers overall pipeline energy from 
> `emissions.csv` which contains a `pytlm_full_pipeline` row per module. Use `energy_breakdown_corrected.csv` for all analysis.

## Modified/Created files

- `pytLMtester/pytlm/generator.py`
- `pytLMtester/pytlm/configuration.py`
- `pytLMtester/pytlm/generation/algorithms/dynamosastrategy.py`
- `pytLMtester/pytlm/callllm/call_model.py`
- `pytLMtester/pytlm/fix.py`
- `Dockerfile`
- `docker-compose.yml`
- `run.sh`

