import os
import networkx as nx
import matplotlib.pyplot as plt
from pathlib import Path
from parse_yaml import (
    load_bags_config,
    ensure_directory_exists,
    load_schema,
    format_bridge_description,
)

PROJECT_PATH = Path(__file__).parent.parent.parent.resolve()
HOOK_PATH = PROJECT_PATH / "scripts" / "codegen" / "hook"
# assert (PROJECT_PATH / "config.yaml").exists()

# a global dict to hold the SQL snippets for valid_from / valid_to
temporal_sql_fragments = {
    "record_valid_from": "",
    "record_valid_to": "",
}


def visualize_dependencies(
    hook_graph, output_file=HOOK_PATH / "hook_dependency_graph.png"
):
    """Visualize the dependency graph using networkx and matplotlib."""
    plt.figure(figsize=(12, 8))

    # Draw the graph
    pos = nx.spring_layout(hook_graph)  # Layout for better visualization
    nx.draw(
        hook_graph,
        pos,
        with_labels=True,
        node_size=3000,
        node_color="lightblue",
        font_size=10,
        font_weight="bold",
        arrowsize=20,
    )

    # Add edge labels if needed
    edge_labels = nx.get_edge_attributes(hook_graph, "dependency")
    nx.draw_networkx_edge_labels(hook_graph, pos, edge_labels=edge_labels, font_size=8)

    plt.title("Bag Dependency Graph")

    # Save the plot to a file
    # plt.savefig(output_file)
    print(f"Dependency graph saved to {output_file}")
    plt.close()


def generate_bridges(output_dir, hook_schema, bridge_schema):
    """Generate bridge model SQL files based on bags configuration"""
    # Ensure output directories exist
    ensure_directory_exists(output_dir)

    # Load YAML files
    bags_config = load_bags_config()

    # Build hook dependency graph
    hook_graph, bag_info = build_hook_dependency_graph(bags_config)

    # Calculate transitive dependencies and collect all inherited PIT hooks
    collect_transitive_dependencies(hook_graph, bag_info)

    # Determine build order using topological sort
    build_order = list(nx.topological_sort(hook_graph))

    # Generate intermediate bridges for each bag
    count = 0
    for bag_name in build_order:
        if bag_name in bag_info:
            success = generate_intermediate_bridge(
                bag_name,
                bag_info[bag_name],
                hook_graph,
                bag_info,
                output_dir,
                hook_schema,
                bridge_schema,
            )
            if success:
                count += 1

    print(f"Generated {count} intermediate bridges in {output_dir}")

    # Visualize the hook dependency graph
    visualize_dependencies(hook_graph)  # Visualize the dependency graph

    return count


def build_hook_dependency_graph(bags_config):
    """Build a directed graph representing hook dependencies between bags"""
    graph = nx.DiGraph()
    bag_info = {}

    # Create mapping from hook name to primary bag
    hook_to_primary_bag = {}
    for bag in bags_config["bags"]:
        primary_hook = next(
            (h for h in bag["hooks"] if h.get("primary")), bag["hooks"][0]
        )
        hook_to_primary_bag[primary_hook["name"]] = bag["name"]

    # Add all bags as nodes
    for bag in bags_config["bags"]:
        bag_name = bag["name"]
        graph.add_node(bag_name)

        # Store relevant bag info for later use
        primary_hook = next(
            (h for h in bag["hooks"] if h.get("primary")), bag["hooks"][0]
        )
        bag_info[bag_name] = {
            "column_prefix": bag["column_prefix"],
            "source_table": bag["source_table"],
            "primary_hook": primary_hook,
            "hooks": bag["hooks"],
            "dependencies": [],
            "all_pit_hooks": set(
                [f"_pit{primary_hook['name']}"]
            ),  # Initialize with own primary hook
            "all_dependencies": set(),  # For storing transitive dependencies
        }

    # Add edges based on hook dependencies
    for bag in bags_config["bags"]:
        bag_name = bag["name"]
        primary_hook = next(
            (h for h in bag["hooks"] if h.get("primary")), bag["hooks"][0]
        )

        # Find dependencies (bags that contain hooks used by this bag)
        for hook in bag["hooks"]:
            if hook == primary_hook:
                continue  # Skip primary hook

            # Find source bags for this hook
            for other_bag in bags_config["bags"]:
                if other_bag["name"] == bag_name:
                    continue  # Skip self

                other_primary = next(
                    (h for h in other_bag["hooks"] if h.get("primary")),
                    other_bag["hooks"][0],
                )
                if hook["name"] == other_primary["name"] or any(
                    h["name"] == hook["name"]
                    for h in other_bag["hooks"]
                    if h.get("primary")
                ):
                    # Add dependency edge from dependent bag to this bag
                    graph.add_edge(other_bag["name"], bag_name)
                    bag_info[bag_name]["dependencies"].append(
                        {"bag_name": other_bag["name"], "hook": hook}
                    )

    return graph, bag_info


