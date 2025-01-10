from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
)


@model(name="sales_affinity.int_object", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_coveragespecification = get_select_columns(
        "enr_coveragespecification", "sales_affinity"
    )
    select_columns_enr_coveragespecification_no_dts = get_select_column_no_dts(
        "enr_coveragespecification", "sales_affinity"
    )
    select_columns_enr_productassociation = get_select_columns(
        "enr_productassociation", "sales_affinity"
    )
    select_columns_enr_productassociation_no_dts = get_select_column_no_dts(
        "enr_productassociation", "sales_affinity"
    )
    select_columns_enr_productspecification = get_select_columns(
        "enr_productspecification", "sales_affinity"
    )
    select_columns_enr_productspecification_no_dts = get_select_column_no_dts(
        "enr_productspecification", "sales_affinity"
    )
    select_columns_int_configuredproduct = get_select_columns(
        "int_configuredproduct", "sales_affinity"
    )
    select_columns_int_configuredproduct_no_dts = get_select_column_no_dts(
        "int_configuredproduct", "sales_affinity"
    )
    select_columns_int_productgroup = get_select_columns(
        "int_productgroup", "sales_affinity"
    )
    select_columns_int_productgroup_no_dts = get_select_column_no_dts(
        "int_productgroup", "sales_affinity"
    )
    select_columns_enr_categorymembership = get_select_columns(
        "enr_categorymembership", "sales_affinity"
    )
    select_columns_enr_categorymembership_no_dts = get_select_column_no_dts(
        "enr_categorymembership", "sales_affinity"
    )
    select_columns_enr_category = get_select_columns("enr_category", "sales_affinity")
    select_columns_enr_category_no_dts = get_select_column_no_dts(
        "enr_category", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        [
            "enr_coveragespecification",
            "enr_productassociation",
            "enr_productspecification",
            "int_configuredproduct",
            "int_productgroup",
            "enr_categorymembership",
            "enr_category",
        ],
        "sales_affinity",
    )
    cte_enr_coveragespecification_query = get_cte_query(
        "enr_coveragespecification", select_columns_enr_coveragespecification
    )
    cte_enr_productassociation_query = get_cte_query(
        "enr_productassociation", select_columns_enr_productassociation, "1=1"
    )
    cte_enr_productspecification_query = get_cte_query(
        "enr_productspecification", select_columns_enr_productspecification, "1=1"
    )
    cte_int_configuredproduct_query = get_cte_query(
        "int_configuredproduct", select_columns_int_configuredproduct, "1=1"
    )
    cte_int_productgroup_query = get_cte_query(
        "int_productgroup", select_columns_int_productgroup, "1=1"
    )
    cte_enr_categorymembership_query = get_cte_query(
        "enr_categorymembership", select_columns_enr_categorymembership, "1=1"
    )
    cte_enr_category_query = get_cte_query(
        "enr_category", select_columns_enr_category, "1=1"
    )
    return (
        exp.select()
        .with_("enr_coveragespecification", cte_enr_coveragespecification_query)
        .with_("enr_productassociation", cte_enr_productassociation_query)
        .with_("enr_productspecification", cte_enr_productspecification_query)
        .with_("int_configuredproduct", cte_int_configuredproduct_query)
        .with_("int_productgroup", cte_int_productgroup_query)
        .with_("enr_categorymembership", cte_enr_categorymembership_query)
        .with_("enr_category", cte_enr_category_query)
        .select(*select_columns_enr_coveragespecification_no_dts)
        .select(*select_columns_enr_productassociation_no_dts)
        .select(*select_columns_enr_productspecification_no_dts)
        .select(*select_columns_int_configuredproduct_no_dts)
        .select(*select_columns_int_productgroup_no_dts)
        .select(*select_columns_enr_categorymembership_no_dts)
        .select(*select_columns_enr_category_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_coveragespecification")
        .join(
            "enr_productassociation",
            on="enr_coveragespecification.coveragespecification_id = enr_productassociation.productassociation_coveragespecification_associatedproductspecificationbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_productspecification",
            on="enr_productassociation.productassociation_productspecification_includingproductspecificationbaseid = enr_productspecification.productspecification_id",
            join_type="LEFT",
        )
        .join(
            "int_configuredproduct",
            on="enr_productspecification.productspecification_id = int_configuredproduct.confproduct_productassociation_productspecification_associatedproductspecificationbaseid",
            join_type="LEFT",
        )
        .join(
            "int_productgroup",
            on="int_configuredproduct.confproduct_productspecification_id = int_productgroup.productgroup_productassociation_productspecification_associatedproductspecificationbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_categorymembership",
            on="enr_productspecification.productspecification_id = enr_categorymembership.categorymembership_productspecification_categorizedsubjectid",
            join_type="INNER",
        )
        .join(
            "enr_category",
            on="enr_categorymembership.categorymembership_category_includingcategoryid = enr_category.category_id",
            join_type="INNER",
        )
        .where(
            "enr_coveragespecification.coveragespecification_txmetasource = 'GWAFF' AND enr_productassociation.productassociation_txmetasource = 'GWAFF' AND enr_productspecification.productspecification_txmetasource = 'GWAFF'"
        )
    )
