$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..')
$candidates = @(
    'agentforce/customerServiceAgent-deployment/deploy-source/temp-compare',
    'agentforce/customerServiceAgent-deployment/deploy-source/temp-retrieve',
    'agentforce/customerServiceAgent-deployment/deploy-source/temp-verify',
    'agentforce/customerServiceAgent-deployment/deploy-source/.sf',
    'agentforce/customerServiceAgent-deployment/deploy-source/.claude',
    'agentforce/customerServiceAgent-deployment/deploy-source/destructive',
    'agentforce/customerServiceAgent-deployment/deploy-source/manifest',
    'agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/aiAuthoringBundles/CustomerService_Agent',
    'agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/bots/CustomerService_Agent',
    'agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v1',
    'agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v2',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v1',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v2',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v3',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v4',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v5',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v6',
    'agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v7'
)

foreach ($candidate in $candidates) {
    $path = Join-Path $root $candidate
    if (Test-Path -LiteralPath $path) {
        $item = Get-Item -LiteralPath $path
        $bytes = if ($item.PSIsContainer) {
            (Get-ChildItem -LiteralPath $path -Recurse -File | Measure-Object -Property Length -Sum).Sum
        } else {
            $item.Length
        }
        if ($null -eq $bytes) {
            $bytes = 0
        }
        Write-Output ("EXISTS`t{0}`t{1}" -f $bytes, $candidate)
    } else {
        Write-Output ("MISSING`t0`t{0}" -f $candidate)
    }
}
