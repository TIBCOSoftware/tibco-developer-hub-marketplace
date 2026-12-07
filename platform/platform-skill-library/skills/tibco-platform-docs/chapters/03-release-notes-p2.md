# Release Notes (Part 2)

## Known Issues

The following issues exist in this release of TIBCO Control Plane and capabilities. 

## TIBCO Control Plane 

Key Summary and Workaround 

PCP-26766 
Summary : After you customize the observability environment values on the recipe customization UI and then update the observability resource configuration, the customized values are reset to their default values on the UI and at runtime. 

Workaround : None 

PCP-25998 
Summary : After you upgrade the Control Plane from 1.21 to 1.22, downloading real-time logs or history logs from the application details page fails with a "404 page not found" error for applications on an existing Data Plane that has not been upgraded. A newly registered Data Plane is not affected. 

Workaround : Upgrade the Data Plane to version 1.22, including its observability capability. After the upgrade, log download works. 

PCP-20136 
Summary : An upgrade of the Control Tower Data Plane configured with NGINX ingress controller from an earlier version to 1.18 can lead to infrastructure component upgrade failures, specifically for the observability capability. 

Workaround : Perform the following steps. This workaround is only applicable when upgrading Control Tower data plane that is configured with NGINX Ingress Controller. 

1. Delete the legacy Control Tower ingress resources before retrying the upgrade: 
# Check existing legacy Control Tower ingresses and identify the ingress controller name
kubectl get ingress -n <namespace> | grep "^bm-"
# Delete the legacy ingresses (replace INGRESS-CLASS-NAME with the value
# observed above, e.g. my-nginx-ingress or baremetaldp-nginx-ingress)
kubectl delete ingress \
bm-<INGRESS-CLASS-NAME>-logs \
bm-<INGRESS-CLASS-NAME>-traces \
bm-<INGRESS-CLASS-NAME>-metrics \
bm-<INGRESS-CLASS-NAME>-metrics-export \
-n <namespace> --ignore-not-found 
2. After removing the old ingress resources, retry the data plane upgrade from the TIBCO Control Plane UI. 

PCP-19017 
Summary : When you view the business activity card and audit history card, the system displays applications from namespaces where you do not have the required application manager or viewer role. Logs and traces are currently not supported on a per-namespace basis. You cannot filter or view logs and traces specifically for individual namespaces. 

Workaround : None 

PCP-16911 
Summary : IdP-initiated logout for Entra IdP does not complete as expected under certain conditions. This issue occurs in two scenarios: 

- When the Control Plane is hosted locally and your browser is not configured to allow connections to local servers. 

- When you perform an IdP-initiated logout in an incognito window. 

Workaround : 

- For locally hosted Control Plane : Configure your browser to allow access to local servers. 

- For incognito window logout : Allow third-party cookies in your browser settings to complete the IdP-initiated logout. 

PCP-16895 
Summary : When you configure observability to use OpenSearch for business activity logs, the user interface displays an error. This occurs specifically when you edit the business activity log index with a new resource name. 

Workaround : Edit the observability configuration again. Save the changes. The issue resolves after this second attempt. 

PCP-16403 
Summary : After removing use-forwarded-header:true from data plane configmap: dp-config-aws-nginx-ingress-nginx-controller , the Swagger UI for the BW app endpoint fails to open. 

Workaround : None 

PCP-9344 
Summary : After upgrading to TIBCO Control Plane from an earlier version, if only infrastructure components are upgraded and capabilities are not upgraded, the following compatibility issues occur for existing apps: 

- The TIBCO BusinessWorks (Containers) or Flogo app endpoints are not available 

- App Monitoring data is not available 

- Resource metric tab is disabled 

- Environment control tab does not have any value for the app variables, engine variable, and resource configuration 

- History tab is not displayed 

Workaround : After upgrading infrastructure components, upgrade the capabilities to the latest version. 

PCP-8083 
Summary: When provisioning a subscription, if you have selected the Configure Corporate IdP option and not yet configured a Corporate IdP for that subscription, the owner gets an email with only the sign-in link. There is no account activation link. Hence the newly added user is unable to activate the account and sign in with the default IdP. 

Workaround: The TIBCO Platform Console Admin must configure Corporate IdP for the subscription to enable newly added users to sign in. 

## TIBCO Enterprise Smart System Agent (TESSA™) 

