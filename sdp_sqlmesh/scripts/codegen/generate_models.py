import time
from generate_hook_bags import generate_hook_bags
from generate_bridges import generate_bridges
from generate_event_models import generate_event_models
from pathlib import Path


PROJECT_PATH = Path(__file__).parent.parent.parent.resolve()
assert (PROJECT_PATH / "config.yaml").exists()


def extract_schema_name(path):
    """Extract schema name from a path (e.g., './models/agreement/ehs' -> 'agreement', './models/sales_dk/domain' -> 'sales_dk')"""
    # Remove trailing slashes and split by directory separator
    normalized_path = path.rstrip("/")
    parts = normalized_path.split("/")

    # Return the second-to-last part of the path as the schema name
    if len(parts) > 3:
        return parts[-2]
    elif len(parts) > 2:  # It will always be at least 2 eg. ['.','models']
        return parts[-1]
    return "default"  # Default to 'public' if no schema name is found


def main(
    hook_dir="./generatemodels/agreementtest/ehs/",
    bridge_dir="./generatemodels/sales_dktest/dar_staging/",
    events_dir="./generatemodels/sales_dktest/dar_staging/",
    bridge_union_dir="./generatemodels/sales_dktest/",
    peripheral_dir="./generatemodels/sales_dktest/domain/",
):
    """Generate all models for  with configurable output paths"""
    print("Starting model generation...")
    total_start_time = time.time()
    n_models = 0

    # Extract schema names from directories
    table_catalog = "sdp"
    # hook_schema = extract_schema_name(hook_dir)
    hook_schema = "agreement"
    # bridge_schema = extract_schema_name(bridge_dir)
    bridge_schema = "sales_dk"
    # events_schema = extract_schema_name(events_dir)
    # bridge_schema = extract_schema_name(bridge_union_dir)

    # Step 1: Generate hook models
    print(f"\n=== Generating Hook Models in {hook_dir} ===")
    step_start = time.time()
    hook_count = generate_hook_bags(output_dir=hook_dir, table_catalog=table_catalog)
    step_elapsed = time.time() - step_start
    print(f"Runtime: {step_elapsed:.2f} seconds")
    n_models += hook_count

    # Step 2: Generate bridge models
    print(f"\n=== Generating Bridge Models in {bridge_dir} ===")
    step_start = time.time()
    bridge_count = generate_bridges(
        output_dir=bridge_dir, hook_schema=hook_schema, bridge_schema=bridge_schema
    )
    step_elapsed = time.time() - step_start
    print(f"Runtime: {step_elapsed:.2f} seconds")
    n_models += bridge_count

    # Step 3: Generate event models

    print(f"\n=== Generating Event Models in {events_dir} ===")
    step_start = time.time()
    event_count = generate_event_models(
        output_dir=events_dir, bridge_schema=bridge_schema, hook_schema=hook_schema
    )
    step_elapsed = time.time() - step_start
    print(f"Runtime: {step_elapsed:.2f} seconds")
    n_models += event_count

    # Step 4: Generate bridge union

    # Step 5: Generate peripheral models

    # Step 6: Generate cbo models

    # Step 7: Generate activity schemas models

    total_elapsed = time.time() - total_start_time
    print(f"\nGenerated {n_models} models in {total_elapsed:.2f} seconds")
    print("✅ Model generation complete")


if __name__ == "__main__":
    main()
