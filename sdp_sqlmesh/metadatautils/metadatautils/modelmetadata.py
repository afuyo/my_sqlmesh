from sqlglot import exp
def get_select_columns(table_name):
    if table_name == "enr_partyroleinagreement":
        return ["enr_partyroleinagreement.playingpartypartykey::text", "enr_partyroleinagreement.partyroleinagreement_id::text", "enr_partyroleinagreement.meta_load_dts::timestamp"]
    elif table_name == "enr_group":
        return ["enr_group.group_id::text", "enr_group.meta_load_dts::timestamp", "enr_group.group_party_fk::text"]
    else:
        raise ValueError("Invalid table name provided")

def get_select_column_no_dts(table_name):
    columns = get_select_columns(table_name)
    return [col for col in columns if "meta_load_dts" not in col]

def generate_greatest_meta_load_dts():
    columns = [
        "enr_partyroleinagreement.meta_load_dts::timestamp",
        "enr_group.meta_load_dts::timestamp"
    ]

    # Generate all rotations of the list
    rotations = [columns[i:] + columns[:i] for i in range(len(columns))]

    # Generate coalesce expressions for each rotation
    coalesce_expressions = [
        f"coalesce({', '.join(rotation)})"
        for rotation in rotations
    ]

    # Wrap the coalesce expressions in the greatest function and add alias
    greatest_meta_load_dts = f"greatest({', '.join(coalesce_expressions)}) as meta_load_dts"

    return [greatest_meta_load_dts]

def get_cte_query(table_name, select_columns, filter_condition="1=1"):
    return exp.select(*select_columns).from_(f"iceberg.sdp.{table_name}").where(filter_condition)