def collect_transitive_dependencies(hook_graph, bag_info):
    """Collect all transitive dependencies and their PIT hooks"""
    # Process bags in topological order (dependencies first)
    for bag_name in nx.topological_sort(hook_graph):
        if bag_name not in bag_info:
            continue

        # For each direct dependency
        for dep in bag_info[bag_name]["dependencies"]:
            dep_bag_name = dep["bag_name"]
            dep_hook = dep["hook"]

            # Add dependency's primary PIT hook
            bag_info[bag_name]["all_pit_hooks"].add(f"_pit{dep_hook['name']}")

            # Add dependency to the set of all dependencies
            bag_info[bag_name]["all_dependencies"].add(dep_bag_name)

            # Inherit all of dependency's inherited PIT hooks
            if dep_bag_name in bag_info:
                bag_info[bag_name]["all_pit_hooks"].update(
                    bag_info[dep_bag_name]["all_pit_hooks"]
                )
                bag_info[bag_name]["all_dependencies"].update(
                    bag_info[dep_bag_name]["all_dependencies"]
                )


def build_references_list(bag_info):
    """Build list of PIT hooks to reference in the model"""
    return sorted(list(bag_info["all_pit_hooks"]))


def generate_base_cte(
    bridge_name, primary_hook, dependencies, column_prefix, bag_name, hook_schema
):
    """Generate the base CTE that selects from the bag"""

    sql = f"""WITH cte__bridge AS (
  SELECT
    '{bridge_name.replace("bridge__", "")}' AS peripheral,
    _pit{primary_hook['name']},
    {primary_hook['name']},
"""

    # Add foreign hooks
    for dep in dependencies:
        sql += f"    {dep['hook']['name']},\n"

    # Add system fields
    sql += f"""    {column_prefix}__record_loaded_at AS bridge__record_loaded_at,
    {column_prefix}__record_updated_at AS bridge__record_updated_at,
    {column_prefix}__record_valid_from AS bridge__record_valid_from,
    {column_prefix}__record_valid_to AS bridge__record_valid_to,
    {column_prefix}__is_current_record AS bridge__is_current_record
  FROM {hook_schema}.{bag_name}"""

    sql += "\n)"

    return sql


def generate_join_fragments(dependencies, all_bag_info, bridge_schema):
    """Generate SQL fragments for joining to dependency bridges"""
    join_fragments = []

    for dep in dependencies:
        dep_bag = all_bag_info.get(dep["bag_name"])
        if not dep_bag:
            continue

        dep_bridge = f"bridge__{dep['bag_name'].replace('bag__adventure_works__', '')}"
        dep_hook = dep["hook"]

        # grab the pre-built valid_from snippet (already contains GREATEST(...) etc.)
        # bridge__record_valid_from = temporal_sql_fragments["record_valid_from"].rstrip()
        # bridge__record_valid_to = temporal_sql_fragments["record_valid_to"].rstrip()
        bridge__record_valid_from = get_join_temporal_fragment(
            dep_bridge, "valid_from"
        ).rstrip()
        bridge__record_valid_to = get_join_temporal_fragment(
            dep_bridge, "valid_to"
        ).rstrip()

        join_fragment = f"""  LEFT JOIN {bridge_schema}.{dep_bridge}
  ON cte__bridge.{dep_hook['name']} = {dep_bridge}.{dep_hook['name']}
  AND
    DATE_TRUNC('SECOND',{dep_bridge}.bridge__record_valid_from) <= DATE_TRUNC('SECOND',
    {bridge__record_valid_from}
        ) /*bridge__record_valid_from */
  AND
    DATE_TRUNC('SECOND',{dep_bridge}.bridge__record_valid_to) >= DATE_TRUNC('SECOND',
    {bridge__record_valid_to}
     ) /* bridge__record_valid_to */"""

        join_fragments.append(
            {"sql": join_fragment, "bridge_name": dep_bridge, "hook": dep_hook}
        )

    return join_fragments


