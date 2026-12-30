WITH unknown_spans AS (

  SELECT

    COALESCE(
      JSON_VALUE(resource.attributes, '$."service.name"'),
      JSON_VALUE(attributes, '$."service.name"'),
      'UNKNOWN_SERVICE'
    ) AS service_name,

    name AS span_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."cloud.platform"'),
      JSON_VALUE(attributes, '$."cloud.platform"')
    ) AS platform,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.cluster.name"'),
      JSON_VALUE(attributes, '$."k8s.cluster.name"')
    ) AS cluster_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.namespace.name"'),
      JSON_VALUE(attributes, '$."k8s.namespace.name"')
    ) AS namespace,

    JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,

    JSON_VALUE(attributes, '$.assistant_id') AS assistant_id,

    JSON_VALUE(attributes, '$.deployment_id') AS deployment_id,

    COALESCE(
      JSON_VALUE(attributes, '$.listener_id'),
      JSON_VALUE(attributes, '$.listenerId'),
      JSON_VALUE(resource.attributes, '$.listener_id')
    ) AS listener_id,

    JSON_VALUE(attributes, '$.run_id') AS run_id,

    JSON_VALUE(attributes, '$.thread_id') AS thread_id,

    JSON_VALUE(attributes,
      '$."langsmith.internal_provider"') AS internal_provider,

    trace_id,
    start_time

  FROM
    `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

  WHERE

    start_time >= TIMESTAMP_SUB(
      CURRENT_TIMESTAMP(), INTERVAL 7 DAY
    )

    AND JSON_VALUE(resource.attributes,
      '$."cloud.provider"') IS NULL

    AND JSON_VALUE(resource.attributes,
      '$."cloud.platform"') IS NULL

    AND JSON_VALUE(resource.attributes,
      '$."k8s.cluster.name"') IS NULL

    AND JSON_VALUE(resource.attributes,
      '$."cloud.account.id"') IS NULL

    AND JSON_VALUE(resource.attributes,
      '$."gcp.project_id"') IS NULL

)

SELECT

  service_name,
  span_name,
  platform,
  cluster_name,
  namespace,
  internal_provider,

  COUNT(DISTINCT tenant_id) AS unique_tenants,

  COUNT(DISTINCT assistant_id) AS unique_assistants,

  COUNT(DISTINCT deployment_id) AS unique_deployments,

  COUNT(DISTINCT listener_id) AS unique_listeners,

  COUNT(DISTINCT run_id) AS unique_runs,

  COUNT(DISTINCT thread_id) AS unique_threads,

  COUNT(DISTINCT trace_id) AS unique_traces,

  COUNT(*) AS total_spans,

  MAX(start_time) AS last_activity

FROM unknown_spans

GROUP BY
  service_name,
  span_name,
  platform,
  cluster_name,
  namespace,
  internal_provider

ORDER BY total_spans DESC;
