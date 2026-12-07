# Disaster Recovery (Part 2)

## Disaster Recovery for Data Plane On AWS

This document outlines the steps required to set up a disaster recovery solution for an existing data plane cluster using Velero. The process includes creating backups of Kubernetes runtime resources, and restoring them when necessary. 

Considerations 

- Velero can also be used with other cloud providers, as it supports multiple providers for backup and recovery. For more information, see Velero documentation . 

- Initial development testing has been successful following the required tests. The existing capabilities in the data planes were able to connect to TIBCO Control Plane, with basic functionality performing well. 

- The data plane was deployed with TIBCO BusinessWorks Container Edition, TIBCO Flogo, and TIBCO Enterprise Message Service utilizing sample applications that used EBS (gp2) as the storage class. For our testing and validation, we accessed the API documentation page and the application endpoints. 

- Data plane is not using any cloud resources. 

## Data Plane Backup 

Back up the resources of the data plane namespace by using Velero for disaster recovery. 

Step 1: Install Velero in EKS Cluster 

For more information on installing Velero in the EKS cluster, see Velero documentation . 

Step 2: Backup Kubernetes Runtime Resources 

Using Velero, take backup of all resources in the data plane namespace. Velero also supports automated backups, allowing for scheduled backup operations to ensure that your Kubernetes resources are consistently protected. 
# Backup all resources in data plane namespace
velero backup create dp-backup --include-namespaces dr-dp --include-cluster-scoped-resources="clusterroles,clusterrolebindings,ingressclass" --csi-snapshot-timeout=20m

# --include-cluster-scoped-resources is used to backup some cluster level resources created for data plane like clusterroles,clusterrolebindings,ingressclass

# --csi-snapshot-timeout is used to setup time to wait before CSI snapshot creation timeout. The default value is 10 minutes

# Check backup status
velero get backups

# Verify backup details
velero backup describe <backup-name> --details 
Before proceeding, verify in the AWS console that the necessary EBS snapshots have been created. 

## Restore 

This section outlines the steps for restoring Kubernetes runtime resources using Velero. 

Cluster Setup 

Follow the workshop to create the cluster and install third-party charts in the EKS cluster, including: 

- cert-manager 

- external-dns 

- metrics-server 

- AWS Load Balancer Controller 

- dp-config-aws chart for ingress creation 

Step 1: Install Velero in EKS Cluster 

For more information on installing Velero in the EKS cluster, see Velero documentation . 

Step 2: Restore Kubernetes Runtime Resources Using Velero 

Using Velero, you can effectively restore Kubernetes runtime resources. An S3 bucket has been set up for backups in the same cluster, and a policy named “VeleroAccessPolicy” was created for the service account prior to this step. Now that the service account and Velero are already installed, proceed with restoring the Kubernetes runtime contents. 

Restore Backups 

Now, restore the backup that contains all the resources of the data plane: 
# Verify the backups
velero get backup

# Modify backup name accordingly 
velero restore create --from-backup dp-backup 
Step 3: DNS Switching 

Update the existing record in the Route 53 service with the DNS name of the newly created load balancer. This ensures that all traffic is directed to the same domain name, completing the necessary DNS switch in Route 53. This action finalizes the disaster recovery activity, and now all traffic is pointing to the new load balancer cluster. 

To delete the snapshots created by Velero for backup and restore, you must delete the Velero backup, which will also remove the backed-up resources. 
# Delete the nackup to delete the backed up resources
velero delete backup dp-backup


## Disaster Recovery for Data Plane On Azure

This document outlines the steps required to set up a disaster recovery solution for an existing data plane cluster using Velero. The process includes creating backups of Kubernetes runtime resources, and restoring them when necessary. 

Considerations 

- Velero can also be used with other cloud providers, as it supports multiple providers for backup and recovery. For more information, see Velero documentation . 

- Initial development testing has been successful following the required tests. The existing capabilities in the Data Planes were able to connect to the Control Plane, with basic functionality performing well. 

- The data plane was deployed with TIBCO BusinessWorks Container Edition, TIBCO Flogo, and TIBCO Developer Hub , utilizing sample applications that used azure-disc-sc as the storage class. For our testing and validation, we accessed the API documentation page and the application endpoints. 

- Data plane is not using any cloud resources. 

## Data Plane Backup 

Back up the resources of the data plane namespace by using Velero for disaster recovery. 

Step 1: Install Velero in AKS Cluster 

For more information about installing Velero in AKS, see Velero documentation . 

Step 2: Backup Kubernetes Runtime Resources 

Using Velero, take backup of all resources in all the data plane namespaces. Velero also supports automated backups, allowing for scheduled backup operations to ensure that your Kubernetes resources are consistently protected. 

In the following example, there are two data plane namespaces dp1-ns and dp2-ns . 
# Backup all resources in dp1-ns and dp2-ns namespaces
# Please update the command to include all your data plane namespaces
# you can also get all your data plane namespaces using command 
# kubectl get ns -l platform.tibco.com/dataplane-id

velero backup create dp-backup --include-namespaces dp1-ns,dp2-ns --include-cluster-scoped-resources="clusterroles,clusterrolebindings,ingressclass" --csi-snapshot-timeout=20m

# --include-cluster-scoped-resources is used to backup some cluster level resources created for data plane like clusterroles,clusterrolebindings,ingressclass

# --csi-snapshot-timeout is used to setup time to wait before CSI snapshot creation timeout. The default value is 10 minutes

# Check backup status
velero get backups

# Verify backup details
velero backup describe dp-backup --details 
Before proceeding, verify that the necessary snapshots have been created in Velero backup. 

Velero will backup snapshot for PVCs using the Azure disc storage class. If you are using the Azure files storage class for any of the data planes or capabilities, back up those using the recovery vault. For more information about the recovery vault, see Azure documentation . 

## Restore 

This section outlines the steps for restoring Kubernetes runtime resources using Velero. 

Cluster Setup 

Follow the workshop to create the cluster and install third-party charts in the AKS cluster, including: 

- cert-manager 

- external-dns 

- metrics-server 

- Ingress controller 

Step 1: Install Velero in AKS Cluster 

For more information about installing Velero in AKS, see Velero documentation . 

Step 2: Restore Kubernetes Runtime Resources Using Velero 

Using Velero, you can effectively restore Kubernetes runtime resources. 

Restore Backups 

Now, restore the backup that contains all the resources of the data plane: 
# Verify the backups
velero get backup

# Modify backup name accordingly 
velero restore create --from-backup dp-backup 
Velero restores snapshot for PVCs using azure disc storage class. If you are using azure files storage class for any of the data planes or capabilities, which you already backed up using recovery vault, restore the data on new respective PVCs using recovery vault. For more information, see Azure documentation . 

Keep the Folder Name as blank while restoring (which then defaults to root or location). 

Step 3: DNS Switching 

Update the existing record in the DNS Zone service with the DNS name of the newly created load balancer. This ensures that all traffic is directed to the same domain name, completing the necessary DNS switch. This action finalizes the disaster recovery activity, and now all traffic is pointing to the new load balancer cluster. 

Note: If you already configured the new cluster with old DNS, this step is not needed.