def get_join_temporal_fragment(bridge_name: str, which: str = "valid_from") -> str:
    """
    Generate the SQL snippet for GREATEST/LEAST(COALESCE(...)) for bridge__record_valid_from/to
    for a given bridge_name.
    which: "valid_from" (default, uses GREATEST) or "valid_to" (uses LEAST)
    """
    if which == "valid_to":
        func = "LEAST"
        col = "bridge__record_valid_to"
    else:
        func = "GREATEST"
        col = "bridge__record_valid_from"

    join_valid_sql = f"    {func}(\n"
    join_valid_cols = [f"cte__bridge.{col}", f"{bridge_name}.{col}"]
    join_valid_sql += rotated_coalesce(join_valid_cols, indent="          ")
    join_valid_sql += "\n    )"
    return join_valid_sql


def build_pit_hooks_list(bag_info, all_bag_info):
    """Build a list of all PIT hooks with consistent ordering"""
    # Start with primary PIT hook
    primary_pit_hook = f"cte__bridge._pit{bag_info['primary_hook']['name']}"

    # Collect all dependency PIT hooks
    dependency_pit_hooks = []

    # Add PIT hooks from immediate dependencies
    for dep in sorted(bag_info["dependencies"], key=lambda x: x["bag_name"]):
        dep_bag_name = dep["bag_name"]
        if dep_bag_name not in all_bag_info:
            continue

        dep_bridge = f"bridge__{dep_bag_name.replace('bag__adventure_works__', '')}"
        dep_hook = dep["hook"]

        # Add the immediate dependency's PIT hook
        dep_pit_hook = f"{dep_bridge}._pit{dep_hook['name']}"
        dependency_pit_hooks.append(dep_pit_hook)

        # Add any inherited PIT hooks
        for pit_hook in sorted(all_bag_info[dep_bag_name]["all_pit_hooks"]):
            if pit_hook != f"_pit{dep_hook['name']}":  # Skip the hook we just added
                dependency_pit_hooks.append(f"{dep_bridge}.{pit_hook}")

    # Sort dependency hooks alphabetically
    dependency_pit_hooks.sort()

    # Combine all hooks with primary hook first
    pit_hooks = [primary_pit_hook] + dependency_pit_hooks

    return pit_hooks


def rotated_coalesce(cols: list[str], indent: str = "    ") -> str:
    """
    Given a list of column expressions, return a newline-separated string
    of COALESCE calls for each rotation of the list, each line prefixed
    by `indent`.
    """
    n = len(cols)
    calls = []
    for i in range(n):
        rot = cols[i:] + cols[:i]
        calls.append(f"coalesce({', '.join(rot)})")
    # prefix each call with indent
    lines = [f"{indent}{call}" for call in calls]
    return ",\n".join(lines) + "\n"


def generate_temporal_calculations(dependencies, all_bag_info):
    """Generate SQL for temporal field calculations with dependencies"""
    global temporal_sql_fragments

    sql = ""

    # Build list of bridge names for dependencies
    bridge_names = []
    for dep in dependencies:
        dep_bag_name = dep["bag_name"]
        if dep_bag_name in all_bag_info:
            bridge_names.append(
                f"bridge__{dep_bag_name.replace('bag__adventure_works__', '')}"
            )

    # record_loaded_at
    sql += "    GREATEST(\n"
    loaded_cols = ["cte__bridge.bridge__record_loaded_at"]
    for b in bridge_names:
        loaded_cols.append(f"{b}.bridge__record_loaded_at")

    sql += rotated_coalesce(loaded_cols, indent="          ")
    sql += "\n    ) AS bridge__record_loaded_at,\n\n"

    # record_updated_at
    sql += "    GREATEST(\n"
    updated_cols = ["cte__bridge.bridge__record_updated_at"]
    for b in bridge_names:
        updated_cols.append(f"{b}.bridge__record_updated_at")

    sql += rotated_coalesce(updated_cols, indent="          ")
    sql += "\n    ) AS bridge__record_updated_at,\n\n"

    # record_valid_from → capture fragment
    valid_from_sql = "    GREATEST(\n"
    valid_from_cols = ["cte__bridge.bridge__record_valid_from"]
    for b in bridge_names:
        valid_from_cols.append(f"{b}.bridge__record_valid_from")

    valid_from_sql += rotated_coalesce(valid_from_cols, indent="          ")
    valid_from_sql += "\n    )"
    temporal_sql_fragments["record_valid_from"] = valid_from_sql
    sql += valid_from_sql
    sql += "  AS bridge__record_valid_from,\n\n"

    # record_valid_to → capture fragment
    valid_to_sql = "    LEAST(\n"
    valid_to_cols = ["cte__bridge.bridge__record_valid_to"]
    for b in bridge_names:
        valid_to_cols.append(f"{b}.bridge__record_valid_to")

    valid_to_sql += rotated_coalesce(valid_to_cols, indent="          ")
    valid_to_sql += "\n    )"
    temporal_sql_fragments["record_valid_to"] = valid_to_sql
    sql += valid_to_sql
    sql += " AS bridge__record_valid_to,\n\n"

    # is_current_record
    sql += "    ALL_MATCH(\n"
    sql += "      FILTER(\n"
    sql += "        ARRAY[\n"
    sql += "          cte__bridge.bridge__is_current_record"
    for b in bridge_names:
        sql += f",\n          {b}.bridge__is_current_record"
    sql += "\n        ],\n"
    sql += "        x -> x IS NOT NULL\n"
    sql += "      ),\n"
    sql += "      x -> x\n"
    sql += "    ) AS bridge__is_current_record"

    return sql