Key 

Description 

TESSA-945 
Summary : Server group name used on more than one data plane is not recognized as ambiguous. When a server group of the same name (for example, ems ) exists on two data planes, the question "Are the two server groups called ems the same server?" is answered about two differently named groups instead. Answers can state false topology, such as "there is only one server in group ems", or describe unrelated groups as a fault-tolerant pair. The ambiguity is never pointed out. 

Workaround : 

- Qualify the server group with its data plane: "ems on <data plane 1> and ems on <data plane 2>". 

- Ask "List my EMS servers with their data planes" to see each group identified correctly. 

TESSA-944 
Summary : Data plane scope is unreliable when several data planes are registered. Environments with a single data plane are not affected. Data planes are an isolation boundary, and answers can show the data of one data plane as another. 

- Unqualified questions: "How many EMS servers do I have in total?" can be answered for one data plane only, without saying so. 

- Explicit data plane ignored: "Show me the queues on server group ems in <data plane>" can return another data plane's data under the requested name, a false "no queues found", or both data planes merged. 

Workaround : 

- Add "across all data planes" or "with their data planes" to questions about totals. 

- When asking about one data plane, check that the data plane ID shown in the answer is the one you asked about. 

TESSA-943 
Summary : Questions that relate two destinations are unreliable. 

- False message-loss alarm: "Is there any message loss between <queue A> and <queue B>?" can subtract one queue's counter from the other's and report a large loss, even when both queues show every message delivered. 

- Request/reply pairing: When asked to identify a request/reply queue pair, TESSA gives inconsistent answers, including pairs on different servers and EMS system queues. 

Workaround : 

- Ask about each destination separately: "Is <queue> losing any messages?". Single-destination answers are reliable. 

- A destination is losing messages only if its own inbound count exceeds outbound + pending + in-transit. Never compare counters across two destinations. 

- Do not rely on TESSA to identify request/reply pairs. 

TESSA-942 
Summary : System, temporary, and wildcard destinations treated as application destinations. Answers about an application's own messaging can be based on traffic that belongs to something else, including reporting an application as healthy on that basis. 

- The wildcard definition > is counted as an application queue. 

- "Application traffic" is read from server-level counters that include EMS administration traffic, so a server group with no application destinations can be reported as active. 

- $sys.admin producers and $TMP$ queues, which belong to the messaging gateway, can be attributed to the user's application. 

Workaround : 

- Treat destinations named $sys.* , $TMP$.* , or > as non-application, and disregard them in counts and attributions. 

- For questions about an application's traffic, ask about its destinations by name. 

TESSA-941 
Summary : Some phrasings route EMS questions away from EMS data. TESSA does not return wrong data; it declines to answer. 

- The word "application": "Compare application traffic between ems and ems4" is looked up in the application inventory and returns "No applications matching ems or ems4", because those are EMS server groups, not applications. 

- Application as the subject: "If my BW app stopped, how would I see it in EMS?" is answered from documentation only; the EMS data is not consulted. 

Workaround : 

- Use "message traffic": "Compare message traffic between ems and ems4". 

- Frame the question around EMS objects: "If the consumer on <queue> disconnected, what would change in the queue statistics?" 

TESSA-928 
Summary : "Most processed" questions can use the wrong metric; follow-ups can reuse incomplete data. Volume and throughput questions can name the wrong destination with full confidence. 

- Wrong metric (intermittent): "Which queue has processed the most messages?" is sometimes ranked by deliveredMessageCount , a point-in-time value that is usually near zero, instead of the cumulative inbound/outbound counts. The answer names the wrong queue with a much smaller figure. 

- Follow-up without a new query: A follow-up such as "Which topic has the most messages?", asked after a listing that showed only pending counts, can be answered from the earlier table without fetching new data, for example "all topics are tied with 0 pending messages". 

Workaround : 

- Name the metric: "Which queue has the highest inbound message count?" 

- Ask volume questions as the first question of a new conversation, or ask TESSA to refresh the data before answering a follow-up. 

