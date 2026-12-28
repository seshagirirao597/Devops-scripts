# Linux and Kubernetes Shortcuts

A quick reference for common interactive Bash and `kubectl` commands. Replace values such as `NAMESPACE`, `POD`, and `DEPLOYMENT` with names from your environment.

## Bash aliases

Add these to `~/.bashrc`, then reload the file with `source ~/.bashrc`. Aliases apply to interactive Bash sessions; they are not automatically available inside scripts.

```bash
# Files and disk
alias ll='ls -alF'
alias la='ls -A'
alias dfh='df -h'
alias duh='du -h --max-depth=1'

# Processes, network, and logs
alias ports='ss -tulpn'
alias myip='ip -brief address'
alias journal-errors='sudo journalctl -p err -b'

# Kubernetes
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias kgn='kubectl get nodes'
alias kga='kubectl get all'
alias kctx='kubectl config current-context'
alias kns='kubectl config set-context --current --namespace'
```

## Useful Linux commands

```bash
# Find files and search text
find /path/to/search -type f -name '*.log'
grep -Rni 'search text' /path/to/directory

# Check processes, storage, and listening ports
ps aux
df -h
du -sh /path/to/directory
ss -tulpn

# Inspect a systemd service and its logs
sudo systemctl status SERVICE
sudo journalctl -u SERVICE -n 100 --no-pager
sudo journalctl -u SERVICE -f
```

## Useful Kubernetes commands

### Check cluster and workload state

```bash
kubectl config get-contexts
kubectl config current-context
kubectl cluster-info
kubectl get nodes -o wide
kubectl get namespaces
kubectl get pods -A -o wide
kubectl get deployments,services -n NAMESPACE
kubectl get events -n NAMESPACE --sort-by=.metadata.creationTimestamp
```

Check the current context before making changes, especially when working with multiple clusters.

### Investigate a workload

```bash
kubectl describe pod POD -n NAMESPACE
kubectl logs POD -n NAMESPACE
kubectl logs -f POD -n NAMESPACE
kubectl logs POD -n NAMESPACE --previous
kubectl exec -it POD -n NAMESPACE -- sh
```

For a pod with multiple containers, specify `-c CONTAINER` with `kubectl logs` or `kubectl exec`.

### Work with deployments

```bash
kubectl rollout status deployment/DEPLOYMENT -n NAMESPACE
kubectl rollout history deployment/DEPLOYMENT -n NAMESPACE
kubectl scale deployment/DEPLOYMENT --replicas=3 -n NAMESPACE
kubectl rollout undo deployment/DEPLOYMENT -n NAMESPACE
```

The scale and rollback commands change cluster state. Confirm the context and namespace first.

### Access a service locally

```bash
kubectl port-forward service/SERVICE 8080:80 -n NAMESPACE
```

While the command runs, connect to `http://localhost:8080`. Stop port forwarding with `Ctrl+C`.

## Kubernetes troubleshooting

Start with read-only checks and collect events and logs before restarting or changing resources. Confirm the cluster context and namespace so you do not inspect or modify the wrong environment:

```bash
kubectl config current-context
kubectl get pods -n NAMESPACE -o wide
kubectl get events -n NAMESPACE --sort-by=.metadata.creationTimestamp
kubectl describe pod POD -n NAMESPACE
```

### Common pod problems

| Status or symptom | What to check |
| --- | --- |
| `Pending` | `kubectl describe pod POD -n NAMESPACE`; check scheduling events, node capacity, node selectors/taints, and persistent volume claims with `kubectl get pvc -n NAMESPACE`. |
| `ImagePullBackOff` or `ErrImagePull` | Check the image name/tag and registry access in the pod description and events. Verify that any required image-pull secret exists; do not print or share secret contents. |
| `CrashLoopBackOff` | Read current and previous container logs, then inspect the pod description for exit codes, failed probes, and `OOMKilled`. |
| Pod is `Running` but not ready | Check readiness-probe events, container logs, service selectors, and whether the service has endpoints. |
| Service is unreachable | Compare the Service selector with pod labels, verify `port` and `targetPort`, inspect endpoints, and check applicable NetworkPolicies. |

```bash
# Current and previous logs; add -c CONTAINER when a pod has multiple containers
kubectl logs POD -n NAMESPACE
kubectl logs POD -n NAMESPACE --previous

# Check whether a Service has backing pods
kubectl get service SERVICE -n NAMESPACE -o yaml
kubectl get pods -n NAMESPACE --show-labels
kubectl get endpoints SERVICE -n NAMESPACE

# Check deployment rollout and recent ReplicaSets
kubectl rollout status deployment/DEPLOYMENT -n NAMESPACE
kubectl describe deployment DEPLOYMENT -n NAMESPACE
kubectl get replicasets -n NAMESPACE
```

### Node or cluster problems

```bash
kubectl get nodes -o wide
kubectl describe node NODE
kubectl get pods -n kube-system -o wide
kubectl get events -A --sort-by=.metadata.creationTimestamp
```

For a `NotReady` node, inspect its conditions and events first. If you have authorized host access, check the node's kubelet and container-runtime service logs on that host; the exact service names depend on the distribution.

Troubleshooting commands can expose application output and infrastructure details. Redact sensitive values before sharing logs. Avoid deleting pods or changing workloads until you understand the cause and have approval.

## Caution

Commands can reveal logs, process details, or cluster configuration. Use them only with authorized systems. Review commands that modify cluster state before running them, and avoid pasting secrets or sensitive output into tickets or public channels.