def generate_pit_lookup_cte(
    bag_info, dependencies, all_bag_info, join_fragments, bag_name
):
    """Generate PIT lookup CTE with joins"""

    sql = "cte__pit_lookup AS (\n"
    sql += "  SELECT\n"
    sql += "    cte__bridge.peripheral,\n"

    # Add all PIT hooks
    pit_hooks = build_pit_hooks_list(bag_info, all_bag_info)
    for pit_hook in pit_hooks:
        sql += f"    {pit_hook},\n"

    # Add primary hook
    sql += f"    cte__bridge.{bag_info['primary_hook']['name']},\n"

    # Add temporal calculations
    sql += generate_temporal_calculations(dependencies, all_bag_info)

    # Add FROM clause with joins
    sql += "\n  FROM cte__bridge\n"
    for jf in join_fragments:
        sql += jf["sql"] + "\n"

    sql += ")"

    return sql


def generate_pit_hook_cte(bag_info, all_bag_info, join_fragments=None):
    """Generate CTE that creates the bridge PIT hook"""

    sql = "cte__bridge_pit_hook AS (\n"
    sql += "  SELECT\n"
    sql += "    *,\n"
    sql += "    CONCAT_WS(\n"
    sql += "      '~',\n"
    sql += "      'peripheral|'||peripheral,\n"
    sql += "      'epoch__valid_from|'||bridge__record_valid_from::VARCHAR"

    # Add all PIT hooks to the concatenation
    for pit_hook in sorted(bag_info["all_pit_hooks"]):
        sql += f",\n      FROM_UTF8({pit_hook})"

    sql += "\n    ) AS _pit_hook__bridge\n"

    if join_fragments:
        sql += "  FROM cte__pit_lookup\n"
    else:
        sql += "  FROM cte__bridge\n"

    sql += ")"

    return sql


def generate_final_select(bag_info, bag_name):
    """Generate the final SELECT statement"""

    sql = "SELECT\n"
    sql += "  peripheral::VARCHAR,\n"
    sql += "  _pit_hook__bridge::VARBINARY,\n"

    # Add all PIT hooks
    for pit_hook in sorted(bag_info["all_pit_hooks"]):
        sql += f"  {pit_hook}::VARBINARY,\n"

    # Add primary hook
    sql += f"  {bag_info['primary_hook']['name']}::VARBINARY,\n"

    # Add temporal fields
    sql += """  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_pit_hook
WHERE 1 = 1
AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt"""

    return sql


