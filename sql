SELECT

  COALESCE(
    JSON_VALUE(resource.attributes, '$."service.name"'),
    JSON_VALUE(attributes, '$."service.name"'),
    'UNKNOWN_SERVICE'
  ) AS service_name,

  name AS span_name,

  COUNT(DISTINCT trace_id) AS total_traces,

  COUNT(*) AS total_spans

FROM
  `vz-it-np-k54v-dev-lgado-0.us._Trace.Spans._AllSpans`

WHERE
  start_time >= TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(), INTERVAL 7 DAY
  )

GROUP BY
  service_name,
  span_name

ORDER BY total_spans DESC

LIMIT 100;
