SELECT

  JSON_VALUE(resource.attributes,
    '$."cloud.provider"') AS cloud_provider,

  JSON_VALUE(resource.attributes,
    '$."cloud.platform"') AS platform,

  JSON_VALUE(resource.attributes,
    '$."cloud.account.id"') AS source_project,

  JSON_VALUE(resource.attributes,
    '$."k8s.cluster.name"') AS cluster_name,

  COUNT(DISTINCT trace_id) AS total_traces,

  COUNT(*) AS total_spans

FROM
  `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

WHERE start_time >=
  TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 7 DAY)

GROUP BY
  cloud_provider,
  platform,
  source_project,
  cluster_name

ORDER BY total_spans DESC;