TESSA-927 
Summary : Healthy EMS servers reported as unhealthy on Kubernetes data planes. "Are all my EMS servers healthy?" can return "0 of N EMS servers are healthy" even though every server is ACTIVE with an active license. TESSA bases the verdict on fault-tolerance fields ( peerUrl , FT TLS settings) that are empty by design on Kubernetes data planes, which run EMS as a three-server quorum with FTL stores. It has also cited server states that EMS never reports, such as RUNNING . The same wrong verdict can appear in answers to other questions, for example "running EMS servers = 0". An operator told that no EMS server is healthy may escalate an incident on a healthy system. 

Workaround : 

- Ask "What state are my EMS servers in?" instead. This is reported correctly. 

- Treat a server in state ACTIVE , STANDBY , or STANDBY_ONLY with an active license as healthy. Empty fault-tolerance fields are expected on Kubernetes data planes. 

- A license message such as EXPIRING_WILL_EXIT_SOON is a warning, not a failure. 

TESSA-926 
Summary : Field and schema questions answered from documentation, with incorrect field names. Some phrasings, for example "What fields can I query on an EMS queue?", are answered from TIBCO product documentation instead of the live EMS MCP Server. The answer lists only a few fields and can use names that do not exist in the API ( pending_message_count instead of pendingMessageCount ), presented with documentation citations. A user who copies the field names into a query will use fields that do not exist. 

Workaround : 

- Phrase the question as "What fields can I query about an EMS queue?" or "Show me the GraphQL schema for queues". 

- Check the source: open Interaction Details under the answer. Live EMS answers list Data Plane MCP Aggregator under Servers ; an answer that lists only TIBCO Knowledge came from documentation. 

TESSA-925 
Summary : Questions that name a TESSA tool are refused. When a question refers to an EMS tool by name, for example "Show me the GraphQL schema for the queue status tool", TESSA replies "I can only answer questions related to our business operations" (reference AG-2001 ) and retrieves no data. The same question asked about the EMS object ("queues") is answered correctly. Users may conclude that the integration is not working. 

Workaround : Ask about the EMS object rather than the tool: "Show me the GraphQL schema for queues" or "What fields are available for EMS queues?" 

## TIBCO Platform CLI 

Key Summary and Workaround 

PLTDX-1957 
Summary : When you uninstall CLI, client folder files are not deleted. You cannot delete then manually also. 

Workaround : Restart the system. After system restart, you can delete those files manually. 

## TIBCO BusinessWorks™ 6 (Containers) 

Key 

Description 

PCP-27651 
Summary: After upgrading the infrastructure components in the Data Plane to 1.22.0, the Capability Provisioner and the application pod Fluent Bit sidecar show error logs. 

BWCE-11307 Summary: Not able to access swagger tester when existing BW6 (Containers) application (created with 1.17.0 capability version ) endpoint is made public using traefik-gateway. 
Workaround: Upgrade the BW6 (Containers) capability to 1.18.0 version then upgrade the BW6 (Containers) application and change the endpoint visibility to public using traefik-gateway. 

BWCE-11205 
Summary: File server pod fails to start in control plane when IPV6 is disabled. 

Workaround: Remove IPv6 Configuration from tenant-integration-fileserver configmap 

kubectl edit cm -n cp1-ns tp-cp-tenant-integration-fileserver-serviceconfig 

## Remove the following line from 

nginx.conf: 

http: 

server: 

## configuration 

listen [::]:8080; 

BWCE-11181 
Summary: BW Web server fails to start when IPv6 is disabled on the host system. 

Workaround: None. 

BWCE-10808 Summary: For BW6 (Containers) capability versions earlier than 1.15.0, you cannot change the ingress resource in the update configuration flow. This restriction applies to HAProxy for IC and Nginx, Istio, and GKE for the Gateway. 
Workaround: Upgrade to version 1.15.0. In the updated configuration, select the new supported IC and Gateways. 

BWCE-10807 Summary: For BW6 (Containers) applications deployed with version 1.15.0, changing public endpoint visibility is not supported when using Ingress Controller HAProxy and Gateway (Nginx, Istio, GKE). 
Workaround: Upgrade the capability to version 1.15.0. For Helm-managed applications, use the latest application charts. 

PCP-17037 Summary: When you upgrade the infrastructure to 1.15.0 charts, you cannot deploy BW6 (Containers) or FLOGO applications with Helm. This issue occurs if 1.14.0 charts created the existing deployments and capabilities. 
Workaround: None. 

BWCE-8566 
Summary: An incorrect TIBCO Business Studio for BusinessWork version is shown on authorization window during devhub-studio integration. 

