# Customer Service Agent Golden Path

This folder is the compact source package for reproducing the working `CustomerService_Agent` flow without carrying the whole upstream clone or the temporary deployment workspace.

## Source Of Truth

- Authoring bundle: `force-app/main/default/aiAuthoringBundles/CustomerService_Agent/CustomerService_Agent.agent`
- Runtime dependency package: `force-app/main/default`
- Renamed Create Case workaround: `mdapi-flow/flows/Asr_CreateCase.flow`
- Reference-only upstream artifacts: `reference-only/`
- Public web chat setup: `WEB_CHAT_GOLDEN_PATH.md`

The active working agent was proven on version 8 with live action calls for `fetch_customer`, `classify_issue`, `search_knowledge_base`, and `create_case`. The Builder counters that show `Instructions 0` and `Actions 0` on script-generated subagent cards are not the verification signal. Use the trace entries that say `Action Launched` plus a Salesforce record query.

## Build Pattern For New Agents

1. Start from the `.agent` structure in `CustomerService_Agent.agent`: `system`, `config`, `variables`, `start_agent`, subagents, action blocks, `before_reasoning`, and guarded transitions.
2. Define object fields, flows, Apex invocables, permission set access, and sample data before publishing the agent.
3. Capture user-provided values with `@utils.setVariables` before a tool depends on them.
4. Put must-run business actions in `before_reasoning`; do not rely only on natural-language instructions.
5. Deploy dependencies before publishing the authoring bundle.
6. Assign data access to the Agentforce runtime user, not only to the admin user.
7. Publish, activate the explicit version, then verify with live action traces and Salesforce record queries.

## Default Deploy Order

Run these from this folder.

One-command path:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass `
  -File scripts/publish-customer-service-agent.ps1 `
  -TargetOrg neworg `
  -RuntimeUsername agent.user.50c89419d125@agentforce.com
```

Manual path:

```powershell
sf project deploy start `
  --source-dir force-app/main/default/objects `
  --source-dir force-app/main/default/classes `
  --source-dir force-app/main/default/flows `
  --source-dir force-app/main/default/permissionsets `
  --test-level RunSpecifiedTests `
  --tests IssueClassifierTest `
  --target-org neworg

sf project deploy start `
  --metadata-dir mdapi-flow `
  --target-org neworg

sf org assign permset `
  --name Agent_Script_Recipes_Data `
  --on-behalf-of agent.user.50c89419d125@agentforce.com `
  --target-org neworg

sf agent validate authoring-bundle `
  --api-name CustomerService_Agent `
  --target-org neworg

sf agent publish authoring-bundle `
  --api-name CustomerService_Agent `
  --target-org neworg `
  --json
```

After publish, get the new version number from the publish output or the BotVersion query, then activate explicitly.

```powershell
sf agent activate `
  --api-name CustomerService_Agent `
  --version <NEW_VERSION_NUMBER> `
  --target-org neworg `
  --json
```

## Live Verification Prompt

Use Builder preview or CLI preview with live actions enabled.

```text
My customer id is CUST-001. I have an urgent login/password issue and cannot access my account. Please classify the issue, search the knowledge base, and create a support case. Do not just describe the plan.
```

Pass criteria:

- Trace shows `Action Launched: fetch_customer`.
- Trace shows `Action Launched: classify_issue`.
- Trace shows `Action Launched: search_knowledge_base`.
- Trace shows `Action Launched: create_case`.
- A new `Case` exists with the expected customer, issue type, priority, subject, and status.

## Known Sharp Edges

- `flow://CreateCase` was not safe in this org because publisher resolution collided with a managed package flow. Use `flow://Asr_CreateCase`.
- `CustomerServiceAgentFlowTest.cls` is kept under `reference-only` because it still targets `CreateCase` and `ASR_Survey_Log__c` directly. Normalize it before using it as a required deployment test.
- `Agent_Script_Recipes_App` failed for the Einstein Agent runtime user because that license had no standard app allowance. `Agent_Script_Recipes_Data` was the permission set required for runtime execution.
- The upstream `.forceignore` excluded `future_recipes`; this compact project has its own `.forceignore` and uses `force-app/main/default` to avoid that trap.
