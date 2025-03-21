MODEL (
  name party.ehs_agentno_type2,
  kind FULL,
  start '2022-01-01',
  cron '@daily'
);

WITH base AS (
  SELECT
    selskapsnr,
    agentnr,
    dk,
    assurandor,
    status,
    nyttagentnr,
    agentnavn,
    agenttype,
    oppdateringsdato,
    ansattaf,
    hovedagentnr,
    agentkategori,
    memoid,
    MD5(
      CONCAT(
        COALESCE(selskapsnr::VARCHAR, ''),
        COALESCE(agentnr::VARCHAR, ''),
        COALESCE(dk::VARCHAR, ''),
        COALESCE(assurandor::VARCHAR, ''),
        COALESCE(status::VARCHAR, ''),
        COALESCE(nyttagentnr::VARCHAR, ''),
        COALESCE(agentnavn::VARCHAR, ''),
        COALESCE(agenttype::VARCHAR, ''),
        COALESCE(ansattaf::VARCHAR, ''),
        COALESCE(hovedagentnr::VARCHAR, ''),
        COALESCE(agentkategori::VARCHAR, ''),
        COALESCE(memoid::VARCHAR, '')
      )::VARBINARY
    ) AS id
  FROM sdp.party__add_agent_no.ehs_agentno
), updated_agents AS (
  SELECT
    selskapsnr,
    agentnr,
    dk,
    assurandor,
    status,
    nyttagentnr,
    agentnavn,
    agenttype,
    oppdateringsdato,
    ansattaf,
    hovedagentnr,
    agentkategori,
    memoid,
    id,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY oppdateringsdato ASC) AS rn
  FROM base
), updated_agents_shaped AS (
  SELECT
    *,
    LEAD(oppdateringsdato) OVER (PARTITION BY agentnr ORDER BY oppdateringsdato) AS valid_to,
    ROW_NUMBER() OVER (PARTITION BY agentnr ORDER BY oppdateringsdato DESC) AS is_current_rn
  FROM updated_agents
  WHERE
    rn = 1
), agent_final AS (
  SELECT
    selskapsnr,
    agentnr,
    dk,
    assurandor,
    status,
    nyttagentnr,
    agentnavn,
    agenttype,
    oppdateringsdato AS valid_from,
    LEAD(oppdateringsdato) OVER (PARTITION BY agentnr ORDER BY oppdateringsdato) AS valid_to,
    CASE WHEN is_current_rn = 1 THEN 1 ELSE 0 END AS is_current,
    ansattaf,
    hovedagentnr,
    agentkategori,
    memoid,
    id
  FROM updated_agents_shaped
)
SELECT
  selskapsnr,
  agentnr,
  dk,
  assurandor,
  status,
  nyttagentnr,
  agentnavn,
  agenttype,
  valid_from,
  valid_to,
  is_current,
  ansattaf,
  hovedagentnr,
  agentkategori,
  memoid
FROM agent_final
