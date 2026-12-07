# Disaster Recovery (Part 1)

## Disaster Recovery

Subtopics


## Disaster Recovery for TIBCO Control Plane On AWS

This document outlines the steps required to set up a disaster recovery solution for an existing self-hosted TIBCO Control Plane cluster using Velero and AWS services. The process includes creating backups of cloud resources, Kubernetes runtime resources, and restoring them when necessary. 

Considerations 

- This document refers to the AWS backup or restore service but similar services of other cloud vendors can be used as applicable. 

- Velero can also be used with other cloud providers, as it supports multiple providers for backup and recovery. For more information, see Velero documentation . 

- Initial testing has been successful after conducting the necessary tests, and the existing data planes were able to connect to the restored Control Plane. 

## Setup Used for this Disaster Recovery Test 

Parameters used for this test: 

- Number of clusters: 1 (1 Control Plane) 

- Number of Subscriptions: 3 Active subscriptions 

- Number of Data Planes: 2 

- Backup method: Manual backup for RDS and EFS (instead of scheduled backups) 

- Capabilities Deployed in data plane: TIBCO BusinessWorks Container Edition, TIBCO Flogo, and TIBCO Enterprise Message Service. 

This information is provided as a reference, and results and processes may differ from use case to use case. 

## Backup 

Back up the resources of the Control Plane namespace using Velero to perform disaster recovery. Additionally, you can use the AWS Backup service to ensure that cloud resources are protected and can be restored when needed. 

Step 1: Install Velero in EKS Cluster 

For more information on installing Velero in the EKS cluster, see Velero documentation . 

Step 2: Backup Cloud Resources 

Utilize the AWS Backup service to take on-demand backups of Amazon RDS (Relational Database Service) and Amazon EFS (Elastic File System). You can also create a backup plan for automatic backups. 

Step 3: Backup Kubernetes Runtime Resources 

Using Velero, take two sets of backups: one for the Custom Resource Definitions (CRDs) required by the router and another for all resources in the Control Plane namespace. Velero also supports automated backups, allowing for scheduled backup operations to ensure that your Kubernetes resources are consistently protected. 
# Backup cluster-level resources needed by the router
velero backup create cp1-ns-crds --include-cluster-resources --include-resources validatingwebhookconfigurations,mutatingwebhookconfigurations,customresourcedefinitions

# Backup all resources in Control Plane namespace
velero backup create cp1-ns --include-namespaces <Control_Plane_namespace>

# Check backup status
velero get backups

# Verify backup details
velero backup describe <backup-name> --details 

## Restore 

This section outlines the steps for restoration of cloud resources and Kubernetes runtime resources using Velero. 

Cluster Setup 

Followed the workshop to create the cluster and install third-party charts in the EKS cluster, including: 

- cert-manager 

- external-dns 

- metrics-server 

- AWS Load Balancer Controller 

- dp-config-aws chart for ingress creation 

Step 1: Restore Cloud Resources 

Restore RDS and EFS 

To restore Amazon RDS (Relational Database Service) and Amazon EFS (Elastic File System) from AWS Restore: 

- Security Group and Subnet Group : Before restoring the database, create the necessary AWS Security Group (SG) and database subnet group for RDS, as this information is required during the restore process. Refer to create-rds.sh for creation of the database subnet group and SG. 

- Confirm Security Group : Ensure that the Security Group for RDS allows incoming traffic from the Cluster VPC CIDR on the RDS port. You can refer to the following script for creating the Security Group and subnet group 

After restoring EFS: 

- Set Mount Target and Security Group : Please refer create-efs.sh for creating the mount target and SG required for EFS. Confirm that the SG for EFS allows incoming traffic from the Cluster VPC CIDR on NFS port 2049. 

- Create Storage Class : Create a storage class using the above created EFS. Refer to the following documentation create-storage-class . 

Step 2: Install Velero in EKS Cluster 

For more information on installing Velero in EKS cluster, see Velero documentation . 

Step 3: Restore Kubernetes Runtime Resources Using Velero 

Using Velero, you can effectively restore Kubernetes runtime resources. An S3 bucket has been set up for backups in the same cluster, and a policy named “VeleroAccessPolicy” is created for the service account prior to this step. Now that the service account and Velero are already installed, you can proceed with restoring the Kubernetes runtime contents. 

1. Restore Backups 

Restore CRDs and PVCs 

Now, restore the backup that contains the CRDs required by the router, followed by restoring the backup of the contents of the Control Plane namespace: 
# Verify the backups
velero get backup

# We need to restore CRD's first
velero restore create --from-backup cp1-ns-crds

# After CRD's We will only restore the pvc's and configmap so that we can update database endpoint and restore data before backing up pods
velero restore create --from-backup cp1-ns --include-resources namespaces,configmaps,VolumeSnapshotClass,VolumeSnapshotContents,VolumeSnapshots,PersistentVolumes,PersistentVolumeClaims 
2. Update Database Configuration 

