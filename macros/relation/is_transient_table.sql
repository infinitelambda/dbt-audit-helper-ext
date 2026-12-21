{% macro is_transient_table(relation) %}
  {{ return(adapter.dispatch('is_transient_table', 'audit_helper_ext')(
      relation=relation
  )) }}
{% endmacro %}


{% macro default__is_transient_table(relation) %}
    {{ return(false) }}
{% endmacro %}


{% macro snowflake__is_transient_table(relation) %}

    {% set sql -%}
        select is_transient = 'YES' as is_transient
        from {{ relation.database }}.information_schema.tables
        where UPPER(table_schema) = '{{ relation.schema | upper }}'
        and UPPER(table_name) = '{{ relation.identifier | upper }}'
    {%- endset %}

    {% set result = run_query(sql) %}
    {% if result and result.rows | length > 0 %}
        {{ return(result.rows[0][0]) }}
    {% endif %}

    {{ return(false) }}

{% endmacro %}
