# Private AKS Upgrade & Disaster Recovery SOP

1. Check available upgrades via `az aks get-upgrades -g rg-aks-prod -n aks-corp-prod-01 -o table`.
2. Ensure PodDisruptionBudgets (PDBs) allow at least 1 surge node during drain (`maxSurge: 33%`).
3. Upgrade control plane first, then `systempool`, then `userpool01` in wave order.
4. For regional DR, deploy an identical standby cluster in the paired Azure region synced from the same Flux v2 GitOps repository.