Modify the provider-cp-database-config with the new database endpoint. 
kubectl edit cm provider-cp-database-config -n <Control_Plane_Namespace>

# edit the DBHost, LocalReaderHost and MasterWriterHost endpoints with restored db url and save it 
3. Check PVC Name 

Check the Persistent Volume Claim (PVC) name created by the Control Plane in this new cluster, as this is needed for moving the content in EFS. The PVC name is used while moving EFS contents. 

4. Access EFS and Move Contents 

To access Amazon EFS (Elastic File System) and move contents, perform the following steps: 

- Create a Persistent Volume (PV) for EFS: This defines the EFS as a storage resource in your Kubernetes cluster. 

- Create a Persistent Volume Claim (PVC): This requests storage from the PV. 

- Create a Pod: This pod mounts the PVC and allow you to access the EFS to move contents and change permissions. 

# Set the EFS ID
export EFS_ID=<enter-efs-id>

# Create Persistent Volume (PV)
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolume
metadata:
name: efs-pv
spec:
volumeMode: Filesystem
accessModes:
- ReadWriteMany
storageClassName: ""
persistentVolumeReclaimPolicy: Retain
capacity:
storage: 50Gi # Please adjust the storage as necessary.
nfs:
path: "/"
server: ${EFS_ID}.efs.us-west-2.amazonaws.com
EOF

# Create Persistent Volume Claim (PVC)
kubectl apply -f - <<EOF
kind: PersistentVolumeClaim
apiVersion: v1
metadata:
name: efs-pvc
spec:
volumeMode: Filesystem
storageClassName: ""
accessModes:
- ReadWriteMany
resources:
requests:
storage: 50Gi # Please adjust the storage as necessary.
volumeName: efs-pv
EOF

# Create Pod to access EFS
kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
name: checkefscontentroot
spec:
restartPolicy: Never
nodeSelector:
kubernetes.io/os: linux
containers:
- name: cli
image: alpine:3.20
command: [ "/bin/sh", "-c" ]
args:
- "sleep 86500"
volumeMounts:
- name: store-vol
mountPath: /private/cp
volumes:
- name: store-vol
persistentVolumeClaim:
claimName: efs-pvc
EOF

# Access the Pod and execute commands
kubectl exec -it checkefscontentroot -- sh

# Inside the Pod, execute the following commands:

# Navigate to the mounted directory
/ # cd private/cp/
/private/cp # ls

# Navigate to the backup directory
/private/cp # cd aws-backup-restore_2024-12-20T05-09-36-045105050Z/
/private/cp/aws-backup-restore_2024-12-20T05-09-36-045105050Z # ls

# Copy contents to the desired location i.e in the new pvc folder
/private/cp/aws-backup-restore_2024-12-20T05-09-36-045105050Z # cp -r pvc-903b1ce3-ce28-4a29-8fb4-ac2475d98f78/* /private/cp/<<new-pvc>>

# Change ownership and permissions
/private/cp/aws-backup-restore_2024-12-20T05-09-36-045105050Z # chown -R 50000:50000 /private/cp/<<new-pvc>>
/private/cp/aws-backup-restore_2024-12-20T05-09-36-045105050Z # chmod -R 700 /private/cp/<<new-pvc>> 
Step 4: Restore Remaining Backups 

In this step, restore all the runtime resources from the Control Plane namespace. 
##After updating the cm with correct db details and restoring the pvc data
## we need to restore everything else now except the CR's, which we can only restore once router is started successfully, as it needs router webhook to be ready.

velero restore create --from-backup cp1-ns --exclude-resources tibcoclusterenvs,tibcoresourcesettemplates,tibcoresourcesets,tibcoroutes,tibcotunnelroutes

# Wait till router pod is started successfully
## Once router pod is in running state, restore the CR's
velero restore create --from-backup cp1-ns --include-resources tibcoclusterenvs,tibcoresourcesettemplates,tibcoresourcesets,tibcoroutes,tibcotunnelroutes 
Check the status of the pods in the Control Plane namespace. All pods must be in an "Up & Running" state. 

Step 5: DNS Switching 

Update the existing record in the Route 53 service with the DNS name of the newly created load balancer. This ensures that all traffic is directed to the same domain name, completing the necessary DNS switching in Route 53. This action finalizes the disaster recovery activity, and now all traffic is pointing to the new load balancer cluster.


## Disaster Recovery for TIBCO Control Plane On Azure

This document outlines the steps required to set up a disaster recovery solution for an existing hosted Control Plane AKS cluster using Velero and Azure services. The process includes creating backups of cloud resources, Kubernetes runtime resources, and restoring them when necessary. 

Considerations 

- This document refers to the Azure backup or restore service but similar services of other cloud vendors can be used as applicable. 

- Velero can also be used with other cloud providers, as it supports multiple providers for backup and recovery. For more information, see Velero documentation . 

- Initial testing has been successful after conducting the necessary tests, and the existing data planes were able to connect to the restored Control Plane. 

## Setup Used for this Disaster Recovery Test 