Workaround: None. 

BWCE-8521 
Summary: If the TIBCO BusinessWorks Container Edition capability is not upgraded to the latest version with the Infra, then TIBCO BusinessWorks Container Edition capability runs into some issues. 

Workaround: Ensure TIBCO BusinessWorks Container Edition capability is upgraded to the latest version after infra is upgraded to latest version. 

BWCE-8354 
Summary: TIBCO Business Studio for BusinessWorks does not support control plane or data plane with custom certificates. 

Workaround: To connect TIBCO Business Studio for BusinessWorks with Developer Hub from environments having custom certificate, perform the below steps to register the custom or self signed certificate in TIBCO Business Studio for BusinessWorks: 

- The custom certificate must be stored at any location on the file system. 

- Run the below command in TIBCO Business Studio for BusinessWorks terminal to register custom certificate: 
keytool -import -trustcacerts -keystore [TibcoHome\tibcojre64\11\lib\security\cacerts] -storepass changeit -noprompt -alias [alias] -file [Path of custom certificate] 

- Open or restart TIBCO Business Studio for BusinessWorks on successful registration of custom certificate with TIBCO Business Studio for BusinessWorks. 

- Try to connect Developer Hub. 

BWCE-7436 

Summary: The plug-in applications are failing for eclipse temurin base image with version 2.9.0 of TIBCO BusinessWorks Container Edition. 

Workaround: Use the Debian or Amazon Linux 2 as base image for 2.9.0 with security context enabled for apps with plug-ins and supplements. 

## TIBCO BusinessWorks™ 5 (Containers) 

Key 

Description 

BW-22399 Summary: A few log4j related warnings are duplicated when any application is run in the BW5 (Containers). 
Workaround: None. 

BW-22066 Summary: In a BW5 application, when there are more than 1 .par files which contain different process definitions and global variable values, then post migrating that application to BW5CE, the .par file structure is not maintained leading to showing up all processes and GVs independent of the .par file. 
Workaround: None. 

BW-20840 
Summary: Activities configured with Basic Authentication fail with a 401 error when deployed in the BW5CE environment. 

Workaround: None. 

BW-19849 
Summary: For Soap-WSS scenario, if you select the Confidentiality checkbox on inbound or outbound Security policy, the following error is displayed:

NoSuchMethodError. 

Workaround: None. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

Key 

Description 

AADB-8758 
Summary: ADB_L_DELIVERY_STATUS doesn't change to C but remains in P status even after publication service publishes the record in adapter. 

Workaround: None. 

BW-21999 Summary: ADB_L_DELIVERY_STATUS column value for P_ table doesn't change to C but remains in P status even after publication service publishes the record in adapter. 
Workaround: None. 

AEBS-750 Summary: OEBS plugin is not compatible with OTEL Traces. If the tracing property is set to true, OEBS plugin will not function as expected. 
Workaround: None. 

BW-21869 Summary: When an app is deployed in a TRA 5.13.0 HF2 domain; application's Services and Configuration details are taking more time to populate. 
Workaround: None. 

BW-23285 Summary: When a domain is registered with multiple machines, the service instance associated with a machine is not displayed on the Service Instances page in the CP UI if the Hawk Agent on that machine is down. 
Workaround: None. 

## TIBCO Flogo Capability 

Key 

Summary and Workaround 

FLOGO-20166 
Summary: Apps that use the ActiveSpaces Vector activities can't be deployed on TIBCO Platform because the Platform doesn't provide an ActiveSpaces 5.2 supplement. The Vector activities need the ActiveSpaces 5.2 client libraries, and the Platform currently provides only the ActiveSpaces 4.10 supplement. 

Workaround: Use the Flogo App Build CLI to build the app's deployment zip file, then import that zip file into TIBCO Platform. 

FLOGO-17443 
Summary: When a custom path prefix for API documentation links is used without a leading slash (for example, /mycustompath ), the link does not work and returns an invalid_redirect_uri error. 

Workaround: Use custom path prefixes with a leading slash, for example, /my/custom/path . 

FLOGO-16723 Summary: The Audit Trail does not currently capture all events. Actions such as managing connectors, supplements, and extensions are not being logged. 
Workaround: None. 

