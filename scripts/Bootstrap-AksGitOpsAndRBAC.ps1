<#
.SYNOPSIS
    Enables Flux v2 GitOps on a Private AKS cluster and configures a Kustomization sync.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$ResourceGroupName,
    [Parameter(Mandatory)] [string]$ClusterName,
    [Parameter(Mandatory)] [string]$GitRepoUrl,
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'

az k8s-extension create `
  --resource-group $ResourceGroupName `
  --cluster-name $ClusterName `
  --cluster-type managedClusters `
  --name flux `
  --extension-type microsoft.flux

az k8s-configuration flux create `
  --resource-group $ResourceGroupName `
  --cluster-name $ClusterName `
  --cluster-type managedClusters `
  --name corp-gitops-config `
  --namespace flux-system `
  --scope cluster `
  --url $GitRepoUrl `
  --branch $Branch `
  --kustomization name=erp-prod path=./gitops/base prune=true sync_interval=5m

Write-Host "Flux v2 GitOps bootstrapped cleanly on $ClusterName." -ForegroundColor Green
