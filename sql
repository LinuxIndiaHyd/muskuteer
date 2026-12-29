SELECT
  JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,
  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.assistant_id'
  )) AS unique_assistants,
  COUNT(DISTINCT trace_id) AS total_traces,
  COUNT(*) AS total_spans,
  MAX(start_time) AS last_activity
FROM `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`
WHERE start_time >= TIMESTAMP_SUB(
  CURRENT_TIMESTAMP(), INTERVAL 7 DAY
)
AND JSON_VALUE(attributes, '$.tenant_id') IS NOT NULL
GROUP BY tenant_id
ORDER BY unique_assistants DESC;



SELECT
  JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,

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

  COALESCE(
    JSON_VALUE(resource.attributes, '$."k8s.pod.name"'),
    JSON_VALUE(attributes, '$."k8s.pod.name"')
  ) AS pod_name,

  COUNT(DISTINCT JSON_VALUE(
    attributes, '$.assistant_id'
  )) AS unique_assistants,

  COUNT(*) AS total_spans

FROM `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

WHERE start_time >= TIMESTAMP_SUB(
  CURRENT_TIMESTAMP(), INTERVAL 7 DAY
)

GROUP BY 1,2,3,4,5
ORDER BY total_spans DESC;
