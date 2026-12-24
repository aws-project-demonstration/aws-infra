# BankNifty Intelligence Platform — AWS Infrastructure

This repository contains the Terraform implementation of the AWS infrastructure supporting the **BankNifty Intelligence Platform**.

The platform uses Amazon EKS to run containerized BankNifty data collection and analysis workloads, Amazon RDS PostgreSQL for persistent market data storage, AWS Systems Manager Parameter Store and AWS Secrets Manager for application configuration and credentials, and Grafana on EC2 for data visualization.

Infrastructure is provisioned using Terraform and delivered through GitHub Actions. Argo CD connects the Kubernetes environment with the GitOps repository to manage application deployments.

The objective is to demonstrate how AWS services integrate to form a complete application platform, from networking and compute provisioning to workload identity, persistent storage, configuration management, monitoring and GitOps-based delivery.

## Architecture

![BankNifty Intelligence Platform AWS Architecture](https://github.com/aws-project-demonstration/aws-infra/blob/main/Banknifty-AWS-Architecture.png)

## Infrastructure Components and Deployment Flow

Infrastructure is provisioned in the following order. Each component builds on the resources and capabilities established by the previous components.

### 1. `vpc`

Creates the network foundation for the platform, including the VPC, subnets, routing and internet connectivity components.

EKS worker nodes, RDS and Grafana EC2 use this network to communicate while remaining within their intended network boundaries.

### 2. `eks-cluster`

Creates the Amazon EKS control plane inside the VPC using the networking resources provisioned in the previous stage.

It provides the Kubernetes management layer required to schedule, operate and manage the platform workloads.

### 3. `security-groups`

Defines and manages network access between the EKS control plane, worker nodes, RDS and other infrastructure components.

These rules establish the permitted communication paths, allowing application workloads and monitoring services to access only the required resources and ports.

### 4. `eks-managed-nodegroup`

Creates the EC2-backed managed node groups that provide compute capacity to the EKS cluster.

The node groups host Kubernetes workloads, separating platform components such as Argo CD from application workloads according to their scheduling requirements.

### 5. `eks-addons`

Installs and configures the required EKS cluster add-ons to provide supporting Kubernetes and AWS integration capabilities.

These add-ons extend the EKS environment with the functionality required to operate the application platform.

### 6. `pod-identity`

Configures Amazon EKS Pod Identity to associate Kubernetes service accounts with IAM roles.

This allows application pods to access required AWS services, including SSM Parameter Store and Secrets Manager, using workload-specific permissions instead of relying on long-lived AWS credentials.

### 7. `rds`

Provisions the PostgreSQL RDS database within the VPC for persistent storage of BankNifty option-chain snapshots, analysis results and generated signals.

The database password is generated and managed through AWS Secrets Manager, while RDS connection configuration and the secret ARN are made available to the application through SSM Parameter Store.

### 8. `ssm`

Creates and manages AWS Systems Manager Parameter Store resources containing application configuration, including RDS connection details and the Secrets Manager secret ARN.

The application retrieves these parameters using its EKS Pod Identity permissions, then accesses the corresponding database credentials from Secrets Manager. The Upstox access token is managed manually for security reasons and is not automatically provisioned by this Terraform component.

### 9. `grafana-ec2`

Provisions the EC2 instance hosting the self-managed Grafana monitoring and visualization platform.

Grafana connects to PostgreSQL RDS using a dedicated read-only database account, allowing dashboards to visualize market data without requiring write access to application tables.

### 10. `argocd-setup`

Installs Argo CD inside the EKS cluster to establish the GitOps continuous delivery capability.

Argo CD acts as the deployment controller that monitors the GitOps repository and reconciles Kubernetes resources with the desired configuration stored in Git.

### 11. `argocd-bootstrap`

Bootstraps Argo CD applications and connects the EKS cluster to the GitOps repository.

This establishes the initial application delivery configuration, allowing subsequent Kubernetes deployment changes to be managed through Git rather than manually applied to the cluster.

## How the Infrastructure Works Together

The infrastructure components form a dependency chain rather than operating as independent AWS services.

- **Networking and compute:** The VPC provides the network foundation, EKS provides the Kubernetes control plane, and managed node groups provide the compute capacity required to run workloads.
- **Network security:** Security groups define the communication paths between Kubernetes, RDS and Grafana.
- **Workload identity:** EKS Pod Identity connects Kubernetes service accounts to IAM roles, enabling applications to access AWS services without embedding static AWS credentials.
- **Database and credentials:** RDS provides persistent PostgreSQL storage, while Secrets Manager manages the dynamically generated database password.
- **Application configuration:** SSM Parameter Store provides RDS connection configuration and the Secrets Manager secret ARN, allowing the application to locate its database credentials without storing the password directly in application configuration.
- **External API authentication:** The Upstox access token is managed manually for security reasons and is not automatically provisioned by Terraform.
- **Visualization:** Grafana runs independently on EC2 and queries RDS to visualize the data collected and processed by the application.
- **GitOps delivery:** Argo CD connects the running EKS environment to the GitOps repository and continuously reconciles Kubernetes resources.

## Application and Infrastructure Delivery

The project uses three separate GitHub repositories to maintain clear ownership of infrastructure, application code and Kubernetes deployment configuration.

### `aws-infra`

Provisions AWS infrastructure and supporting platform components using Terraform.

### `application-repository`

Contains the Python application, Dockerfile and GitHub Actions workflow for building and publishing container images.

### `gitops-repository`

Contains Helm charts, Kubernetes manifests and Argo CD application configuration.

### Infrastructure CI/CD

Infrastructure deployment is automated through GitHub Actions workflows stored under `.github/workflows`.

- `terraform-deploy-workflow.yml` — Initiates Terraform deployment workflows when infrastructure changes are pushed.
- `terraform-destroy-workflow.yml` — Provides the workflow for infrastructure destruction when required.
- `terraform-reusable-workflow.yml` — Contains reusable Terraform execution logic for initialization, validation, planning and applying changes.

GitHub Actions authenticates to AWS using GitHub OIDC and an IAM role, avoiding the need to store long-lived AWS access keys in the repository.

### Application CI/CD and GitOps

The application delivery process connects all three repositories:

1. Application code is pushed to `application-repository`.
2. GitHub Actions builds the Docker image.
3. The workflow authenticates to AWS using OIDC and publishes the image to Amazon ECR.
4. The workflow updates the image reference in `gitops-repository`.
5. Argo CD detects the GitOps configuration change.
6. Argo CD reconciles the Kubernetes deployment in EKS.
7. Kubernetes pulls the image from ECR and schedules the application workload on the managed node groups.

This separates infrastructure provisioning, application build and Kubernetes deployment while allowing all three workflows to operate as one delivery system.

## Data Flow

The BankNifty application uses the AWS infrastructure to collect, process, persist and visualize market data.

1. The Python application runs as a containerized workload inside Amazon EKS.
2. The application uses EKS Pod Identity to retrieve its required AWS configuration and database credentials.
3. RDS connection parameters and the Secrets Manager secret ARN are retrieved from SSM Parameter Store.
4. The application retrieves the database password from Secrets Manager using the secret ARN.
5. The Upstox access token is supplied through the manually managed credential configuration.
6. The application communicates with the Upstox API to retrieve BankNifty option-chain data.
7. The application processes the data and stores snapshots and analysis results in PostgreSQL RDS.
8. Grafana, running on EC2, connects to RDS using a dedicated read-only database account.
9. Grafana dashboards display the collected and processed market data.

This separates market-data collection and processing from visualization while keeping PostgreSQL as the central persistent data store.

## Security Architecture

Security is implemented across identity, network and data-access boundaries.

- **GitHub OIDC:** Allows GitHub Actions to assume an IAM role using temporary credentials for infrastructure and application workflows.
- **EKS Pod Identity:** Provides workload-specific AWS permissions to Kubernetes service accounts.
- **Security Groups:** Restrict network communication between EKS, RDS and Grafana.
- **AWS Systems Manager Parameter Store:** Stores application configuration, RDS connection details and the Secrets Manager secret ARN.
- **AWS Secrets Manager:** Manages the dynamically generated RDS database password.
- **Upstox access token:** Managed manually for security reasons rather than automatically provisioned through Terraform.
- **RDS:** Runs within the VPC with database access controlled through network rules and database-level permissions.
- **Grafana database account:** Uses read-only permissions to query application data without modifying the database.

These controls work together: IAM governs AWS API access, security groups govern network connectivity, Secrets Manager protects database credentials, and PostgreSQL permissions govern database operations.

## Terraform Repository Structure

### `.github/workflows`

Contains GitHub Actions workflows for Terraform deployment, destruction and reusable execution.

### `vpc`

Creates the VPC networking and connectivity foundation.

### `eks-cluster`

Provisions the Amazon EKS control plane.

### `security-groups`

Manages centralized network access rules.

### `eks-managed-nodegroup`

Creates EC2-backed EKS worker node groups.

### `eks-addons`

Manages supporting EKS add-ons and cluster integrations.

### `pod-identity`

Creates IAM associations for Kubernetes workloads using EKS Pod Identity.

### `ecr`

Manages Amazon ECR repository infrastructure for application container images.

### `rds`

Provisions PostgreSQL RDS infrastructure and database credential integration with Secrets Manager.

### `ssm`

Manages Systems Manager Parameter Store application configuration and database secret references.

### `grafana-ec2`

Provisions the EC2 infrastructure hosting self-managed Grafana.

### `argocd-setup`

Installs Argo CD inside EKS.

### `argocd-bootstrap`

Configures initial Argo CD applications and GitOps repository integration.

## Technology Stack

**Cloud Provider**
- Amazon Web Services

**Infrastructure as Code**
- Terraform

**Networking**
- VPC
- Subnets
- Route Tables
- Internet Gateway
- NAT Gateway

**Kubernetes and Compute**
- Amazon EKS
- EC2
- EKS Managed Node Groups
- EKS Add-ons
- EKS Pod Identity

**Container Registry**
- Amazon ECR

**Database**
- Amazon RDS PostgreSQL

**Configuration and Secrets Management**
- AWS Systems Manager Parameter Store
- AWS Secrets Manager

**Monitoring and Visualization**
- Self-managed Grafana on EC2

**CI/CD and GitOps**
- GitHub Actions
- AWS IAM
- GitHub OIDC
- Argo CD
- Helm

**Market Data Provider**
- Upstox API