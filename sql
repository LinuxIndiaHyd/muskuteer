WITH spans AS (
  SELECT
    COALESCE(
      JSON_VALUE(attributes, '$.listener_id'),
      JSON_VALUE(attributes, '$.listenerId'),
      JSON_VALUE(attributes, '$."langsmith.listener_id"'),
      JSON_VALUE(resource.attributes, '$.listener_id'),
      JSON_VALUE(resource.attributes, '$.listenerId'),
      JSON_VALUE(resource.attributes, '$."langsmith.listener_id"')
    ) AS listener_id,

    JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,

    JSON_VALUE(attributes, '$.deployment_id') AS deployment_id,

    JSON_VALUE(attributes, '$.assistant_id') AS assistant_id,

    JSON_VALUE(resource.attributes,
      '$."cloud.platform"') AS platform,

    JSON_VALUE(resource.attributes,
      '$."k8s.cluster.name"') AS cluster_name,

    JSON_VALUE(resource.attributes,
      '$."k8s.namespace.name"') AS namespace,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."service.name"'),
      JSON_VALUE(attributes, '$."service.name"')
    ) AS service_name,

    trace_id,
    start_time

  FROM
    `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

  WHERE
    start_time >= TIMESTAMP_SUB(
      CURRENT_TIMESTAMP(), INTERVAL 7 DAY
    )
)

SELECT
  listener_id,
  tenant_id,
  deployment_id,
  platform,
  cluster_name,
  namespace,
  service_name,

  COUNT(DISTINCT assistant_id) AS unique_assistants,
  COUNT(DISTINCT trace_id) AS unique_traces,
  COUNT(*) AS total_spans,
  MAX(start_time) AS last_seen

FROM spans

WHERE listener_id IS NOT NULL

GROUP BY
  listener_id,
  tenant_id,
  deployment_id,
  platform,
  cluster_name,
  namespace,
  service_name

ORDER BY total_spans DESC;
