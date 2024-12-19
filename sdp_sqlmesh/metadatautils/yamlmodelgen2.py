import yaml
from typing import Dict, Any, List, Tuple
from sqlglot import expressions as exp
import re

OPERATOR_MAP = {
    "=": exp.EQ,
    "<>": exp.NEQ,
    ">": exp.GT,
    ">=": exp.GTE,
    "<": exp.LT,
    "<=": exp.LTE,
    "IN": exp.In,
    "NOT IN": lambda this, expressions: exp.Not(
        this=exp.In(this=this, expressions=expressions)
    ),
}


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


def get_predicate_dict(parsed_yaml: Dict[str, Any]) -> List[str]:
    predicate_dict = parsed_yaml["meta"]["predicate"]
    return predicate_dict


# Root element and base query
def get_root_element(models: Dict[str, Any], domain: str) -> str:
    return f"""
#Not supported in 3.9
#def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:

    select_columns_{models['name']} = get_select_columns('{models['name']}','{domain}')
    select_columns_{models['name']}_no_dts = get_select_column_no_dts('{models['name']}','{domain}')
"""


# Root element and base query
def get_root_table_columns(models: Dict[str, Any], domain: str) -> str:
    return f"""
#Driving table select columns
select_columns_{models['name']} = get_select_columns('{models['name']}','{domain}', reduced=True)
select_columns_{models['name']}_no_dts = get_select_column_no_dts('{models['name']}','{domain}',reduced=True)

"""


def get_join_table_columns(models: Dict[str, Any], domain: str) -> str:
    join_tables = ""
    # Loop to add select_columns and select_columns_no_dts for each join
    for join in models["joins"]:
        join_tables += f"""
select_columns_{join} = get_select_columns('{join}','{domain}', reduced=True)
select_columns_{join}_no_dts = get_select_column_no_dts('{join}','{domain}',reduced=True)
"""
    return join_tables


# Return the greatest meta load dts
def get_greatest_ts(model_names_list, domain) -> str:
    return f"""
select_columns_meta_load_dts = generate_greatest_meta_load_dts({model_names_list},'{domain}')
"""


# Base Root CTE query for the main name
def get_base_parent(models: Dict[str, Any]) -> str:
    return f"""    cte_{models['name']}_query = get_cte_query("{models['name']}", select_columns_{models['name']})
"""


# Loop to add CTE queries for each join
def get_cte_queries(models: Dict[str, Any], cte_filter) -> str:
    cte_queries = ""

    for model in models["joins"]:
        filter = get_cte_filter_for_model(cte_filter, model)
        # cte_queries += f"""    cte_{model}_query = get_cte_query("{model}", select_columns_{model})
        cte_queries += f"""    cte_{model}_query = get_cte_query("{model}", select_columns_{model},"{filter}")
"""
    return cte_queries


# def get_return_statement():
def get_return_statement() -> str:
    return """    return (
        exp.select()
"""


def get_cte_filter_for_model(filters_dict, model_name):
    # Extract filters for the given model name
    filters = filters_dict.get(model_name, [])

    # If the list is empty, return None
    if not filters:
        return "1=1"

    # Build the WHERE clause
    where_clause = " AND ".join(
        f"{filter['field']} {filter['exp']} {filter['value']}" for filter in filters
    )

    return where_clause


"""def get_cte_filter_org(parsed_yaml):
    result = {}

    # Extract the joins list from the input dictionary
    joins = parsed_yaml.get("meta", {}).get("joins", [])

    # Iterate through the joins list
    for join in joins:
        join_to = join.get("to")
        filters = join.get("filter", [])

        # Add the join_to and filters to the result dictionary
        result[join_to] = filters

    return result"""


def get_cte_filters(parsed_yaml: Dict[str, Any]) -> Dict[str, List[Dict[str, Any]]]:
    result = {}

    # Extract top-level filters
    top_level_filters = parsed_yaml.get("filter", [])
    if top_level_filters:
        result[parsed_yaml["name"]] = top_level_filters

    # Extract predicate filters
    # predicate_filters = parsed_yaml.get('meta', {}).get('predicate', [])
    # if predicate_filters:
    #   result[parsed_yaml['name']] = result.get(parsed_yaml['name'], []) + predicate_filters

    # Extract the joins list from the input dictionary
    joins = parsed_yaml.get("meta", {}).get("joins", [])

    # Iterate through the joins list
    for join in joins:
        join_to = join.get("to")
        filters = join.get("filter", [])

        # Add the join_to and filters to the result dictionary
        result[join_to] = filters

    return result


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
                f"{condition['from_field']} {condition['exp']} {condition.get('to_field', condition.get('value'))}"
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


