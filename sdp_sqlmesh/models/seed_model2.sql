MODEL (
    name sqlmesh_example.agr_seed,
    kind SEED (
        path '../seeds/agr.csv'
    ),
    columns (
        txagreementidentifier VARCHAR(255),
        cnt INTEGER,
        kafka_timestamp BIGINT

    ),
    grain (id, event_date)
);