Parameters used for this test: 

- Number of clusters: 1 (1 Control Plane) 

- Number of Subscriptions: 2 Active subscriptions 

- Number of data planes: 3 

- Backup method: Automated backup of Azure Flexible PostgreSQL Server and Manual backup for Azure Files 

- Capabilities deployed in data plane: TIBCO BusinessWorks Container Edition, TIBCO Flogo, and TIBCO Developer Hub with Flogo and BW6 (Containers) Apps 

This information is provided as a reference, and results and processes may differ from use case to use case. 

## Backup 

Back up the resources of the Control Plane namespace by using Velero for disaster recovery. Additionally, you can use the Azure Backup service to ensure that cloud resources are protected and can be restored when needed. 

Step 1: Install Velero 

For more information about installing Velero in AKS, see Velero documentation . 

Step 2: Backup Cloud Resources 

Azure Flexible PostgreSQL server automatically gets backed up everyday. Manual backup cannot be used for the Burstable tier. For more information, see Azure documentation . 

Step 3: Backup Azure Files (PVC) using recovery service vault 

For more information, see Azure documentation . 

Step 4: Backup Kubernetes Runtime Resources 

Using Velero, take two sets of backups: one for the Custom Resource Definitions (CRDs) required by the router and another for all resources in the Control Plane namespace. Velero also supports automated backups, allowing for scheduled backup operations to ensure that your Kubernetes resources are consistently protected. 
# Backup cluster-level resources needed by the router
velero backup create cp1-ns-crds --include-cluster-resources --include-resources validatingwebhookconfigurations,mutatingwebhookconfigurations,customresourcedefinitions

# Backup all resources in Control Plane namespace
velero backup create cp1-ns --include-namespaces <Control_Plane_Namespace>

# Check backup status
velero get backups

# Verify backup details
velero backup describe <backup-name> --details 

## Restore 

This section outlines the steps for restoration of cloud resources and Kubernetes runtime resources using Velero. 

Cluster Setup 

Follow the workshop to create the cluster and install third-party charts in the AKS cluster, including: 

- cert-manager 

- external-dns 

- metrics-server 

- Ingress controller 

Step 1: Install Velero in AKS Cluster 

For more information about installing Velero in AKS, see Velero documentation . 

Step 2: Restore Kubernetes Runtime Resources Using Velero 

Using Velero, you can effectively restore Kubernetes runtime resources. An S3 bucket has been set up for backups in the same cluster, and a policy named “VeleroAccessPolicy” was created for the service account prior to this step. Now that the service account and Velero are already installed, proceed with restoring the Kubernetes runtime contents. 

Restore CRD’s and PVC’s 

Now, restore the backup that contains the CRDs required by the router, followed by restoring the backup of the contents of the Control Plane namespace: 
# Verify the backups
velero get backup

# We need to restore CRD's first
velero restore create --from-backup cp1-ns-crds

# After CRD's We will only restore the pvc's and configmap so that we can update database endpoint and restore data before backing up pods
velero restore create --from-backup cp1-ns --include-resources namespaces,configmaps,VolumeSnapshotClass,VolumeSnapshotContents,VolumeSnapshots,PersistentVolumes,PersistentVolumeClaims 
Step 3: Restore Cloud Resources 

1. Restore RDS 

Restore the RDS. You can use the same resource group which we used to create a new cluster. For more information, see Azure documentation . 

After RDS is restored, go to the RDS → Networking and enable Allow public access from any Azure service within Azure to this server setting. 

This needs to be enabled so that it can be accessed from new cluster. 

2. Restore Azure Files PVC 

Restore the Azure Files PVC. For more information, see Azure documentation . 

Note: Keep the Folder Name as blank ( which then defaults to root / location ). 

3. Update Database Configuration 

Modify the provider-cp-database-config with the new database endpoint. 
kubectl edit cm provider-cp-database-config -n <Control_Plane_Namespace>

# edit the DBHost, LocalReaderHost and MasterWriterHost endpoints with restored db url and save it 
Step 4: Restore Remaining Backups 
##After updating the cm with correct db details and restoring the pvc data
## we need to restore everything else now except the CR's, which we can only restore once router is started successfully, as it needs router webhook to be ready.

velero restore create --from-backup cp1-ns --exclude-resources tibcoclusterenvs,tibcoresourcesettemplates,tibcoresourcesets,tibcoroutes,tibcotunnelroutes

# Wait till router pod is started successfully

## Once router is started, restore the CR's
velero restore create --from-backup cp1-ns --include-resources tibcoclusterenvs,tibcoresourcesettemplates,tibcoresourcesets,tibcoroutes,tibcotunnelroutes 
Step 5: DNS Switching 

Update the existing record in the DNS Zone service with the DNS name of the newly created load balancer. This ensures that all traffic is directed to the same domain name, completing the necessary DNS switch. This action finalizes the disaster recovery activity, and now all traffic is pointing to the new load balancer cluster. 

Note: If you already configured the new cluster with old DNS, this step is not needed.