def remove_inner_quotes(s):
    # Regular expression to find inner quotes
    pattern = r'"\s*([^"]+)\s*"'
    # Replace inner quotes with the content inside the quotes
    return re.sub(pattern, r"\1", s)


def build_expression_org(node):
    if isinstance(node, dict):
        return build_condition_from_dict(node)
    elif isinstance(node, list):
        return build_condition_from_list(node)
    else:
        raise ValueError(f"Unsupported node type: {type(node)}")


def build_expression(node):
    if node is None:
        return exp.EQ(
            this=exp.Literal.number(1), expression=exp.Literal.number(1)
        )  ## predictate none 1=1
    elif isinstance(node, dict):
        return build_condition_from_dict(node)
    elif isinstance(node, list):
        return build_condition_from_list(node)
    else:
        raise ValueError(f"Unsupported node type: {type(node)}")


def build_condition_from_dict(node):
    if "operator" in node and "conditions" in node:
        return build_composite_condition(node)
    elif "field" in node and "value" in node:
        return build_simple_condition(node)
    else:
        raise ValueError(f"Invalid condition node: {node}")


def build_composite_condition(node):
    operator = node.get("operator", "AND").upper()
    conditions = [build_expression(cond) for cond in node["conditions"]]
    if operator == "AND":
        return exp.and_(*conditions)
    elif operator == "OR":
        return exp.or_(*conditions)
    else:
        raise ValueError(f"Unsupported operator: {operator}")


def build_simple_condition(node):
    field = exp.to_identifier(node["field"])
    operator_str = node.get("exp", "=").upper()
    operator_class = OPERATOR_MAP.get(operator_str)
    if not operator_class:
        raise ValueError(f"Unsupported operator: {operator_str}")

    value_raw = node["value"]

    if operator_str in ("IN", "NOT IN"):
        if not isinstance(value_raw, list):
            raise ValueError(f"Value for {operator_str} operator must be a list.")
        # Create a list of expressions
        values = [exp.Literal.string(str(v).strip("'\"")) for v in value_raw]
        # values_str = ', '.join(f"'{v}'" if not v.replace('.', '', 1).isdigit() else v for v in values)
        return operator_class(this=field, expressions=values)
    else:
        # Handle other operators
        if str(value_raw).isdigit():
            value = exp.Literal.number(float(value_raw))
        else:
            value = exp.Literal.string(str(value_raw).strip("'\""))
        return operator_class(this=field, expression=value)


def build_condition_from_list(node_list):
    # Assume 'AND' if not specified
    conditions = [build_expression(item) for item in node_list]
    return exp.and_(*conditions)


def format_predicate(predicate):
    return f"        .where({predicate})"


def generate_sql(parsed_yaml: Dict[str, Any], domain: str) -> Tuple[str, str]:
    """
    Generates SQL query components based on the parsed YAML input.

    Args:
    - parsed_yaml (Dict[str, Any]): The parsed YAML input as a dictionary.
    - domain (str): The domain context for generating SQL.

    Returns:
    - Tuple[str, str]: A tuple containing the SQL query before and after the decorator.
    """
    # Assuming the existence of the functions called in the original code snippet,
    # this function will call them in the same order to construct the SQL query.
    # predicates_list = get_predicates(parsed_yaml)
    predicate = get_predicate_dict(parsed_yaml)
    where_expression = build_expression(predicate)

    # Generate the SQL WHERE clause
    sql_where_clause = where_expression.sql()
    sql_where_clause = remove_inner_quotes(sql_where_clause)
    sql_where_clause = f'"{sql_where_clause}"'
    sql_where_clause = f"        .where({sql_where_clause})"

    cte_filter_dict = get_cte_filters(parsed_yaml)
    list_of_joins = get_joins(parsed_yaml)
    models = get_model_names(parsed_yaml)

    model_names_list = get_model_names_list(parsed_yaml)

    # Construct the SQL query by concatenating the results of the helper functions.
    before_decorator = (
        get_root_table_columns(models, domain)
        + get_join_table_columns(models, domain)
        + get_greatest_ts(model_names_list, domain)
    )
    after_decorator = (
        get_root_element(models, domain)
        + get_base_parent(models)
        + get_cte_queries(models, cte_filter_dict)
        + get_return_statement()
        + get_with_ctes(models)
        + get_select_statements(models)
        + get_from(models)
        + get_join_statements(list_of_joins)
        + sql_where_clause
        + get_closing_bracket()
    )
    print(models)
    return before_decorator, after_decorator
