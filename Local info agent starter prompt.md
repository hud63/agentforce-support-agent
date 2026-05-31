You are helping me create and deploy a real Salesforce Agentforce agent.

Do not use this repo for deployment:
https://github.com/forcedotcom/afv-library/tree/main/samples

Reason:
That `/samples` folder contains sample apps, UI bundles, mobile/web app templates, Experience Cloud assets, and placeholder Agentforce Conversation Client examples. Those are Agentforce-adjacent, but they are not clean deployable Agentforce agents. Do not deploy those samples unless I explicitly ask for UI bundle or mobile app samples.

Use this repo instead:
https://github.com/forcedotcom/afdx-pro-code-testdrive

Reason:
This repo is Salesforce’s Agentforce DX Pro-Code Testdrive. Its README says it contains a pre-built Agentforce agent called “Local Info Agent” for the Coral Cloud Resort application, built with Agent Script and Agentforce DX.

Target org alias:
neworg

Primary goal:
Deploy the official pre-built Agentforce agent from `forcedotcom/afdx-pro-code-testdrive` and prove it works before doing anything else.

Very important rules:
1. Do not repair or modify my old `Acct_Health` agent.
2. Do not hand-edit generated GenAiPlannerBundle router/planner metadata unless the official sample README explicitly says to.
3. Do not use `sf agent activate` output alone as proof that the agent is live.
4. Do not claim success because the CLI says “Succeeded.”
5. Every step must be verified against actual org state.
6. Stop immediately on the first unexplained failure and show me the exact command and raw error.
7. Do not proceed to another sample or another agent until this first official agent passes all proof checks.

Start here:

git clone https://github.com/forcedotcom/afdx-pro-code-testdrive.git
cd afdx-pro-code-testdrive

Verify the target org:
sf org display --target-org neworg

Confirm prerequisites from the README before deploying:
- Salesforce CLI is installed.
- Node.js is v20 or later.
- The org has Einstein enabled.
- Agentforce is enabled in Setup.
- I am using the target org alias `neworg`.

Then follow the repo README exactly.

Before deploying, inspect the local project and identify the actual Agentforce metadata. A real deployable Agentforce agent should involve Agentforce-related metadata such as:
- Bot
- BotVersion
- GenAiPlannerBundle
- Authoring bundle / Agent Script, if present
- Apex / Flow / Prompt Template actions, if present

Salesforce CLI/plugin docs say high-level Agentforce agents are defined by Bot, BotVersion, and GenAiPlannerBundle metadata, and the GenAiPlannerBundle defines topics and actions. Use that as the standard for deciding whether something is a real Agentforce agent.

Required proof gates:

PROOF GATE 1 — Local source proof
Before deploying, print the files that define the agent:
find force-app -type f | grep -Ei "bot|botVersion|genAiPlanner|authoring|agent|flow|prompt|class"

Then summarize:
- agent API name
- agent label
- version number, if visible
- topics/actions found
- dependent Apex/Flow/Prompt Template assets

Do not continue if you cannot identify an actual Agentforce agent in the source.

PROOF GATE 2 — Deploy proof
Deploy only according to the official README. Prefer the repo’s own setup script if the README requires it.

If using direct deploy, use commands like:
sf project deploy start --source-dir force-app --target-org neworg --wait 30

After deploy, do not trust “Succeeded” alone.

PROOF GATE 3 — Retrieve-back proof
Retrieve the deployed agent metadata back from the org into a separate clean folder and diff/inspect it.

Example:
mkdir -p /tmp/verify-afdx-agent
cd /tmp/verify-afdx-agent
sf project generate --name verify-afdx-agent
cd verify-afdx-agent

sf project retrieve start \
  -m Bot \
  -m BotVersion \
  -m GenAiPlannerBundle \
  --target-org neworg

Then search retrieved metadata:
grep -R "Local Info\|Local_Info\|GenAiPlannerBundle\|BotVersion\|topic\|action" force-app || true

Required result:
The retrieved org metadata must show the deployed agent metadata. If it does not, stop and report that deploy did not actually land in the org.

PROOF GATE 4 — Org state proof
Query org state for the Bot/BotVersion if supported by this org.

Try:
sf data query --target-org neworg --query "SELECT Id, DeveloperName, MasterLabel FROM BotDefinition ORDER BY LastModifiedDate DESC LIMIT 20"

Then try:
sf data query --target-org neworg --query "SELECT Id, VersionNumber, Status, LastModifiedDate FROM BotVersion ORDER BY LastModifiedDate DESC LIMIT 20"

If object or field names differ, do not guess silently. Report the error and use retrieve-back metadata plus UI verification instead.

Required result:
There must be visible evidence of the new sample agent/bot and a version with updated LastModifiedDate.

PROOF GATE 5 — Activation proof
If the README says to activate the agent, activate it using the README instructions.

