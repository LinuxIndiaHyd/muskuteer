WITH spans AS (
  SELECT
    JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,

    JSON_VALUE(attributes, '$.assistant_id') AS assistant_id,

    JSON_VALUE(resource.attributes,
      '$."cloud.platform"') AS platform,

    JSON_VALUE(resource.attributes,
      '$."k8s.cluster.name"') AS cluster_name,

    JSON_VALUE(resource.attributes,
      '$."k8s.namespace.name"') AS namespace,

    JSON_VALUE(resource.attributes,
      '$."k8s.pod.name"') AS pod_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."service.name"'),
      JSON_VALUE(attributes, '$."service.name"')
    ) AS service_name,

    trace_id,
    start_time

  FROM
    `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

  WHERE start_time >=
    TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 7 DAY)
),

classified AS (
  SELECT *,
    CASE
      WHEN cluster_name =
        'gke-agentic-langgraph-np-us-east4-k54v'
        AND namespace IN ('langsmith', 'langsmith-fleet')
        AND STARTS_WITH(pod_name, 'langsmith-')
      THEN 'CENTRAL_PLATFORM_WORKLOAD'

      WHEN cluster_name IS NULL
        OR namespace IS NULL
      THEN 'UNKNOWN_ORIGIN'

      ELSE 'OTHER_RUNTIME_VERIFY'
    END AS classification

  FROM spans
)

SELECT
  classification,
  tenant_id,
  platform,
  cluster_name,
  namespace,
  service_name,

  COUNT(DISTINCT assistant_id) AS unique_assistants,
  COUNT(DISTINCT trace_id) AS unique_traces,
  COUNT(*) AS total_spans,
  MAX(start_time) AS last_activity

FROM classified

GROUP BY
  classification,
  tenant_id,
  platform,
  cluster_name,
  namespace,
  service_name

ORDER BY
  classification,
  total_spans DESC;


  ===========


  curl --fail --silent --show-error \
  "${LANGSMITH_ENDPOINT}/api/v2/workspaces?page_size=100" \
  -H "X-API-Key: ${LANGSMITH_API_KEY}" \
  -H "X-Organization-Id: ${ORGANIZATION_ID}" \
  | jq -r '.items[] |
    [.id,
     .display_name,
     .data_plane_name,
     .data_plane_url,
     .data_plane_region] | @csv'


     ===================


     
