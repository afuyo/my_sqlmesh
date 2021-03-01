-- Example model
with source_data as (
    SELECT COUNT(ID) as message_count
    FROM MESSAGE
)

select *
from source_data