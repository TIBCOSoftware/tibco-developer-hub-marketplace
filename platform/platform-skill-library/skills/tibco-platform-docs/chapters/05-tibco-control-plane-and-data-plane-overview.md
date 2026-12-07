# TIBCO Control Plane and Data Plane Overview

# TIBCO Control Plane and Data Plane Overview 

TIBCO Control Plane brings together a range of capabilities to give you a unified experience. TIBCO Control Plane enables you to manage and monitor TIBCO capabilities running on any cloud platform or bare-metal. Managing a large number of business applications; starting from deployment,
integration, scaling, flexibility for future changes, and monitoring pose a challenge to organizations. TIBCO Control Plane helps to solve many of these challenges. 

TIBCO Control Plane is an interface used to deploy, manage, and monitor TIBCO applications and capabilities on cloud and bare-metal infrastructures. TIBCO Control Plane enables you to provision, manage, and monitor all of your data planes from one central place. TIBCO Control Plane is available as two offerings: TIBCO® Operated Control Plane and self-hosted TIBCO Control Plane . In TIBCO Operated Control Plane , all aspects including infrastructure, storage, resources, and security are fully managed by TIBCO. In self-hosted TIBCO Control Plane , you must manage all aspects such as deployment, storage, resources, and security. 

Data Plane is a logical group of TIBCO applications, capabilities, and third-party supporting tools running on cloud or bare-metal. Data plane serves as a platform to run multiple capabilities. 

## Benefits of TIBCO Control Plane 

- Single pane of glass view for your cloud and bare-metal infrastructure 

TIBCO Control Plane brings together TIBCO capabilities such as integration, messaging, event processing, and data management within a single platform. Using TIBCO Control Plane you can deploy, manage, and monitor these capabilities on your cloud of choice, across hybrid environments, or on bare-metal infrastructure. 

- Cloud-native platform to accelerate your cloud journey 

To remain competitive and improve customer experience, businesses must transition from legacy platforms to a cloud-native IT infrastructure. TIBCO Control Plane empowers you with the right tools to accelerate your cloud journey. TIBCO Control Plane enables you to develop, run, deploy, and scale applications across cloud environments of your choice. 

- Unified Developer Experience 

TIBCO Developer Hub is a developer portal that empowers a broad array of contributors in the organization to develop mission-critical solutions. 

- Greater visibility into your systems using Observability 

TIBCO Control Plane provides a centralized observability dashboard to monitor your entire infrastructure and troubleshoot the issues. With observability, your DevOps teams can identify and debug issues quickly in production environments. 

## Capabilities Provided by TIBCO Control Plane 

The following capabilities are available on the TIBCO Control Plane : 

- TIBCO BusinessWorks™ 6 (Containers) 

With TIBCO BusinessWorks 6 (Containers), your integration specialists can implement application strategies using both traditional enterprise integration patterns and modern cloud-based API-led approaches built with microservices and containers. A zero-code model-driven environment based on Eclipse simplifies development complexity, helping reduce your costs and speed your time to market. For more information, see Provisioning TIBCO BusinessWorks6 (Containers) Capability . 

- TIBCO BusinessWorks™ 5 (Containers) 

TIBCO BusinessWorks™ 5 (Containers) is an integration product suite for enterprise, web, and mobile applications. You can provision the TIBCO BusinessWorks™ 5 (Containers) capability to deploy, manage, and monitor TIBCO BusinessWorks™ 5 (Containers) applications by TIBCO Control Plane. For more information, see Provisioning TIBCO BusinessWorks™ 5 (Containers) Capability . 

- TIBCO Flogo® 

TIBCO Flogo® enables developers to easily build ultralight, event-driven microservices and functions using a browser-based flow designer. The apps can be easily deployed to server-less environments, container platforms, and devices at the network edge. For more information, see Provisioning and Upgrading TIBCO Flogo Capability . 

- TIBCO Enterprise Message Service™ 

TIBCO Enterprise Message Service™ is a standards-based enterprise messaging platform that brings together different IT assets and communications technologies on a common real-time backbone and manages the real-time flow of information. For more information, see TIBCO Enterprise Message Service Overview . 

- TIBCO® Developer Hub 

TIBCO Developer Hub is the developer portal. It is a one-stop portal that has a centralized catalog, restore order to microservices and infrastructure, and ship code. For more information, see TIBCO Developer Hub Overview . 

- Observability 

You can use observability tools to monitor, troubleshoot, and debug data planes, capabilities, and applications effectively. For more information, see Observability in TIBCO Control Plane . 

Subtopics


## TIBCO Control Plane Terminology

In this topic, learn about the fundamental concepts, terms used in TIBCO Control Plane . 

## TIBCO Control Plane 