def get_bridge_column_descriptions(bag_info):
    """Generate descriptions for bridge columns"""
    descriptions = {}

    # Describe PIT hooks
    for pit_hook in sorted(bag_info["all_pit_hooks"]):
        # Extract concept from hook name
        parts = pit_hook.split("__")
        if len(parts) >= 2:
            # hook_type = parts[0].replace("_pit", "")
            concept = parts[1]
            if len(parts) >= 3:
                qualifier = parts[2]
                descriptions[pit_hook] = f"Point-in-time hook for {qualifier} {concept}"
            else:
                descriptions[pit_hook] = f"Point-in-time hook for {concept}"

    # Describe primary hook
    primary_hook_name = bag_info["primary_hook"]["name"]
    parts = primary_hook_name.split("__")
    if len(parts) >= 2:
        concept = parts[1]
        if len(parts) >= 3:
            qualifier = parts[2]
            descriptions[primary_hook_name] = f"Primary hook to {qualifier} {concept}"
        else:
            descriptions[primary_hook_name] = f"Primary hook to {concept}"

    # Describe temporal fields
    descriptions["peripheral"] = "Name of the peripheral this bridge represents"
    descriptions["_pit_hook__bridge"] = (
        "Unified bridge point-in-time hook that combines peripheral and validity period"
    )
    descriptions["bridge__record_loaded_at"] = (
        "Timestamp when this bridge record was loaded"
    )
    descriptions["bridge__record_updated_at"] = (
        "Timestamp when this bridge record was last updated"
    )
    descriptions["bridge__record_valid_from"] = (
        "Timestamp from which this bridge record is valid"
    )
    descriptions["bridge__record_valid_to"] = (
        "Timestamp until which this bridge record is valid"
    )
    descriptions["bridge__is_current_record"] = (
        "Flag indicating if this is the current valid version of the bridge record"
    )

    return descriptions


def generate_intermediate_bridge(
    bag_name, bag_info, hook_graph, all_bag_info, output_dir, hook_schema, bridge_schema
):
    """Generate SQL for an intermediate bridge model"""
    column_prefix = bag_info["column_prefix"]
    primary_hook = bag_info["primary_hook"]
    dependencies = bag_info["dependencies"]

    # Extract concept from primary hook
    hook_parts = primary_hook["name"].split("__")
    if len(hook_parts) < 2:
        return False  # Invalid hook name format

    # Get concept name for bridge description
    concept = hook_parts[1]
    qualifier = hook_parts[2] if len(hook_parts) > 2 else ""

    # Create entity name for description
    entity_name = qualifier + " " + concept if qualifier else concept
    entity_name = entity_name.strip()

    # Get original description from the source table
    source_table = bag_info["source_table"]
    original_description = ""
    schema = load_schema()
    if source_table in schema["tables"]:
        original_description = schema["tables"][source_table].get("description", "")

    # Format bridge description
    bridge_description = format_bridge_description(entity_name, original_description)

    # Create file path for bridge model
    bridge_name = f"bridge__{bag_name.replace('bag__adventure_works__', '')}"
    sql_path = os.path.join(output_dir, f"{bridge_name}.sql")

    # Build components of the SQL
    references = build_references_list(bag_info)
    base_cte = generate_base_cte(
        bridge_name, primary_hook, dependencies, column_prefix, bag_name, hook_schema
    )
    join_fragments = generate_join_fragments(dependencies, all_bag_info, bridge_schema)

    # Get column descriptions
    column_descriptions = get_bridge_column_descriptions(bag_info)

    with open(sql_path, "w") as sql_file:
        # Write MODEL declaration
        sql_file.write(f"""MODEL (
  enabled TRUE,
  name {bridge_schema}.{bridge_name},
  kind INCREMENTAL_BY_UNIQUE_KEY(
    unique_key _pit_hook__bridge
  ),
  tags bridge,
  grain (_pit_hook__bridge),
  references ({', '.join(references)}),
  description '{bridge_description.replace("'", "''")}'""")

        # Add column descriptions
        if column_descriptions:
            sql_file.write(",\n  column_descriptions (\n")
            col_desc_items = list(column_descriptions.items())
            for i, (col_name, desc) in enumerate(col_desc_items):
                sql_file.write(f"    {col_name} = '{desc}'")
                if i < len(col_desc_items) - 1:
                    sql_file.write(",")
                sql_file.write("\n")
            sql_file.write("  )")

        sql_file.write("\n);\n\n")

        # Write base CTE
        sql_file.write(base_cte)

        # If we have dependencies, add join logic
        if dependencies:
            sql_file.write(",\n")
            pit_lookup_cte = generate_pit_lookup_cte(
                bag_info, dependencies, all_bag_info, join_fragments, bag_name
            )
            sql_file.write(pit_lookup_cte)
            sql_file.write(",\n")
        else:
            sql_file.write(",\n")

        # Add PIT hook generation
        pit_hook_cte = generate_pit_hook_cte(
            bag_info,
            all_bag_info,
            join_fragments=join_fragments if dependencies else None,
        )
        sql_file.write(pit_hook_cte)

        sql_file.write("\n")

        # Write final SELECT statement
        final_select = generate_final_select(bag_info, bag_name)
        sql_file.write(final_select)

    return True
