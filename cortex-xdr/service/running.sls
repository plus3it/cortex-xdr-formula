# -*- coding: utf-8 -*-
# vim: ft=sls

{#- Get the `tplroot` from `tpldir` #}
{%- set tplroot = tpldir.split('/')[0] %}
{%- set sls_package_install = tplroot ~ '.package.install' %}
{%- from tplroot ~ "/map.jinja" import mapdata as cortex_xdr with context %}

include:
  - {{ sls_package_install }}

Ensure Cortex XDR agent is Running:
  service.running:
    - enable: True
    - name: '{{ cortex_xdr.service.name }}'
    - require:
      - pkg: 'Install Cortex XDR agent'
