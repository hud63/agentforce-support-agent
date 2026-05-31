# Customer Service Agent Cleanup Inventory

This file separates source required for reproduction from generated or temporary artifacts. It is an inventory only; no cleanup has been executed.

## Keep

- `agentforce/customer-service-agent-golden-path/`
- `agentforce/agent-script-recipes/force-app/future_recipes/customerServiceAgent/` until this compact package is verified in a fresh deploy.
- `agentforce/agent-script-recipes/mdapi-flow/` until this compact package is verified in a fresh deploy.
- `agentforce/agent-script-recipes/force-app/main/shared/permissionsets/Agent_Script_Recipes_Data.permissionset-meta.xml`
- `handoff/issue-diagnosis.md` until its final notes are merged into the compact runbook.

## Safe Cleanup Candidates

These are generated history or temporary working folders. Delete only after confirming the compact golden path deploys and publishes successfully.

- `agentforce/customerServiceAgent-deployment/deploy-source/temp-compare/`
- `agentforce/customerServiceAgent-deployment/deploy-source/temp-retrieve/`
- `agentforce/customerServiceAgent-deployment/deploy-source/temp-verify/`
- `agentforce/customerServiceAgent-deployment/deploy-source/.sf/`
- `agentforce/customerServiceAgent-deployment/deploy-source/.claude/`
- `agentforce/customerServiceAgent-deployment/deploy-source/destructive/`
- `agentforce/customerServiceAgent-deployment/deploy-source/manifest/`
- `agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/aiAuthoringBundles/CustomerService_Agent/`
- `agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/bots/CustomerService_Agent/`
- `agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v1/`
- `agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v2/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v1/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v2/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v3/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v4/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v5/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v6/`
- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v7/`

## Keep Until Replaced

- `agentforce/agent-script-recipes/force-app/main/default/genAiPlannerBundles/CustomerService_Agent_v8/`
- `agentforce/agent-script-recipes/force-app/main/default/bots/CustomerService_Agent/`
- `agentforce/customerServiceAgent-deployment/csa_findings.md`
- `agentforce/customerServiceAgent-deployment/csa_progress.md`
- `agentforce/customerServiceAgent-deployment/csa_task_plan.md`

## Do Not Use As Canonical Source

- `agentforce/customerServiceAgent-deployment/deploy-source/force-app/main/default/aiAuthoringBundles/CustomerService_Agent/CustomerService_Agent.agent`
- `agentforce/customerServiceAgent-deployment/deploy-source/temp-retrieve/aiAuthoringBundles/CustomerService_Agent/CustomerService_Agent.agent`
- `agentforce/customerServiceAgent-deployment/deploy-source/temp-verify/aiAuthoringBundles/CustomerService_Agent/CustomerService_Agent.agent`

Those copies are older or retrieved working artifacts. The compact package uses the 342-line final source from `future_recipes/customerServiceAgent`.
