param(
    [string] $TargetOrg = 'neworg',
    [string] $AgentApiName = 'CustomerService_Agent',
    [string] $RuntimeUsername = 'agent.user.50c89419d125@agentforce.com',
    [switch] $SkipActivate,
    [switch] $SkipPermsetAssign
)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Push-Location $projectRoot

function Invoke-Sf {
    param([string[]] $Arguments)

    Write-Host ('sf ' + ($Arguments -join ' '))
    & sf @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "sf command failed with exit code $LASTEXITCODE"
    }
}

try {
    Invoke-Sf @(
        'project', 'deploy', 'start',
        '--source-dir', 'force-app/main/default/objects',
        '--source-dir', 'force-app/main/default/classes',
        '--source-dir', 'force-app/main/default/flows',
        '--source-dir', 'force-app/main/default/permissionsets',
        '--test-level', 'RunSpecifiedTests',
        '--tests', 'IssueClassifierTest',
        '--target-org', $TargetOrg
    )

    Invoke-Sf @(
        'project', 'deploy', 'start',
        '--metadata-dir', 'mdapi-flow',
        '--target-org', $TargetOrg
    )

    if (-not $SkipPermsetAssign) {
        Invoke-Sf @(
            'org', 'assign', 'permset',
            '--name', 'Agent_Script_Recipes_Data',
            '--on-behalf-of', $RuntimeUsername,
            '--target-org', $TargetOrg
        )
    }

    Invoke-Sf @(
        'agent', 'validate', 'authoring-bundle',
        '--api-name', $AgentApiName,
        '--target-org', $TargetOrg
    )

    Invoke-Sf @(
        'agent', 'publish', 'authoring-bundle',
        '--api-name', $AgentApiName,
        '--target-org', $TargetOrg,
        '--json'
    )

    if (-not $SkipActivate) {
        $query = "SELECT Id, VersionNumber, Status FROM BotVersion WHERE BotDefinition.DeveloperName = '$AgentApiName' ORDER BY VersionNumber DESC LIMIT 1"
        Write-Host "sf data query --target-org $TargetOrg --query `"$query`" --json"
        $versionJson = & sf data query --target-org $TargetOrg --query $query --json
        if ($LASTEXITCODE -ne 0) {
            throw "Could not query latest BotVersion."
        }

        $versionResult = $versionJson | ConvertFrom-Json
        $latestVersion = $versionResult.result.records[0].VersionNumber
        if (-not $latestVersion) {
            throw "Latest BotVersion query returned no VersionNumber."
        }

        Invoke-Sf @(
            'agent', 'activate',
            '--api-name', $AgentApiName,
            '--version', "$latestVersion",
            '--target-org', $TargetOrg,
            '--json'
        )
    }
}
finally {
    Pop-Location
}
