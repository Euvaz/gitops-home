# K8s backed by Talos Linux and Flux

This repository is the heart of my home [Kubernetes](https://kubernetes.io/) cluster.
[Talos Linux](https://www.talos.dev/) runs the nodes, [Flux](https://fluxcd.io/) applies every change I merge, and [SOPS](https://github.com/getsops/sops) encrypts the secrets, so the whole configuration can be public.

I use it to run my home services and to test new ideas.

## Overview

- [Core components](#core-components)
- [How it works](#how-it-works)
- [Why I built it this way](#why-i-built-it-this-way)
- [Repository structure](#repository-structure)
- [Rebuild counter](#rebuild-counter-11)

## Core components

- **Networking**: [Cilium](https://cilium.io/) with [Gateway API](https://gateway-api.sigs.k8s.io/), and [CoreDNS](https://coredns.io/)
- **Certificates**: [cert-manager](https://cert-manager.io/) with my own internal CA
- **Storage**: [Rook-Ceph](https://rook.io/)
- **Backups**: [VolSync](https://volsync.readthedocs.io/) with [restic](https://restic.net/)
- **Databases**: PostgreSQL, managed by the [Crunchy Data Postgres Operator](https://github.com/CrunchyData/postgres-operator)
- **Observability**: [Prometheus](https://prometheus.io/) and [Grafana](https://grafana.com/)
- **Dependency updates**: [Renovate](https://docs.renovatebot.com/)

## How it works

```mermaid
flowchart LR
    renovate[Renovate] --> pr[Pull request]
    me[Me] --> pr
    pr --> ci[Lint and schema checks]
    ci --> main[master branch]
    main --> flux[Flux]
    flux -->|decrypts with SOPS| cluster[Kubernetes cluster]
```

Nothing is exposed to the internet, so I reach every service over WireGuard.

## Why I built it this way

- **Talos Linux:** There is no SSH and no shell, so every node is managed through an API and a declared configuration.
- **Cilium for everything:** One project replaces kube-proxy, the load balancer, and the ingress controller, which leaves fewer parts to maintain.
- **My own CA:** I do not need a public domain for services that only I use.
  The CA can sign certificates only for my internal domain, so a leaked key could not be used to impersonate anyone else.
- **Disks matched by serial number:** Talos gives nodes new names after a fresh install, so matching serial numbers lets Ceph find its disks after a rebuild.
- **Backups outside the cluster:** They live on a separate NAS, so losing the cluster does not mean losing the data.

## Repository structure

```text
cluster/service/
├── kubernetes/
│   ├── apps/        # Applications, grouped by namespace
│   ├── bootstrap/   # Resources installed before Flux takes over
│   ├── components/  # Reusable Kustomize components
│   └── flux/        # Core Flux configuration
└── talos/           # SOPS-encrypted Talos Linux configurations
toolbox/             # Maintenance scripts
```

## Rebuild counter: 11

How many times I have nuked my cluster, either due to failing hardware or untimely upgrades.

> "The cost of failure is education."
>
> – Devin Carraway

Rebuild number 12 incoming.
