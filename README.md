# K8s backed by Talos Linux and Flux

[K8s](https://kubernetes.io/) cluster backed by [Talos Linux](https://www.talos.dev/), [Flux](https://toolkit.fluxcd.io/) and [SOPS](https://toolkit.fluxcd.io/guides/mozilla-sops/).

Powered by the [GitOps](https://www.weave.works/blog/what-is-gitops-really) tool [Flux](https://toolkit.fluxcd.io/). Utilizing [Flux](https://toolkit.fluxcd.io/guides/mozilla-sops/) SOPS integrations to utilize Age encrypted secrets within this public repository.

Effectively, this GitHub repository is the heart of my cluster.

## Overview

- [Core components](#-core-components)
- [Repository structure](#-repository-structure)
- [Rebuild counter](#-rebuild-counter-11)

## 🧩 Core components

- **Networking**: [Cilium](https://cilium.io/), [CoreDNS](https://coredns.io/), and NGINX ingress controllers for internal and external traffic
- **Certificates**: [cert-manager](https://cert-manager.io/)
- **Storage**: [Rook-Ceph](https://rook.io/)
- **Backups**: [VolSync](https://volsync.readthedocs.io/) with [restic](https://restic.net/)
- **Databases**: PostgreSQL, managed by the [Crunchy Data Postgres Operator](https://github.com/CrunchyData/postgres-operator)
- **Observability**: [Prometheus](https://prometheus.io/) and [Grafana](https://grafana.com/)
- **Dependency updates**: [Renovate](https://docs.renovatebot.com/)

## 📂 Repository structure

The Git repository contains the following directories under `cluster`.

```
cluster/            # Root cluster directory
├── ${CLUSTER_NAME}     # Named cluster subdirectory
│   ├── kubernetes          # Kubernetes configurations
│   │   ├── apps                # Application manifests organized within namespace directories
│   │   ├── bootstrap           # Flux and Helmfile bootstrapping resources
│   │   ├── components          # Reusable Kustomize components
│   │   └── flux                # Core Flux configurations
│   └── talos               # SOPS-encrypted Talos Linux configurations
└── ...                 # Additional clusters
```

## 💣 Rebuild counter: 11

How many times I've had to nuke and re-build my cluster, either due to hardware failure or hasty updating.