TIBCO Control Plane is the management and monitoring interface for capabilities and applications. Control Plane is used to deploy, manage, and monitor multiple data planes and the applications and services running on each data plane. Control Plane provides a UI and CLI to manage and monitor multiple data planes and the applications running on each data plane. 

TIBCO Control Plane is available as two offerings: 

- TIBCO Operated Control Plane : In TIBCO Operated Control Plane , infrastructure, storage, database, security, and all other aspects are fully managed by TIBCO. There are multiple instances for the TIBCO Operated Control Plane available in different regions. 

- TIBCO Control Plane : In this you are responsible for managing all aspects including infrastructure, resources, deployment, configuration, and security. Each instance of self-hosted TIBCO Control Plane is isolated from other TIBCO Control Plane instances. 

## Data Plane 

Data plane is a logical group of TIBCO capabilities, applications, and third-party supporting tools running on any public cloud, private cloud, or on-premises infrastructure. Consider a data plane as your Kubernetes cluster consisting of one or more namespaces. The specified Kubernetes cluster can have one or many data planes and each of these data planes correspond to one or many namespaces. Once you register a data plane on TIBCO Control Plane , Control Plane can communicate with data plane through tunnel. You can provision one or more capabilities on a data plane. After you have provisioned capability on a data plane, you can deploy and manage your apps on data plane. You can also register your bare-metal TIBCO products as a data plane and monitor it by using TIBCO Control Plane . 

## Control Tower Data Plane 

Consider Control Tower data plane as your Kubernetes cluster. The Control Tower data plane consists of TIBCO Platform components which runs inside the cluster in a namespace with the supporting Kubernetes resources. After registering Control Tower data plane, TIBCO Control Plane can monitor TIBCO products monitored by TIBCO Hawk®. Control Tower data plane needs to be configured to communicate to TIBCO Hawk Domains to collect and forward the monitoring data to TIBCO Control Plane . 

## TIBCO Developer Hub 

TIBCO Developer Hub is a portal for the developer using TIBCO Control Plane , which brings together all aspects of development. It is the developer’s guide to all the right resources, people, and tools within the organization. 

## Capabilities 

Capabilities are TIBCO product offerings such as TIBCO BusinessWorks 6 (Containers), TIBCO Flogo, TIBCO Enterprise Message Service provisioned on a data plane.


## Architecture Overview

Architecture is divided into two layers, Control Plane and one or more data planes. The following architecture diagram illustrates the various components of TIBCO Control Plane and data plane. 

TIBCO Control Plane and data plane contains the following architectural components: 

## TIBCO Control Plane 

TIBCO Control Plane is a central interface to manage and monitor Kubernetes data planes and Control Tower data planes. Web Server UI provides the user interface to manage and monitor data planes, capabilities, and applications. TIBCO Control Plane services perform different functions such as identity management, user subscriptions management, email service, and permission management and enforcement. In the preceding diagram, architecture for TIBCO Operated Control Plane is shown. 

For self-hosted TIBCO Control Plane , all the components get deployed in a single namespace. The single namespace is used across all subscriptions. The following diagram displays architecture for self-hosted TIBCO Control Plane . 

## Data Plane 

A data plane is a logical group of TIBCO capabilities and apps deployed on Kubernetes or bare-metal infrastructure. You can consider a data plane as your Kubernetes cluster consisting of one or more namespaces. When you register a data plane in Control Plane, infrastructure components such as tunnel, CP proxy, HA proxy get deployed in the data plane cluster. TIBCO Control Plane communicates with the data plane through tunnel and the data plane communicates with TIBCO Control Plane through CP proxy. 

## CP Proxy 

The CP proxy is an HTTP proxy running on a data plane. It works as a forward proxy by which it means proxying HTTP call from a data plane to the Control Plane API server. CP proxy handles the authentication required for public APIs exposed on the Control Plane API server. 

## Hybrid Proxy Operator 

Hybrid Proxy Operator is a set of instances distributed by Network Load Balancer and shared by all subscriptions. When the subscription is provisioned, one namespace is created that contains a hybrid server. Hybrid server is a single instance shared by all data planes in a subscription. For self-hosted TIBCO Control Plane , one hybrid server is started per subscription. 

## Ingress Controller / Gateway API Controller 

You can use Ingress Controller or Gateway API Controller to expose your application endpoints outside your Kubernetes cluster. The Kubernetes Gateway API standardizes traffic routing in Kubernetes clusters. The Gateway Controller manages all Gateway resources. It ensures correct implementation of configurations defined in Gateway resources. 

## TIBCO Services 

TIBCO services are services deployed by TIBCO Control Plane in a data plane. The following services are deployed in a data plane: 

- Observability service 

- BW provisioner 

- Flogo provisioner 

- Provisioner agent 

## Observability Backend 

The observability backend consists of ElasticSearch (Logs and Traces server) and Prometheus. Observability service on the data plane is responsible for sending logs and traces to the Elasticsearch server and metrics to Prometheus.
