{% macro hello(name) %}
  select 'hello {{ name }}' as greeting
{% endmacro %}