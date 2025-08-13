import os
import trino


def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)


def main():
    conn = trino.dbapi.connect(
        host=get_env_var("TRINO_URL"),
        port=443,
        user=get_env_var("scoped_db_user"),
        catalog=get_env_var("catalog"),
        schema="information_schema",
        http_scheme="https",
        auth=trino.auth.BasicAuthentication(
            get_env_var("scoped_db_user"), get_env_var("scoped_db_pass")
        ),
    )

    try:
        cur = conn.cursor()

       # cur.execute("START TRANSACTION")

        cur.execute("""
        TRUNCATE TABLE shared_write_layer."sdp-nordic-group"."marketplace-sdp-nordic-group.sales-activity-gwaff.sales-activity-gwaff_v1"
        """)

        cur.execute("""
        INSERT INTO shared_write_layer."sdp-nordic-group"."marketplace-sdp-nordic-group.sales-activity-gwaff.sales-activity-gwaff_v1"
        SELECT
            id
            ,activity_id
            ,ts
            ,product
            ,activity
            ,anonymous_product_id
            ,revenue_impact
            ,revenue_currency
            ,revenue_type
            ,cast(activity_occurrence as varchar)
            ,activity_repeated_at
            ,policy_number
            ,sales_date
            ,sales_date_year
            ,sales_date_year_month
            ,policy_type
            ,term_type
            ,term_version
            ,winsure_policy_key
            ,winsure_contract_number
            ,term_effective_start_date
            ,term_effective_end_date
            ,period_effective_start_date
            ,period_effective_end_date
            ,period_number
            ,renewal_indicator
            ,period_type
            ,period_version
            ,policy_status_code
            ,policy_status_name
            ,policy_status_reason
            ,reference_number
            ,item_description
            ,item_code
            ,coverage_txmetasourceeventtime
            ,item_coverage
            ,product_name
            ,product_version
            ,line_of_business
            ,product_category
            ,brand_name
            ,store
            ,store_country
            ,underwriting_company
            ,meta_load_dts
            ,organization_partyname_fullname
            ,organization
            ,parent_organization
            ,partner_segment
            ,payment_type
            ,new_partner
            ,new_product
            ,client_premium
            ,SPLIT_PART(organization_partyname_id, ':', 2) AS organization_partyname_id
            ,SPLIT_PART(organization_parentorg_partyname_id, ':', 2) as organization_parentorg_partyname_id
        FROM sdp.sales_affinity.rpt_gwaff_sales
        """)

        cur.execute("""
        TRUNCATE TABLE shared_write_layer."sdp-nordic-group"."marketplace-sdp-nordic-group.clientdata-partners-gwaff.clientdata-partners-gwaff_v1"
        """)

        cur.execute("""
        INSERT INTO shared_write_layer."sdp-nordic-group"."marketplace-sdp-nordic-group.clientdata-partners-gwaff.clientdata-partners-gwaff_v1"
        SELECT
            id,
            salesdate,
            policynumber,
            fullname,
            emailaddress,
            telephonenumber,
            postaladdress,
            country,
            organization,
            parentorg,
            parentorganization_ext
        FROM sdp.sales_affinity.rpt_clientdata_partners_gwaff
        """)

      #  cur.execute("COMMIT")
    except Exception as e:
        error_msg = f"GWAFF export failed: {e}"
        print(error_msg)
        raise

if __name__ == "__main__":
    main()
