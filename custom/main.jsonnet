local repository = std.extVar('repository');
local mixin = import 'kube-prometheus/addons/config-mixins.libsonnet';

local kp =
  (import 'kube-prometheus/main.libsonnet') +
  // Uncomment the following imports to enable its patches
  // (import 'kube-prometheus/addons/anti-affinity.libsonnet') +
  // (import 'kube-prometheus/addons/managed-cluster.libsonnet') +
  // (import 'kube-prometheus/addons/node-ports.libsonnet') +
  // (import 'kube-prometheus/addons/static-etcd.libsonnet') +
  // (import 'kube-prometheus/addons/custom-metrics.libsonnet') +
  // (import 'kube-prometheus/addons/external-metrics.libsonnet') +
  // (import 'kube-prometheus/addons/pyrra.libsonnet') +
  {
    values+:: {
      common+: {
        namespace: 'monitoring',
        versions: {
          kubeStateMetrics: error 'must provide version',
          nodeExporter: error 'must provide version',
          prometheus: error 'must provide version',
          prometheusAdapter: error 'must provide version',
          prometheusOperator: error 'must provide version',
          kubeRbacProxy: error 'must provide version',
          configmapReload: error 'must provide version',
        } + (import '../versions.json')
      },
    },
    nodeExporter+: {networkPolicy:: {}, prometheusRule::{}},
    kubeStateMetrics+: {networkPolicy:: {}, prometheusRule::{}},
    kubernetesControlPlane+: {prometheusRule::{}},
    prometheusAdapter+: {networkPolicy:: {},},
        prometheus+: {
          networkPolicy:: {},
          prometheusRule::{},
          prometheus+: {
            spec+: {
              alerting:: {},
              replicas: 1,
              ruleSelector:: {},
              containers+: [
                {
                  name: 'prometheus',
                  args+: [
                    '--config.file=/etc/prometheus/config_out/prometheus.env.yaml',
                    '--web.enable-lifecycle',
                    '--storage.tsdb.path=/prometheus',
                    '--web.config.file=/etc/prometheus/web_config/web-config.yaml',
                    '--web.route-prefix=/',
                    '--storage.tsdb.retention.time=2h'
                  ],
                },
              ],
            },
          },
          service+: {
            spec+: {
              type: 'NodePort',
              sessionAffinity: 'None',
            }
          }
        },
  } + mixin.withImageRepository(repository);


{ 'setup/0namespace-namespace': kp.kubePrometheus.namespace } +
{
  ['setup/prometheus-operator-' + name]: kp.prometheusOperator[name]
  for name in std.filter((function(name) name != '0thanosrulerCustomResourceDefinition' && name != 'networkPolicy' && name != 'serviceMonitor' && name != 'prometheusRule'), std.objectFields(kp.prometheusOperator))
} +

{ 'prometheus-operator-serviceMonitor': kp.prometheusOperator.serviceMonitor } +
{ ['kube-state-metrics-' + name]: kp.kubeStateMetrics[name] for name in std.objectFields(kp.kubeStateMetrics) } +
{ ['kubernetes-' + name]: kp.kubernetesControlPlane[name] for name in std.objectFields(kp.kubernetesControlPlane) } +
{ ['node-exporter-' + name]: kp.nodeExporter[name] for name in std.objectFields(kp.nodeExporter) } +
{ ['prometheus-' + name]: kp.prometheus[name] for name in std.objectFields(kp.prometheus) } +
{ ['prometheus-adapter-' + name]: kp.prometheusAdapter[name] for name in std.objectFields(kp.prometheusAdapter) }
