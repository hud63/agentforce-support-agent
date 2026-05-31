# Customer Service Agent Web Chat Golden Path

Use this when the goal is: publish an Agentforce service agent and test it from the public Experience Cloud site chat widget, not just Builder preview.

## Working Target

- Public site: `https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/support/s/`
- Salesforce org alias: `neworg`
- Agent API name: `CustomerService_Agent`
- Agent label: `Customer Service Agent`
- Messaging channel developer name: `Customer_service_agent`
- Experience site name: `Customer Support`
- Experience bundle: `Customer_Support1`
- URL prefix: `support`
- Fallback queue developer name: `Customer_Service_Fallback`
- Messaging service channel developer name: `sfdc_livemessage`

## What Actually Has To Exist

The web widget only works when all of these are true:

1. The Agentforce agent has an active `BotVersion`.
2. The Messaging Channel points directly at the Agentforce service agent.
3. The fallback queue exists and supports `MessagingSession`.
4. The fallback queue has a `QueueRoutingConfig`.
5. The Messaging service channel has at least one `ServicePresenceStatus`.
6. The Experience site is live, guest-visible, and loads the Embedded Messaging bootstrap script.
7. The browser test starts a fresh chat session, not a stale failed embedded messaging session.

If the widget says `Agents are not available. Try again later.`, the site embed can still be correct. That error usually means channel routing, queue routing, or presence setup is incomplete.

## Minimal Setup Order

Run from `agentforce/customer-service-agent-golden-path`.

### 1. Publish and Activate the Agent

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

sf agent publish authoring-bundle `
  --api-name CustomerService_Agent `
  --target-org neworg `
  --json

sf agent activate `
  --api-name CustomerService_Agent `
  --version <NEW_VERSION_NUMBER> `
  --target-org neworg `
  --json
```

Check active version:

```powershell
sf data query --target-org neworg --query "SELECT Id, BotDefinitionId, DeveloperName, Status FROM BotVersion WHERE BotDefinition.DeveloperName='CustomerService_Agent' ORDER BY DeveloperName DESC LIMIT 10"
```

Expected: newest version has `Status = Active`.

### 2. Set Messaging Channel To Native Agentforce Routing

The Messaging Channel metadata must use the native Agentforce service agent handler. Do not leave it routed to a custom Omni flow for this use case.

`force-app/main/default/messagingChannels/Customer_service_agent.messagingChannel-meta.xml` must include:

```xml
<sessionHandlerAsa>CustomerService_Agent</sessionHandlerAsa>
<sessionHandlerQueue>Customer_Service_Fallback</sessionHandlerQueue>
<sessionHandlerType>AgentforceServiceAgent</sessionHandlerType>
```

Deploy it:

```powershell
sf project deploy start `
  --source-dir force-app/main/default/messagingChannels `
  --target-org neworg `
  --json
```

Confirm it points to the agent:

```powershell
sf data query --target-org neworg --query "SELECT Id, DeveloperName, IsActive, SessionHandlerId, FallbackQueueId FROM MessagingChannel WHERE DeveloperName='Customer_service_agent'"
```

Expected:

- `IsActive = true`
- `SessionHandlerId` is the `BotDefinition` id for `CustomerService_Agent`
- `FallbackQueueId` is not blank

### 3. Create The Routing Records Salesforce Does Not Make Obvious

This is the part that fixed `Agents are not available`.

```powershell
$routing = sf data query --target-org neworg --query "SELECT Id FROM QueueRoutingConfig WHERE DeveloperName='Customer_Service_Agent_Routing_Configuration' LIMIT 1" --json | ConvertFrom-Json
if ($routing.result.totalSize -eq 0) {
  $created = sf data create record --target-org neworg --sobject QueueRoutingConfig --values "DeveloperName='Customer_Service_Agent_Routing_Configuration' MasterLabel='Customer Service Agent Routing Configuration' RoutingPriority=1 RoutingModel='MostAvailable' CapacityWeight=2" --json | ConvertFrom-Json
  $routingId = $created.result.id
} else {
  $routingId = $routing.result.records[0].Id
}

sf data update record `
  --target-org neworg `
  --sobject Group `
  --record-id 00GdM00000POvunUAD `
  --values "QueueRoutingConfigId='$routingId'"

$presence = sf data query --target-org neworg --query "SELECT Id FROM ServicePresenceStatus WHERE DeveloperName='Available' LIMIT 1" --json | ConvertFrom-Json
if ($presence.result.totalSize -eq 0) {
  $createdPresence = sf data create record --target-org neworg --sobject ServicePresenceStatus --values "DeveloperName='Available' MasterLabel='Available'" --json | ConvertFrom-Json
  $presenceId = $createdPresence.result.id
} else {
  $presenceId = $presence.result.records[0].Id
}