If using CLI:
sf agent activate --api-name <ACTUAL_AGENT_API_NAME> --version <ACTUAL_VERSION> --target-org neworg

But do not treat that as proof.

Immediately verify activation in at least two ways:
1. Query/retrieve BotVersion status if possible.
2. Ask me to check the Agentforce Builder UI and confirm:
   - agent appears
   - agent version is active
   - timestamp changed
   - status is active/published

Do not continue unless activation is proven outside the activate command’s success text.

PROOF GATE 6 — Runtime preview proof
Use Salesforce CLI agent preview only after activation is verified.

Use:
sf agent preview --api-name <ACTUAL_AGENT_API_NAME> --target-org neworg --use-live-actions --apex-debug

Send at least three test utterances:
1. "Hello"
2. "What can you help me with?"
3. A sample-specific utterance from the README for the Local Info Agent / Coral Cloud Resort use case.

Required result:
The agent must return non-blank natural-language responses.
If it has actions, at least one sample-specific utterance must route to the expected topic/action.
If Apex/Flow actions are involved, verify logs or action output.

Hard stop conditions:
- Agent does not appear in retrieved metadata.
- Agent does not appear in UI.
- BotVersion remains inactive.
- UI timestamp does not change after supposed activation.
- Preview returns blank/silent responses.
- CLI says success but org state/UI disagrees.

Deliverable format:
At the end, report:

1. Repo used
2. Agent name/API name
3. Exact commands run
4. Deploy result
5. Retrieve-back verification result
6. Bot/BotVersion/org-state verification result
7. UI verification result
8. Preview test results
9. Whether the agent is actually working
10. Any manual setup still required

Do not move on to any other sample until the official Local Info Agent is proven working.

---

## Postmortem: Why the official Agentforce DX sample worked but `Acct_Health` failed

The successful agent was created from Salesforce’s current Agent Script / Agentforce DX sample structure. Its runtime trace showed the expected execution path:

Input → Reasoning → Agent Router → Transition to Subagent → Local Events → Output Evaluation → Grounded Output

This proved that the agent’s Bot, BotVersion, GenAiPlannerBundle, router, subagent map, and runtime activation were aligned.

The earlier `Acct_Health` agent failed because its metadata was not internally consistent. It was created through a script/import path that generated a planner bundle using an `agent_router` / HyperClassifier-style routing configuration. The active version appeared valid in metadata, but at runtime the router did not select a topic/subagent. As a result, all utterances returned blank responses, including generic inputs like "Hello." No Apex debug logs were produced, which proved the Apex actions were never invoked.

In other words, `Acct_Health` was not primarily an Apex or permission-set failure. It was a planner/router/runtime activation failure.

### Key difference

The working sample had a valid Agentforce control flow:

- Bot and BotVersion existed.
- GenAiPlannerBundle matched the active BotVersion.
- Agent Router successfully selected a subagent.
- Runtime trace showed `Transition to Subagent`.
- Output evaluation completed and eventually produced a `GROUNDED` response.

The broken agent had an invalid or stale control flow:

- BotVersion showed active or deployable state inconsistently.
- CLI activation messages were not reliable proof of UI/runtime activation.
- The planner bundle used a problematic generated router configuration.
- The router failed before reaching any topic/action.
- Apex actions were never called.
- Preview returned blank/silent responses.

### Practical lesson

For Agentforce agents, a successful Salesforce CLI deploy is not enough. A working agent must prove all three layers:

1. Metadata layer:
   Bot, BotVersion, and GenAiPlannerBundle deploy and retrieve back from the org.

2. Runtime activation layer:
   The active version changes in Agentforce Builder/UI or can be independently verified through org metadata/query.

3. Conversation execution layer:
   Agent preview shows:
   Input → Reasoning → Agent Router → Transition to Subagent → Action/Local Events → Output Evaluation → Grounded response.

If the trace does not show a transition to a topic/subagent, do not debug Apex first. The agent is failing before business logic is reached.

---

## Agentforce deployment rule

Do not trust CLI deploy or activation output by itself.

A real Agentforce agent is not just Apex, Flow, or permission sets. Salesforce defines the agent through Bot, BotVersion, and GenAiPlannerBundle metadata. The GenAiPlannerBundle contains the planner/subagent/action map used by the LLM runtime. If those pieces are out of sync, the agent can appear deployed or active but still return blank responses.

A deployment is considered successful only when:

- the agent metadata can be retrieved back from the org,
- the intended BotVersion is active in the UI/runtime,
- preview returns a non-blank response to "Hello",
- preview returns a useful response to "What can you help me with?",
- a task-specific utterance routes to the expected subagent/action,
- the trace shows `Agent Router → Transition to Subagent`,
- and output evaluation reaches `GROUNDED`.

If Apex logs are absent, the failure is probably routing/planner activation, not Apex.