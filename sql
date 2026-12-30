SELECT

  COALESCE(
    JSON_VALUE(resource.attributes, '$."cloud.platform"'),
    JSON_VALUE(attributes, '$."cloud.platform"'),
    'UNIDENTIFIED'
  ) AS platform,

  COALESCE(
    JSON_VALUE(resource.attributes, '$."k8s.cluster.name"'),
    JSON_VALUE(attributes, '$."k8s.cluster.name"'),
    'UNIDENTIFIED'
  ) AS cluster_name,

  COALESCE(
    JSON_VALUE(resource.attributes, '$."service.name"'),
    JSON_VALUE(attributes, '$."service.name"'),
    'UNIDENTIFIED'
  ) AS service_name,

  name AS span_name,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.tenant_id'
  )) AS unique_tenants,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.assistant_id'
  )) AS unique_assistants,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.run_id'
  )) AS unique_runs,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.deployment_id'
  )) AS unique_deployments,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.listener_id'
  )) AS unique_listeners,

  COUNT(DISTINCT trace_id) AS total_traces,

  COUNT(*) AS total_spans

FROM
  `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

WHERE
  start_time >= TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(), INTERVAL 7 DAY
  )

GROUP BY
  platform,
  cluster_name,
  service_name,
  span_name

ORDER BY
  total_spans DESC;
