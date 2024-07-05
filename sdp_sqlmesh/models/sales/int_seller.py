
from typing import Union    
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from itertools import permutations
from metadatautils.modelmetadata import *


@model(
    name='sales.int_seller',
    is_sql=True,
    kind="FULL"
)


#Not supported in 3.9
#def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    
    select_columns_enr_partyroleinagreement = get_select_columns('enr_partyroleinagreement')
    select_columns_enr_partyroleinagreement_no_dts = get_select_column_no_dts('enr_partyroleinagreement')
    select_columns_enr_group = get_select_columns('enr_group')
    select_columns_enr_group_no_dts = get_select_column_no_dts('enr_group')
    select_columns_meta_load_dts = generate_greatest_meta_load_dts()
    cte_enr_partyroleinagreement_query = get_cte_query("enr_partyroleinagreement", select_columns_enr_partyroleinagreement)
    cte_enr_group_query = get_cte_query("enr_group", select_columns_enr_group)
    return (
        exp.select()
        .with_("enr_partyroleinagreement", cte_enr_partyroleinagreement_query)
        .with_("enr_group", cte_enr_group_query)
        .select(*select_columns_enr_partyroleinagreement_no_dts)
        .select(*select_columns_enr_group_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_partyroleinagreement")
        .join("enr_group", on="enr_partyroleinagreement.playingpartypartykey = enr_group.group_party_fk", join_type="INNER")
        .and_("enr_partyroleinagreement.playingpartypartykey = 'SUCCESSFACTOR.TEGNINGSAGENTUR:695501'")
    )
