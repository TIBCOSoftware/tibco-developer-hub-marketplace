# Setting up Kubernetes Infrastructure

In TIBCO Control Plane , Kubernetes data plane is a logical group of TIBCO capabilities, applications, and third-party supporting tools running on any cloud infrastructure. TIBCO capabilities and applications to be deployed on data plane require some infrastructure such as storage, ingress controller and so on. 

See the following topics to set up the Kubernetes infrastructure for data plane: 

Subtopics


## Setting up Kubernetes Cluster on Amazon EKS

Before registering the data plane, you must set up the Kubernetes cluster with the required infrastructure. Use the following steps to set up the Kubernetes cluster infrastructure on Amazon EKS. 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up Kubernetes Cluster and infrastructure on Amazon EKS. You can choose the way suitable for you to set up required infrastructure for data plane. 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop for Data Plane 

For hands on experience to set up Kubernetes Cluster on Amazon EKS, refer Data Plane Cluster Workshop on GitHub . 

## Provisioning Infrastructure using Platform Provisioner 

Platform Provisioner is a tool to help you quickly set up the cluster with all required infrastructure. For more information, see Platform Provisioner by TIBCO® available on GitHub. 

What to do next 
After setting up Kubernetes cluster with required infrastructure, you can register a cluster as a data plane and then provision capabilities on the data plane. 

See the following topics: 

- Registering a Data Plane 

- Provisioning a Capability


## Setting up Kubernetes Cluster on Azure AKS

Before registering the data plane, you must have the Kubernetes cluster created with the required infrastructure. Use the following steps to set up the required Kubernetes cluster infrastructure on Azure AKS. 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up the Kubernetes cluster and infrastructure on Azure AKS. You can choose the way suitable for you to set up the required infrastructure for data plane. 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop 

For hands on experience to set up Kubernetes Cluster on Azure AKS, see Data Plane Cluster Workshop on GitHub . 

## Provisioning Infrastructure using Platform Provisioner 

Platform Provisioner is a tool to help you quickly set up the cluster with all required infrastructure. For more information, see Platform Provisioner by TIBCO® available on GitHub. 

Note: For TIBCO Enterprise Message Service capability, the following are recommended storage classes: 

- For a disk based StorageClass, it is recommended to use premium_lrs or premium_zrs SKU with the reclaimPolicy set to "Retain". 

- For a file based StorageClass, it is recommended to use premium_lrs or premium_zrs SKU and using NFS with the following mount options: soft, timeo=300, actimeo=1, retrans=2, vers=4.1, _netdev 

What to do next 
After setting up Kubernetes cluster with required infrastructure, you can register a cluster as a data plane and then provision capabilities on the data plane. 

See the following topics: 

- Registering a Data Plane 

- Provisioning a Capability


## Setting up Kubernetes Cluster on Google Cloud Platform(GCP)

Before registering the data plane, you must set up the Kubernetes cluster with the required infrastructure. Use the following steps to set up the Kubernetes cluster infrastructure on Google Cloud Platform (GCP). 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up Kubernetes Cluster and infrastructure on GCP. You can choose the way suitable for you to set up required infrastructure for data plane. 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop for Data Plane 

For hands on experience to set up Kubernetes Cluster on GCP, refer Data Plane Cluster Workshop on GitHub . 

## Provisioning Infrastructure using Platform Provisioner 

Platform Provisioner is a tool to help you quickly set up the cluster with all required infrastructure. For more information, see Platform Provisioner by TIBCO® available on GitHub.
