# Matter Server Helm Chart

![Downloads](https://img.shields.io/github/downloads/tonylea/helm-chart-matterjs-server/total)

Deploys [Matter server](https://github.com/matter-js/matterjs-server), which pairs Matter devices and controls them for Home Assistant, from [its official image](https://github.com/matter-js/matterjs-server/pkgs/container/matterjs-server).

It runs one pod, which stops before its replacement starts, because two servers must never control the same devices at once.
The pairing data, certificates and device firmware are kept in `/data`.
Losing that volume means pairing every device again.

## Values

| Value | Default |
| --- | --- |
| `image.tag` | the chart's `appVersion` |
| `logLevel` | `info` |
| `network.multus.name` | none; the pod uses its node's network |
| `network.multus.namespace` | none; the release's namespace |
| `network.multus.ips` | none; the network's own IPAM assigns one |
| `network.multus.mac` | none; random each time the pod starts |
| `persistence.data.existingClaim` | none; the chart creates a claim |
| `persistence.data.storageClassName` | none; the cluster's default |
| `persistence.data.size` | `256Mi` |
| `resources` | none |
| `nodeSelector` | none |
| `httpRoute.enabled` | `false` |
| `httpRoute.parentRefs` | none; required when the route is enabled |
| `httpRoute.hostnames` | none; required when the route is enabled |

## Fixed settings

- `PRODUCTION_MODE` is on, because the web UI otherwise asks for the server's address when it's opened through a proxy.
- `MATTER_LOG_FORMAT` is `plain`, so the logs have no colour codes.
- With Multus, Matter uses the Multus interface, and the API and web UI listen only on the pod's cluster address.
  They have no login, so this keeps them off the devices' network.

## Requirements

- Matter devices on the same network as the pod: the node's, or the one Multus attaches it to.
  Matter's discovery doesn't cross VLANs.
- IPv6 enabled on that network's interface.
- With `network.multus.name`, [Multus](https://github.com/k8snetworkplumbingwg/multus-cni) and a macvlan `NetworkAttachmentDefinition`.
  It needs the `ips` capability to set `ips`, and the `mac` capability to set `mac`.
- With `httpRoute.enabled`, the Gateway API's `HTTPRoute` CRD.

## Usage

```sh
helm repo add matterjs-server https://tonylea.github.io/helm-chart-matterjs-server
helm install matterjs-server matterjs-server/matterjs-server --values my-values.yaml
```

No values are required.
To put the server on the devices' own network, `my-values.yaml` is:

```yaml
network:
  multus:
    name: devices
    ips:
      - 192.0.2.10/24
```

Home Assistant's Matter integration connects to `ws://matterjs-server.<namespace>.svc:5580/ws`.

## Development

Pull requests run:

- `helm lint --strict`, and the rendered chart checked by kubeconform against Kubernetes 1.37.
- helm-unittest's tests in `tests/`.
- An install with chart-testing in a kind cluster, with the default values.

Commits follow Conventional Commits.
Releases are versioned and tagged automatically from `main`, and published to the Helm repository on this repo's GitHub Pages.
