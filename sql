WITH agent_traces AS (

  SELECT

    COALESCE(
      JSON_VALUE(resource.attributes, '$."cloud.provider"'),
      JSON_VALUE(attributes, '$."cloud.provider"')
    ) AS cloud_provider,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."cloud.platform"'),
      JSON_VALUE(attributes, '$."cloud.platform"')
    ) AS platform,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."cloud.account.id"'),
      JSON_VALUE(resource.attributes, '$."gcp.project_id"'),
      JSON_VALUE(attributes, '$."gcp.project_id"')
    ) AS source_project,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.cluster.name"'),
      JSON_VALUE(attributes, '$."k8s.cluster.name"')
    ) AS cluster_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.namespace.name"'),
      JSON_VALUE(attributes, '$."k8s.namespace.name"')
    ) AS namespace,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.pod.name"'),
      JSON_VALUE(attributes, '$."k8s.pod.name"')
    ) AS pod_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."k8s.deployment.name"'),
      JSON_VALUE(attributes, '$."k8s.deployment.name"')
    ) AS deployment_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."service.name"'),
      JSON_VALUE(attributes, '$."service.name"')
    ) AS service_name,

    COALESCE(
      JSON_VALUE(attributes, '$.tenant_id'),
      JSON_VALUE(attributes, '$.workspace_id')
    ) AS tenant_id,

    COALESCE(
      JSON_VALUE(attributes, '$.listener_id'),
      JSON_VALUE(attributes, '$.listenerId'),
      JSON_VALUE(resource.attributes, '$.listener_id'),
      JSON_VALUE(attributes, '$."langsmith.listener_id"')
    ) AS listener_id,

    COALESCE(
      JSON_VALUE(attributes, '$.deployment_id'),
      JSON_VALUE(resource.attributes, '$.deployment_id')
    ) AS deployment_id,

    JSON_VALUE(attributes, '$.assistant_id') AS assistant_id,

    JSON_VALUE(attributes, '$.run_id') AS run_id,

    trace_id,
    span_id,
    start_time

  FROM
    `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

  WHERE
    start_time >= TIMESTAMP_SUB(
      CURRENT_TIMESTAMP(), INTERVAL 7 DAY
    )

),

classified AS (

  SELECT *,

    CASE

      WHEN cluster_name =
        'gke-agentic-langgraph-np-us-east4-k54v'

        AND namespace IN (
          'langsmith',
          'langsmith-fleet'
        )

        AND STARTS_WITH(
          COALESCE(pod_name, ''), 'langsmith-'
        )

      THEN 'CENTRAL_PLATFORM'

      WHEN cluster_name IS NOT NULL

      THEN 'DECENTRALIZED_CANDIDATE'

      WHEN platform IN (
        'gcp_kubernetes_engine',
        'aws_eks'
      )

      OR namespace IS NOT NULL
      OR pod_name IS NOT NULL

      THEN 'KUBERNETES_ORIGIN_UNVERIFIED'

      ELSE 'OTHER_OR_UNKNOWN'

    END AS classification

  FROM agent_traces

)

SELECT

  classification,
  cloud_provider,
  platform,
  source_project,
  cluster_name,
  namespace,
  deployment_name,
  service_name,
  tenant_id,
  listener_id,
  deployment_id,

  COUNT(DISTINCT pod_name) AS unique_pods,

  COUNT(DISTINCT assistant_id) AS unique_assistants,

  COUNT(DISTINCT run_id) AS unique_runs,

  COUNT(DISTINCT trace_id) AS unique_traces,

  COUNT(*) AS total_spans,

  MIN(start_time) AS first_activity,

  MAX(start_time) AS last_activity

FROM classified

WHERE classification IN (
  'DECENTRALIZED_CANDIDATE',
  'KUBERNETES_ORIGIN_UNVERIFIED'
)

AND COALESCE(platform, '') != 'gcp_cloud_run'

GROUP BY
  classification,
  cloud_provider,
  platform,
  source_project,
  cluster_name,
  namespace,
  deployment_name,
  service_name,
  tenant_id,
  listener_id,
  deployment_id

ORDER BY
  total_spans DESC;