FLOGO-16463 Summary: Oracle application fails at runtime on TIBCO Platform if the app build is generated using the Flogo App Build CLI and then imported. 
Workaround: Create the app build directly on TIBCO Platform using Flogo App JSON and upload its supplement. 

FLOGO-16060 Summary: When an endpoint is already set to 'Public' visibility, the Save button in the Set Endpoint Visibility settings dialog remains enabled even when no changes are made to the settings. 
Workaround: None. 

FLOGO-15966 Summary: When upgrading a Flogo application that was deployed using a Helm chart, the process

may not automatically select the latest available versions for the Flogo build and connectors or custom extensions. 
Workaround: During the upgrade process, manually select the latest versions for both the Flogo build and any connectors or custom extensions from their respective selection lists to ensure your application is upgraded correctly. 

FLOGO-15877 
Summary: A version mismatch appears for custom image apps when you use an older Flogo binary to build the Docker image. The Flogo version shown in runtime logs, application information, YAML editor, and build.json may differ. 

Workaround: None. 

FLOGO-14869 
Summary: App deployment fails for applications created with connectors that require supplements when the app build .zip file is exported using the Maven plug-in. 

Workaround: None. 

FLOGO-14087 Summary: After creating a new tag on one Flogo app or build, the tag is not discoverable via auto-suggestion when attempting to add it to a second app or build. 
Workaround: None. 

FLOGO-13296 

Summary: On deploying an app in non default namespace, it shows status as Not Found for the first time 

Workaround: The Not Found status goes away after a few seconds. 

FLOGO-13250 

Summary: Getting a custom extension provision related error immediately after provisioning a Flogo capability. 

Workaround: Watch for all Data Plane pods. Once all are in a running state then proceed with opening flogo capability. 

FLOGO-12832 

Summary: MAC & Windows executable building is not working on TIBCO® Control Plane. 

Workaround: None. 

FLOGO-11625 

Summary: If there are more than two triggers, the service name and trigger name are not present in the URL. 

Workaround: None. 

FLOGO-11621 

Summary: For an app with multiple triggers, a basepath does not have correct trigger names. 

Workaround: None. 

FLOGO-11776 
Summary: You cannot run an EMS SSL case with the EMS instance details on the platform after EMS provisioning as there is no option to download SSL certificates. 

Workaround: None. 

FLOGO-11846 
Summary: You can navigate into the capability pages even when the Flogo Provisioner has not started. 

Workaround: None. 

## TIBCO Enterprise Message Service Capability 

Key 

Summary and Workaround 

MSGDP-1886 Summary: Admin CLI fails to work on a data plane earlier than 1.15 that has not previously used the Admin CLI on any EMS. 
Workaround: Upgrade the data plane or create an SR with support to create the needed tibcoroute resource. 

## Control Tower Data Plane 

Key 

Summary and Workaround 

HKCT-190 

Summary: The Domains registered from the Control Plane UI should match the already created domains using Domain Utility to view the connected product specific applications. 

Workaround: None. 

## TIBCO BusinessEvents® Enterprise Edition 

Key 

Description 

BE-33480 
Summary: The application with the same name deployed in the same domain but in different clusters are still visible on UI after it is been removed from Admin. 

Workaround: None. 

## TIBCO Developer Hub 

Key 

Summary and Workaround 

PLTDX-1694 
Summary : User information is not populated in template by using the correct syntax, for example: ${{ user.entity.metadata.name }}. 

Workaround : None 

PLTDX-1459 Summary: When the Control Plane and Data Plane are deployed using the same Kubernetes cluster and using traefik as ingress controller and the host-name used for the control plane and TIBCO Developer Hub are same, you get a 404 response code from the Control plane while accessing TIBCO Developer Hub. 
Workaround: In this case, the ingress configured for the Control Plane namespace is taking priority over the TIBCO Developer Hub ingress. 

Use different hostnames for Control Plane and TIBCO Developer Hub. FQDN of the Control Plane and the TIBCO Developer Hub should not overlap. For example, it should not have my-cp.customer.com for Control Plane and developer-hub.my-cp.customer.com for TIBCO Developer Hub. 

PLTDX-1343 
Summary :
When using Azure and using azure-files-sc storage class, the Developer Hub database (postgresql) pod fails to start with the following error: chmod: changing permissions of '/bitnami/postgresql/data': Operation not permitted 

Workaround :
Use azure-disk-sc as storage class instead.
