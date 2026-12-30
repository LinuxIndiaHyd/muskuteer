WITH spans AS (
  SELECT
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

    JSON_VALUE(resource.attributes,
      '$."k8s.pod.name"') AS pod_name,

    COALESCE(
      JSON_VALUE(resource.attributes, '$."service.name"'),
      JSON_VALUE(attributes, '$."service.name"')
    ) AS service_name,

    JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,
    JSON_VALUE(attributes, '$.assistant_id') AS assistant_id,

    trace_id,
    start_time

  FROM
    `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

  WHERE start_time >=
    TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 7 DAY)
)

SELECT
  platform,
  cluster_name,
  namespace,
  service_name,
  COUNT(DISTINCT tenant_id) AS unique_tenants,
  COUNT(DISTINCT assistant_id) AS unique_assistants,
  COUNT(DISTINCT trace_id) AS unique_traces,
  COUNT(*) AS total_spans,
  MAX(start_time) AS last_seen

FROM spans

WHERE
  (
    cluster_name IS NOT NULL
    OR namespace IS NOT NULL
    OR pod_name IS NOT NULL
    OR platform IN ('gcp_kubernetes_engine', 'aws_eks')
  )

  AND NOT (
    COALESCE(cluster_name, '') =
      'gke-agentic-langgraph-np-us-east4-k54v'
    AND COALESCE(namespace, '') IN
      ('langsmith', 'langsmith-fleet')
    AND STARTS_WITH(COALESCE(pod_name, ''), 'langsmith-')
  )

GROUP BY
  platform,
  cluster_name,
  namespace,
  service_name

ORDER BY total_spans DESC;

=================================


kubectl get deployment <agent-deployment> \
  -n <agent-namespace> -o json |
jq -r '
  .spec.template.spec.containers[] |
  .env[]? |

  
  select(
    .name | test(
      "^(OTEL_EXPORTER_OTLP_ENDPOINT|OTEL_EXPORTER_OTLP_TRACES_ENDPOINT|OTEL_SERVICE_NAME|OTEL_TRACES_EXPORTER|LANGSMITH_TRACING|LANGSMITH_ENDPOINT|LANGSMITH_PROJECT)$"
    )
  ) |
  [.name, (.value // "VALUE_FROM_REFERENCE")] |
  @tsv
'

=============================



kubectl get pods -A | grep -Ei \
'otel|opentelemetry|collector|trace|alloy'


=======================


kubectl logs deployment/<agent-deployment> \
  -n <agent-namespace> \
  --all-containers=true \
  --since=1h |
grep -Ei 'otel|telemetry|trace|exporter|langsmith'

=======================



