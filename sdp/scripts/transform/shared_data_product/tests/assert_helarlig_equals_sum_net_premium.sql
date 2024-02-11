with b1 as (


    select sum(revenue_impact) as s,
    feature3,
    feature2
    from {{ ref('invest_premium_stream_all') }}
    where feature3 = 'Policy_Level_Coverage_Net_Premium'
     group by feature3,feature2
), b2 as (
select sum(revenue_impact) as s,
    feature3,
    feature2
    from {{ ref('invest_premium_stream_all') }}
    where feature3 = 'HELÅRLIG-IALT-PRM'
     group by feature3,feature2

), final as (

    select b2.s as annual,
    b1.s as net_premium,
    b2.s-b1.s as diff,
    b1.feature2 as feature2
    from b2
    left join b1 on b1.feature2 = b2.feature2

) select count(*) from final where diff <> 0