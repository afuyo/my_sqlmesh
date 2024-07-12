import yaml
from typing import Dict, Any, List


def get_parsed_yaml(yaml_file_path: str) -> Dict[str, Any]:
    # Read the content of the YAML file
    with open(yaml_file_path, "r") as file:
        yaml_content = yaml.safe_load(file)
        yaml_models = yaml_content["models"][0]

    return yaml_models


# Return the table names and join tables
def get_model_names(parsed_yaml):
    # Construct a dictionary with the root model's name and a list of join tables
    model_info = {
        "name": parsed_yaml["name"],
        "joins": [join["to"] for join in parsed_yaml["meta"]["joins"]],
    }
    return model_info


# Return the table names and join tables as list
def get_model_names_list(parsed_yaml: Dict[str, Any]) -> List[str]:
    # Convert output from gt_model_names to a list
    model_names_list = [parsed_yaml["name"]] + [
        join["to"] for join in parsed_yaml["meta"]["joins"]
    ]
    return model_names_list


def get_joins(parsed_yaml: Dict[str, Any]) -> List[str]:
    joins = [join for join in parsed_yaml["meta"]["joins"]]
    return joins


def get_predicates(parsed_yaml: Dict[str, Any]) -> List[str]:
    predicates_list = [
        f"{predicate['field']} {predicate['exp']} {predicate['value']} {predicate.get('optional', '')}".strip()
        for predicate in parsed_yaml["meta"]["predicate"]
    ]
    return predicates_list


# Root element and base query
def get_root_element(models: Dict[str, Any]) -> str:
    return f"""
#Not supported in 3.9
#def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:

    select_columns_{models['name']} = get_select_columns('{models['name']}')
    select_columns_{models['name']}_no_dts = get_select_column_no_dts('{models['name']}')
"""


def get_join_tables(models: Dict[str, Any]) -> str:
    join_tables = ""
    # Loop to add select_columns and select_columns_no_dts for each join
    for join in models["joins"]:
        join_tables += f"""    select_columns_{join} = get_select_columns('{join}')
    select_columns_{join}_no_dts = get_select_column_no_dts('{join}')
"""
    return join_tables


# Return the greatest meta load dts
def get_greatest_ts(model_names_list) -> str:
    return f"""    select_columns_meta_load_dts = generate_greatest_meta_load_dts({model_names_list})
"""


# Base Root CTE query for the main name
def get_base_parent(models: Dict[str, Any]) -> str:
    return f"""    cte_{models['name']}_query = get_cte_query("{models['name']}", select_columns_{models['name']})
"""


# Loop to add CTE queries for each join
def get_cte_queries(models: Dict[str, Any]) -> str:
    cte_queries = ""
    for join in models["joins"]:
        cte_queries += f"""    cte_{join}_query = get_cte_query("{join}", select_columns_{join})
"""
    return cte_queries


# def get_return_statement():
def get_return_statement() -> str:
    return """    return (
        exp.select()
"""


def get_with_ctes(models: Dict[str, Any]) -> str:
    with_ctes = ""
    # Add with_ elements for the main name
    with_ctes += f"""        .with_("{models['name']}", cte_{models['name']}_query)
"""
    # Loop to add with_ elements for each join
    for join in models["joins"]:
        with_ctes += f"""        .with_("{join}", cte_{join}_query)
"""

    return with_ctes


# Return from statement for the main table
def get_from(models: Dict[str, Any]) -> str:
    return f"""        .from_("{models['name']}")
"""


def get_select_statements(models: Dict[str, Any]) -> str:
    select_statements = f"""        .select(*select_columns_{models['name']}_no_dts)
"""

    # Loop to add select elements for each join
    for join in models["joins"]:
        select_statements += f"""        .select(*select_columns_{join}_no_dts)
"""
    # Add greatest meta load dts
    select_statements += """        .select(*select_columns_meta_load_dts)
"""
    return select_statements


def get_join_statements(list_of_joins: List[str]) -> str:
    join_statement = ""
    # Loop to add join elements dynamically based on list_of_joins
    for join in list_of_joins:
        join_type = join["type"].upper()
        join_to = join["to"]
        join_conditions = " AND ".join(
            [
                f"{condition['from_field']} {condition['exp']} {condition['to_field']}"
                for condition in join["join_on"]
            ]
        )
        join_statement += f"""        .join("{join_to}", on="{join_conditions}", join_type="{join_type}")
"""
    return join_statement


# Loop to add and_ elements based on predicates
def get_where_and_element(predicates_list: List[str]) -> str:
    predicates_output = ""
    # Loop to add and_ elements based on predicates
    for index, predicate in enumerate(predicates_list):
        if index == 0:
            predicates_output += f"""        .where("{predicate}")
        """
        else:
            predicates_output += f"""        .and_("{predicate}")
        """
    return predicates_output


def get_closing_bracket():
    return "    )"


def generate_sql(parsed_yaml: Dict[str, Any]) -> str:
    """
    Generates an SQL query based on the parsed YAML input.

    Args:
    - parsed_yaml (Dict[str, Any]): The parsed YAML input as a dictionary.

    Returns:
    - str: The generated SQL query.
    """
    # Assuming the existence of the functions called in the original code snippet,
    # this function will call them in the same order to construct the SQL query.
    predicates_list = get_predicates(parsed_yaml)
    list_of_joins = get_joins(parsed_yaml)
    models = get_model_names(parsed_yaml)
    model_names_list = get_model_names_list(parsed_yaml)

    # Construct the SQL query by concatenating the results of the helper functions.
    sql_query = (
        get_root_element(models)
        + get_join_tables(models)
        + get_greatest_ts(model_names_list)
        + get_base_parent(models)
        + get_cte_queries(models)
        + get_return_statement()
        + get_with_ctes(models)
        + get_select_statements(models)
        + get_from(models)
        + get_join_statements(list_of_joins)
        + get_where_and_element(predicates_list)
        + get_closing_bracket()
    )

    return sql_query
