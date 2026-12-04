# Matter Server Helm Chart

![Downloads](https://img.shields.io/github/downloads/tonylea/helm-chart-matterjs-server/total)

Deploys [Matter server](https://github.com/matter-js/matterjs-server) from [its official image](https://github.com/matter-js/matterjs-server/pkgs/container/matterjs-server).

## Values

| Value | Default |
| --- | --- |
| `image.tag` | the chart's `appVersion` |
| `logLevel` | `info` |
| `network.multus.name` | none; the pod uses its node's network |
| `network.multus.namespace` | none; the release's namespace |
| `network.multus.ips` | none |
| `network.multus.mac` | none |
| `persistence.data.existingClaim` | none; the chart creates a claim |
| `persistence.data.storageClassName` | none; the cluster's default |
| `persistence.data.size` | `256Mi` |
| `resources` | none |
| `nodeSelector` | none |
| `httpRoute.enabled` | `false` |
| `httpRoute.parentRefs` | none; required when the route is enabled |
| `httpRoute.hostnames` | none; required when the route is enabled |

## Fixed settings

With Multus, the API and web UI listen only on the pod's cluster address, because they have no login.

## Requirements

- With `network.multus.name`, a macvlan `NetworkAttachmentDefinition`, with the `ips` and `mac` capabilities if those values are set.
- With `httpRoute.enabled`, the Gateway API's `HTTPRoute` CRD.

## Usage

```sh
helm repo add matterjs-server https://tonylea.github.io/helm-chart-matterjs-server
helm install matterjs-server matterjs-server/matterjs-server --values my-values.yaml
```

```yaml
network:
  multus:
    name: devices
    ips:
      - 192.0.2.10/24
```

## Development

Pull requests run:

- `helm lint --strict`, and the rendered chart checked by kubeconform against Kubernetes 1.37.
- helm-unittest's tests in `tests/`.
- An install with chart-testing in a kind cluster.

Commits follow Conventional Commits.
Releases are versioned and tagged automatically from `main`, and published to the Helm repository on this repo's GitHub Pages.
