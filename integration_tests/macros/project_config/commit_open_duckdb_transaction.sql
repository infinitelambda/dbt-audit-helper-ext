{# dbt-duckdb < 1.12 leaves the seed's transaction open into on-run-end while dbt believes it is closed, #}
{# so the clone is rolled back unless a raw `commit` follows; newer versions leave none and a bare `commit` errors. #}
{# Two reads of the transaction id outside dbt's transaction handling match only when one is open. #}
{% macro commit_open_duckdb_transaction() %}
  {% if execute and target.type == "duckdb" %}
    {% set probe = "select current_transaction_id() as id" %}
    {% set first = adapter.execute(probe, auto_begin=False, fetch=True)[1].columns[0].values()[0] %}
    {% set second = adapter.execute(probe, auto_begin=False, fetch=True)[1].columns[0].values()[0] %}
    {% if first == second %}
      commit
    {% endif %}
  {% endif %}
{% endmacro %}
