# tf-proj

Purpose
-------

`tf-proj` contains project-level Terraform that composes infrastructure modules and environment-specific configuration. It depends on organization-level outputs (tf-org) and provisions the live cloud resources used by applications (EKS, databases, search, messaging, IAM for IRSA, etc.).

Repository layout and purpose
-----------------------------

- `backend.tf`: Remote state backend configuration placeholder (e.g., S3/DynamoDB or remote state). Configure per-org before applying.
- `providers.tf`: Provider blocks and required provider constraints (AWS, Kubernetes, etc.).
- `main.tf`: Root composition file that wires modules together (calls to `modules/eks`, `modules/iam-irsa`, `modules/rds`, etc.).
- `variables.tf`: Root-level input variables (e.g., `region`, `enable_irsa`).
- `outputs.tf`: Root-level outputs to expose important values (kubeconfig, cluster name, OIDC provider ARN, DB endpoints).

Modules
-------

Modules provide isolated, reusable infrastructure components. Each module folder contains its own `main.tf`, `variables.tf`, and `outputs.tf` (or README placeholders until implemented).

- `modules/eks/` — EKS module
	- Purpose: Create the EKS cluster, node groups (managed or self-managed), and the OIDC provider required for IRSA.
	- Critical: ensure `enable_irsa = true` when creating the OIDC provider; IRSA requires a valid OIDC provider.

- `modules/iam-irsa/` — IRSA IAM roles
	- Purpose: Create IAM roles and policies bound to Kubernetes service accounts via OIDC trust policies.
	- Example roles to include: `user-service-role`, `tweet-service-role`, `search-indexer-role`.
	- Each role should set an `assume_role_policy` that trusts the EKS OIDC provider and restricts to a specific `namespace` and `serviceAccountName`.

- `modules/rds/` — RDS Postgres
	- Purpose: Provision Postgres (RDS) including subnet groups, security groups, parameter groups, and the DB instance or cluster.

- `modules/opensearch/` — OpenSearch / Elasticsearch
	- Purpose: Provision a search cluster (AWS OpenSearch Service or self-managed OpenSearch/Elasticsearch). Configure access, snapshots, and IAM policies.

- `modules/nats/` — NATS
	- Purpose: self-hosted NATS deployment resources (if you choose not to use a managed broker).

Environments
------------

Environment folders contain per-environment `terraform.tfvars` and any environment-specific overrides.

- `environments/dev/terraform.tfvars`: Development-specific variables (region, enable_irsa = true, smaller instance sizes).
- `environments/prod/terraform.tfvars`: Production-specific variables and stricter defaults.

How to use
----------

1. Configure `backend.tf` with your remote state backend (S3, etc.).
2. Review `providers.tf` and ensure AWS credentials/assume-role configuration is available to Terraform.
3. Set `enable_irsa = true` in environment tfvars to enable OIDC provider creation and IRSA support.
4. Implement or wire modules in `main.tf` (examples provided in module READMEs).


