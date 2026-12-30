SELECT
  start_time,
  trace_id,
  name AS span_name,

  JSON_VALUE(attributes, '$.tenant_id') AS tenant_id,

  JSON_VALUE(resource.attributes,
    '$."k8s.cluster.name"') AS cluster_name,

  JSON_VALUE(resource.attributes,
    '$."k8s.namespace.name"') AS namespace,

  JSON_VALUE(resource.attributes,
    '$."service.name"') AS service_name

FROM
  `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

WHERE
  start_time >= TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(), INTERVAL 7 DAY
  )

  AND (
    LOWER(TO_JSON_STRING(attributes))
      LIKE LOWER('%YOUR_ACTUAL_LISTENER_UUID%')

    OR LOWER(TO_JSON_STRING(resource.attributes))
      LIKE LOWER('%YOUR_ACTUAL_LISTENER_UUID%')
  )

ORDER BY start_time DESC;
