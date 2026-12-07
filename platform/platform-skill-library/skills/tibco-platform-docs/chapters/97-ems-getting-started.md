# EMS: Getting Started

## Getting Started

The initial default configuration provides a three-pod Kubernetes StatefulSet and associated Kubernetes services providing in-cluster DNS-based access. The corresponding EMS_TCP_URL is provided on your capability details card.
The default configuration provides dynamic topics and queues, so the standard EMS Sample clients can be immediately used without extra administrative tasks. 

To understand the Kubernetes concepts such as charts, StatefulSets, and storage classes, see the Kubernetes documentation . 

Subtopics


## Client Connections

After your servers are up and running, you are ready to connect client applications. How your clients connect depends on where they are hosted. Clients running in pods within the same Kubernetes cluster are known as in-cluster clients. They use a Kubernetes native service infrastructure to connect to EMS. Clients hosted elsewhere, for example, on-premises or different region, need additional setup. 

In general, to connect your clients to EMS, you need an EMS server URL, an EMS username, password, and possibly a client certificate. You can refer to the following details for finding your EMS server URL. Any username, password, or certificate information that are required are provided by your EMS administrator. 

## In-cluster Client Access 

For client applications in the same Kubernetes cluster, the connection URL is EMS_TCP_URL as displayed on the capabilities details card. This applies to TIBCO BusinessWorks™ Container Edition or TIBCO Flogo® applications deployed in the same or other data planes inside the same Kubernetes cluster. 

You can connect the EMS capability with TIBCO BusinessWorks Container Edition or TIBCO Flogo®. For more information, see Connecting Enterprise Messaging Service capability in TIBCO BusinessWorks Container Edition and Connecting Enterprise Messaging Service capability in TIBCO Flogo . 

EMS_TCP_URL is a comma-separated list of two URLs 
i.e: tcp://host1-emsactive.dp.svc:port1,tcp://host1-ems.dp.svc:port1 . 

This connection URL format is required to enable connection retry mechanisms in the EMS client library. The actual URLs map to a Kubernetes services, which abstracts access to the EMS server pods. This service provides the active-standby load balancing required for high availability. 

## Off-cluster Client Access 

Enabling EMS access for clients running outside the Kubernetes cluster requires setting up a TCP load-balancer (or TCP enabled ingress controller). Vendor instructions are required for this setup, as each vendor and load-balancer option requires different setup details. For more details, see the Microsoft Azure documentation and the AWS documentation . 

The preferred setup uses TLS termination at the load-balancer, and connects to the EMS TCP service port. You can use this setup to manage vendors, publicly rooted certificates that do not require distribution of client certificates. 

The other option is to set up a TCP load-balancer configured for TLS pass-through, connecting to the EMS TLS service port. The EMS server is preconfigured with the EMS sample server certificate. For more details, see File Names for Certificates and Keys section in the TIBCO Enterprise Message Service™ User Guide . To update the EMS server-group with a customer-generated certificate, see Changing the EMS Server SSL Certificate .


## Server Administration

EMS supports multiple methods for administering your server-group. For more details, see the When You First Start tibemsadmin topic and Using the EMS Administration Tool topic in TIBCO Enterprise Message Service™ User Guide . 

Your EMS server-group is configured with FTL Stores, which has some impact on your administration options. For more details, see FTL Stores . 

## Editing the EMS JSON Configuration 

Note: JSON configuration editing is an advanced administrative function that affects server operation. This procedure is documented for specific use cases. Exercise caution when using it for other purposes. It is a best practice to back up your configuration before making changes and test in non-production environments. 

You can download and upload EMS server configuration using JSON format for manual editing of the configuration and applying those changes. 

## Downloading the EMS JSON Configuration 

To download the current EMS server JSON configuration: 

Procedure 
- Connect to the EMS server pod: 
kubectl exec -it $EMS_NAME-ems-0 -- bash 
- Navigate to the logs directory: 
cd /logs 
- Download the configuration: 
export jsonUpdate=my.tibemsd.json 
LD_LIBRARY_PATH=/opt/tibco/ftl/current-version/lib/ tibemsjson2ftl -url "$FTL_REALM_URL" -json $jsonUpdate -download 

## Uploading the EMS JSON Configuration 

To upload a modified EMS server configuration (while still inside the pod): 

Procedure 
- Edit the downloaded JSON file with your desired changes: 
vi $jsonUpdate 
- Upload the modified configuration: 
LD_LIBRARY_PATH=/opt/tibco/ftl/current-version/lib/ tibemsjson2ftl -url "$FTL_REALM_URL" -json $jsonUpdate 
- Redeploy your EMS capability to safely restart all the EMS pods in the correct order and apply the changes: 

- Click your EMS capability card to open the capability details 

- On the left navigation pane, click Server . 

- Click the Redeploy button. 

## Changing the EMS Server SSL Certificate 

EMS does not support changing of the EMS server TLS certificate through tibemsadmin or the Java Admin API. To supply your own TLS certificate in place of the sample certificate used by default, perform the following steps: 

Procedure 
- Create a Kubernetes secret containing your certificate files. Save all necessary certificate files in a local certs directory and run the following command: 
kubectl create secret generic $EMS_NAME-certs --from-file=./certs 

- Download the current EMS server configuration following the Downloading the EMS JSON Configuration steps. 

- Edit the downloaded JSON file to update the SSL/TLS certificate properties as needed for your certificate configuration, such as ssl_server_identity and ssl_server_key to point to your new certificates. 

- Upload the modified configuration and redeploy following the Uploading the EMS JSON Configuration steps. 

- Click Redeploy on the Server tab to safely restart all the EMS pods in the correct order and apply the changes. The EMS server pods mount and place the certificate files in the /data/certs/ subdirectory after redeploying.


## Kubernetes Maintenance Support

Your EMS server-group is configured as a quorum-based StatefulSet. 
This has some implications for performing Kubernetes maintenance activities, such as workload rebalancing, node-image upgrades, or security patching. 

The basic strategy for minimizing downtime when relocating quorum-based StatefulSets is: 

- Add new replacement nodes. 
- Cordon current nodes - to avoid node-stickiness issues. 
- Delete each follower pod - wait for it to restart and rejoin the quorum. 
- Delete the leader pod last - wait for a new leader to be elected, and the restarted pod to rejoin. 

The EMS Details page has a new Redeploy button. This can be used to safely restart all the EMS pods in the correct order to avoid downtime and minimize client reconnects.
