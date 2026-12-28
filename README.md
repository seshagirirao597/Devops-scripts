# DevOps Scripts

A collection of shell scripts and command notes for installing and configuring common DevOps tools on Linux. The scripts are intended as starting points: review them and adapt versions, operating-system commands, paths, credentials, and network settings for your environment before use.

## Contents

| File | Purpose |
| --- | --- |
| `dockercompose.sh` | Installs Docker Compose v1.29.1 |
| `grafana.sh` | Installs Grafana Enterprise 9.4.7 and enables its service (Debian/Ubuntu package commands) |
| `helm.sh` | Downloads and runs the Helm 3 installation script |
| `jenkins.sh` | Adds the Jenkins RPM repository, installs Git, Java 17, and Jenkins, then starts the service |
| `jfrog.sh` | Adds the JFrog RPM repository, installs Artifactory OSS, and starts its service |
| `kops.sh` | Installs kOps and kubectl, configures AWS, and creates a kOps cluster with an S3 state store |
| `kubernetes.sh` | Installs the latest stable kubectl client for x86_64 or ARM64 |
| `linux-kubernetes-commands.md` | Bash aliases and common Linux and Kubernetes commands |
| `nexus.sh` | Installs Nexus Repository and configures a systemd service |
| `promethous.sh` | Installs Prometheus, writes its configuration and systemd service, and starts it |
| `sonar.sh` | Installs SonarQube under `/opt` and prepares its service account |
| `terrafrom.sh` | Installs Terraform from HashiCorp's Amazon Linux repository and runs `aws configure` |
| `trivy.txt` | Trivy v0.18.3 installation command notes |

## Requirements

- A Linux host with Bash. These scripts are not intended to run directly in Windows PowerShell.
- Network access to the package repositories and download URLs used by each script.
- `sudo` or root access for package installation, system directories, and service management.
- The appropriate package manager and service manager for the target distribution. Commands vary between Debian/Ubuntu and RPM-based distributions.
- For AWS-related scripts, the AWS CLI, an AWS account, and credentials with the required permissions.

## Usage

Review the selected script first, then run only that script on a compatible Linux host:

```bash
chmod +x kubernetes.sh
./kubernetes.sh
```

Replace `kubernetes.sh` with the script you intend to run. `trivy.txt` contains commands rather than an executable script.

Some scripts prompt for input or require manual setup. For example, `aws configure` prompts for AWS credentials and a default region. The SonarQube startup command is left as a manual step in `sonar.sh`.

## Important notes

- **These scripts make system changes.** They may install packages, move files into system directories, change ownership, create users, write service definitions, and enable or start services. Do not run every script as a batch.
- **Review pinned versions before installing.** Several scripts use fixed or older tool versions. Confirm that each version is supported and appropriate for your environment.
- **Protect credentials and access.** Do not put AWS credentials, passwords, or other secrets in these files or commit them to the repository. Use least-privilege AWS permissions.
- **Check cloud costs.** `kops.sh` creates an S3 bucket and requests a Kubernetes cluster with EC2 instances. Update the example bucket and cluster names, confirm the region and permissions, and review expected charges before running it. The script does not remove the created resources.
- **Configure network access deliberately.** Prometheus is configured to scrape `localhost:9100`, `worker-1:9100`, and `worker-2:9100`; ensure those names resolve and that firewall rules allow only the required traffic.
- **Use supported operating systems and architectures.** The Grafana script uses an AMD64 Debian package; Prometheus uses an AMD64 archive. Other scripts also contain distribution-specific package and service commands. Validate compatibility before use.
- **Keep services secure.** Restrict service ports and default access, replace any sample credentials, and avoid broad file permissions.
