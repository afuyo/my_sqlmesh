"""
Generate Data Completeness Audit Files

This script generates SQLMesh standalone audit files based on the domain provided.
It follows the same pattern as generate_rhs.py but creates audit files instead of models.

Arguments:
- domain (str): domain name for ex: agreement, claim, finance, party

The script reads the CSV file from the same structure used by generate_rhs.py
and creates standalone audit files for data completeness checks.

Generated audit files are written to the audits/*domain* directory.
"""

import os
import sys
import argparse
from pathlib import Path
from textwrap import dedent
import pandas as pd


def get_args():
    """Parse command line arguments."""
    parser = argparse.ArgumentParser(
        description="Generate data completeness audit files"
    )
    parser.add_argument(
        "--domain",
        type=str,
        required=True,
        help="domain name for ex: agreement, claim, finance, party",
    )
    args = parser.parse_args()
    return args


def cleanup_generated_audits(output_dir: Path, domain: str):
    """Remove all data completeness audit files in the domain folder."""
    if not output_dir.exists():
        return

    print(f"🧹 Cleaning up data completeness audit files in: {output_dir}")

    # Pattern to match all data completeness files: data_completeness_*.sql
    pattern = "data_completeness_*.sql"

    removed_count = 0
    for audit_file in output_dir.glob(pattern):
        audit_file.unlink()
        removed_count += 1
        print(f"   🗑️  Removed: {audit_file.name}")

    print(f"   ✅ Removed {removed_count} data completeness audit files")


def generate_audit_content(
    tab_name: str, predicate: str, domain: str, start: str, days: int = 30
) -> str:
    """Generate audit SQL content with hardcoded parameters."""

    release_kadl = os.environ.get("release_kadl")

    # Construct source and target table names
    source_table = f"shared_source_layer.{release_kadl}.{tab_name}"
    target_table = f"{domain}.rhs_{tab_name}"

    # Clean up predicate - if empty, use default filter
    if not predicate or predicate.strip() == "" or predicate.strip() == "1 = 1":
        filter_condition = "txmetasource IN ('PMS')"
    else:
        # Use the predicate as additional filter along with PMS check
        filter_condition = f"txmetasource IN ('PMS') AND ({predicate})"

    # Generate unique audit name
    audit_name = f"data_completeness_rhs_{tab_name}"

    audit_content = dedent(f"""
    AUDIT (
      name {audit_name},
      blocking FALSE,
      standalone TRUE
    );

    WITH ids_updated_today AS (
      SELECT DISTINCT
        id
      FROM {source_table}
      WHERE
        DATE(kafka_timestamp) = CURRENT_DATE
    ), source_records AS (
      SELECT
        id,
        kafka_offset,
        kafka_timestamp,
        txmetasource,
        ROW_NUMBER() OVER (PARTITION BY id ORDER BY kafka_offset DESC) AS rn
      FROM {source_table}
      WHERE
        kafka_timestamp >= CURRENT_DATE - INTERVAL {days} DAY
        AND NOT id IN (
          SELECT
            id
          FROM ids_updated_today
        )
        AND {filter_condition}
    ), latest_source_records AS (
      SELECT
        *
      FROM source_records
      WHERE
        rn = 1
    ), processed_records AS (
      SELECT
        id,
        kafka_offset,
        kafka_timestamp
      FROM {target_table}
      WHERE
        kafka_timestamp >= CURRENT_DATE - INTERVAL {days} DAY
    )
    SELECT
      *
    FROM latest_source_records AS s
    LEFT JOIN processed_records AS p
      ON s.id = p.id AND s.kafka_offset = p.kafka_offset
    WHERE
      p.id IS NULL

    """).strip()

    return audit_content


def main():
    """Main function to generate audit files for a domain."""

    args = get_args()
    domain = args.domain

    # Set up paths
    current_dir = Path.cwd()
    csv_path = (
        current_dir
        / "sdp_sqlmesh"
        / "scripts"
        / "codegen"
        / "metadata"
        / domain
        / "rhs_tables.csv"
    )
    audits_dir = current_dir / "sdp_sqlmesh" / "audits"
    output_dir = audits_dir / domain  # Domain-specific directory

    # Check if CSV file exists
    if not csv_path.exists():
        print(f"❌ Error: CSV file not found: {csv_path}")
        print("Available domains might be:")
        metadata_dir = current_dir / "sdp_sqlmesh" / "scripts" / "codegen" / "metadata"
        if metadata_dir.exists():
            for item in metadata_dir.iterdir():
                if item.is_dir():
                    print(f"  - {item.name}")
        sys.exit(1)

    # Create output directory
    output_dir.mkdir(parents=True, exist_ok=True)

    # Clean up previously generated audit files for this domain
    cleanup_generated_audits(output_dir, domain)

    # Read CSV file
    print(f"🔍 Reading table configurations for domain: {domain}")
    try:
        tab_names = pd.read_csv(csv_path, dtype={"batch_size": str})
    except Exception as e:
        print(f"❌ Error reading CSV file: {e}")
        sys.exit(1)

    # Set defaults (same as generate_rhs.py)
    defaults = {
        "predicate": "",
        "dedup": "N",
        "unique_key": "id",
        "batch_size": "360",
        "start": "2024-04-01",
        "data_completeness_check": "N",
    }
    tab_names = tab_names.fillna(defaults)

    # Filter only tables that require data completeness audits
    data_completeness_tables = tab_names[
        tab_names["data_completeness_check"].str.upper() == "Y"
    ]

    if len(data_completeness_tables) == 0:
        print(f"ℹ️  No tables require data completeness audits for domain: {domain}")
        print(f"   To enable, set 'data_completeness_check' to 'Y' in: {csv_path}")
        return

    print(
        f"✅ Found {len(data_completeness_tables)} tables requiring data completeness audits for domain: {domain}"
    )

    # Generate audit files
    print("\n📝 Generating data completeness audit files...")

    generated_files = []
    for _, row in data_completeness_tables.iterrows():
        tab_name = row["tab_name"]
        predicate = row["predicate"]
        start = row["start"]

        print(f"   • {domain}.rhs_{tab_name}")

        # Generate audit content
        audit_content = generate_audit_content(tab_name, predicate, domain, start)

        # Create output filename
        audit_filename = f"data_completeness_rhs_{tab_name}.sql"
        output_file = output_dir / audit_filename

        # Write the audit file
        with open(output_file, "w", encoding="utf-8") as f:
            f.write(audit_content)

        generated_files.append((audit_filename, tab_name, predicate))
        print(f"     → {output_file}")

    print(
        f"\n🎉 Successfully generated {len(generated_files)} audit files for domain: {domain}"
    )
    print(f"    Output directory: {output_dir}")


if __name__ == "__main__":
    main()