$link = sf data query --target-org neworg --query "SELECT Id FROM ServiceChannelStatus WHERE ServiceChannel.DeveloperName='sfdc_livemessage' AND ServicePresenceStatusId='$presenceId' LIMIT 1" --json | ConvertFrom-Json
if ($link.result.totalSize -eq 0) {
  sf data create record `
    --target-org neworg `
    --sobject ServiceChannelStatus `
    --values "ServiceChannelId='0N9dM000005S6XRSA0' ServicePresenceStatusId='$presenceId'"
}
```

Verify:

```powershell
sf data query --target-org neworg --query "SELECT Id, DeveloperName, QueueRoutingConfigId FROM Group WHERE DeveloperName='Customer_Service_Fallback'"

sf data query --target-org neworg --query "SELECT Id, ServiceChannel.DeveloperName, ServicePresenceStatus.DeveloperName FROM ServiceChannelStatus WHERE ServiceChannel.DeveloperName='sfdc_livemessage'"
```

Expected:

- Fallback queue has `QueueRoutingConfigId`
- Messaging service channel has `Available` presence status linked

### 4. Make The Experience Site Load The Widget

The Experience site uses a static resource loader because inline script is blocked by Salesforce CSP.

Static resource:

```text
force-app/main/default/staticresources/CustomerServiceEmbeddedMessaging.js
force-app/main/default/staticresources/CustomerServiceEmbeddedMessaging.resource-meta.xml
```

The loader initializes Embedded Messaging:

```javascript
embeddedservice_bootstrap.init(
  '00DdM00000uQTMH',
  'Customer_service_agent',
  'https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/ESWCustomerserviceagent1777976324455',
  {
    scrt2URL: 'https://orgfarm-e5cf130ae5-dev-ed.develop.my.salesforce-scrt.com'
  }
);
```

Experience page config:

```text
force-app/main/default/experiences/Customer_Support1/config/mainAppPage.json
```

`headMarkup` must load the site-prefixed resource:

```json
"headMarkup" : "<script type='text/javascript' src='/support/resource/CustomerServiceEmbeddedMessaging'></script>"
```

Deploy and publish:

```powershell
sf project deploy start `
  --source-dir force-app/main/default/staticresources `
  --source-dir force-app/main/default/experiences/Customer_Support1 `
  --target-org neworg `
  --json

sf community publish `
  --name "Customer Support" `
  --target-org neworg `
  --json
```

Public HTML check:

```powershell
@'
const https = require('https');
const url='https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/support/s/?v='+Date.now();
https.get(url,res=>{let data='';res.on('data',c=>data+=c);res.on('end',()=>console.log(JSON.stringify({
  statusCode:res.statusCode,
  hasResource:data.includes('/support/resource/CustomerServiceEmbeddedMessaging'),
  title:(data.match(/<title>(.*?)<\/title>/)||[])[1]||null
})));});
'@ | node -
```

Expected:

```json
{"statusCode":200,"hasResource":true,"title":"Customer Support"}
```

## Real Web Chat Test

Open:

```text
https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/support/s/
```

For a fresh browser test, clear old site storage or use an incognito window. Old failed Embedded Messaging sessions can keep showing stale unavailable messages.

Expected widget state:

```text
Customer Service Agent joined
Welcome to Customer Service! I'm here to help resolve your issue quickly.
```

Use a non-Rose customer:

```text
My customer id is CUST-002. I have a billing issue: I was charged twice for my subscription renewal. Please classify the issue, search the knowledge base, and create a support case.
```

`CUST-002` currently maps to:

```text
Sarah Mitchell
Pinnacle Solutions Inc
```

## Check Results

Case list:

```text
https://orgfarm-e5cf130ae5-dev-ed.develop.my.salesforce.com/lightning/o/Case/list?filterName=Recent
```

CLI verification:

```powershell
sf data query --target-org neworg --query "SELECT Id, CaseNumber, Subject, Priority, Status, CreatedDate, Contact.Name, Contact.Customer_ID__c FROM Case ORDER BY CreatedDate DESC LIMIT 10"
```

Pass criteria:

- New case appears at top of Recent Cases.
- Contact is the expected CRM person.
- Prompt with `CUST-002` creates a case for Sarah Mitchell, not Rose Gonzalez.
- Priority and subject match the issue class.

## Fast Failure Checks

### Widget missing from `/support/s`

Check:

```powershell
sf community publish --name "Customer Support" --target-org neworg --json
```

Then verify the HTML contains:

```text
/support/resource/CustomerServiceEmbeddedMessaging
```

### Widget says `Agents are not available`

Check these first:

```powershell
sf data query --target-org neworg --query "SELECT Id, DeveloperName, IsActive, SessionHandlerId, FallbackQueueId FROM MessagingChannel WHERE DeveloperName='Customer_service_agent'"

sf data query --target-org neworg --query "SELECT Id, DeveloperName, QueueRoutingConfigId FROM Group WHERE DeveloperName='Customer_Service_Fallback'"

sf data query --target-org neworg --query "SELECT Id, ServiceChannel.DeveloperName, ServicePresenceStatus.DeveloperName FROM ServiceChannelStatus WHERE ServiceChannel.DeveloperName='sfdc_livemessage'"
```

The usual missing pieces are:

- `SessionHandlerId` is blank or not the Agentforce bot.
- fallback queue has no `QueueRoutingConfigId`.
- no `ServiceChannelStatus` exists for `sfdc_livemessage`.
- old failed browser storage is being reused.

### Agent replies but no case is created

Check the latest cases:

```powershell
sf data query --target-org neworg --query "SELECT Id, CaseNumber, Subject, CreatedDate, Contact.Name, Contact.Customer_ID__c FROM Case ORDER BY CreatedDate DESC LIMIT 10"
```

If no new case appears:

- Confirm the prompt includes a valid `Customer_ID__c`.
- Confirm `fetch_customer`, `classify_issue`, and `create_case` actions are present in the active agent version.
- Test in Builder trace to confirm `Action Launched: create_case`.

## Do Not Waste Time On

- Do not rebuild the agent from scratch if the active `CustomerService_Agent` already works in Builder or CLI preview.
- Do not route this web chat through a custom Omni flow unless the specific goal is human-agent queue routing.
- Do not use the generated Visualforce test page as the final proof. It is useful for deployment debugging, but `/support/s/` is the real test target.
- Do not treat Builder subagent `Instructions 0 / Actions 0` counters as failure for this Agent Script generated agent.
