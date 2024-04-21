local ingress(name, host, service, port) = {
  apiVersion: 'networking.k8s.io/v1',
  kind: 'Ingress',
  metadata: {
    name: name,
    namespace: 'monitoring',
  },
  spec: {
    ingressClassName: 'nginx',
    rules: [
      {
        host: host,
        http: {
          paths: [
            {
              backend: {
                service: {
                  name: service,
                  port: {
                    name: port,
                  },
                },
              },
              path: '/',
              pathType: 'Prefix',
            },
          ],
        },
      },
    ],
  },
};

local kp =
  (import 'kube-prometheus/main.libsonnet') +
  (import 'kube-prometheus/addons/anti-affinity.libsonnet') +
  (import 'kube-prometheus/addons/all-namespaces.libsonnet') +
  (import 'kube-prometheus/addons/networkpolicies-disabled.libsonnet') +
  (import 'kube-prometheus/addons/strip-limits.libsonnet') +
  {
    values+:: {
      common+: {
        namespace: 'monitoring',
      },
      grafana+:: {
        config+: {
          sections+: {
            auth: {
              disable_login_form: true,
              disable_signout_menu: true,
            },
            'auth.anonymous': {
              enabled: true,
              org_role: 'Admin',
            },
            security: {
              disable_gravatar: true,
            },
            server+: {
              enable_gzip: true,
              root_url: 'https://monitoring.turingpi',
              // serve_from_sub_path: true,
            },
            users: {
              allow_sign_up: false,
              allow_org_create: false,
            },
          },
        },
        dashboards+:: {
          'ceph-cluster.json': (import 'custom/ceph/ceph-cluster.json'),
          'ceph-osd.json': (import 'custom/ceph/ceph-osd.json'),
          'ceph-pools.json': (import 'custom/ceph/ceph-pools.json'),
          'ingess-nginx.json': (import 'custom/ingress-nginx/nginx.json'),
        },
      },
    },
    alertmanager+:: {
      alertmanager+: {
        spec+: {
          externalUrl: 'https://alerts.turingpi',
        },
      },
    },
    ingress+:: {
      alertmanager: ingress('alertmanager', 'alerts.turingpi', 'alertmanager-main', 'web'),
      grafana: ingress('grafana', 'monitoring.turingpi', 'grafana', 'http'),
      prometheus: ingress('prometheus', 'prometheus.turingpi', 'prometheus-k8s', 'web'),
    },
    prometheus+:: {
      prometheus+: {
        spec+: {
          externalUrl: 'https://prometheus.turingpi',
          retention: '31d',
          storage: {
            volumeClaimTemplate: {
              apiVersion: 'v1',
              kind: 'PersistentVolumeClaim',
              spec: {
                accessModes: ['ReadWriteOnce'],
                resources: { requests: { storage: '100Gi' } },
                storageClassName: 'rook-ceph-block',
              },
            },
          },
        },
      },
    },
  };

{ 'setup/0namespace-namespace': kp.kubePrometheus.namespace } +
{
  ['setup/prometheus-operator-' + name]: kp.prometheusOperator[name]
  for name in std.filter((function(name) name != 'serviceMonitor' && name != 'prometheusRule'), std.objectFields(kp.prometheusOperator))
} +
{ 'prometheus-operator-serviceMonitor': kp.prometheusOperator.serviceMonitor } +
{ 'prometheus-operator-prometheusRule': kp.prometheusOperator.prometheusRule } +
{ 'kube-prometheus-prometheusRule': kp.kubePrometheus.prometheusRule } +
{ ['alertmanager-' + name]: kp.alertmanager[name] for name in std.objectFields(kp.alertmanager) } +
{ ['grafana-' + name]: kp.grafana[name] for name in std.objectFields(kp.grafana) } +
{ ['ingress-' + name]: kp.ingress[name] for name in std.objectFields(kp.ingress) } +
{ ['kube-state-metrics-' + name]: kp.kubeStateMetrics[name] for name in std.objectFields(kp.kubeStateMetrics) } +
{ ['kubernetes-' + name]: kp.kubernetesControlPlane[name] for name in std.objectFields(kp.kubernetesControlPlane) }
{ ['node-exporter-' + name]: kp.nodeExporter[name] for name in std.objectFields(kp.nodeExporter) } +
{ ['prometheus-' + name]: kp.prometheus[name] for name in std.objectFields(kp.prometheus) } +
{ ['prometheus-adapter-' + name]: kp.prometheusAdapter[name] for name in std.objectFields(kp.prometheusAdapter) }
