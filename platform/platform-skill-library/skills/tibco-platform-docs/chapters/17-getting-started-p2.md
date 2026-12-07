# Getting Started (Part 2)

## TIBCO Control Plane Home Page

When you sign in to TIBCO Control Plane , the Home page is displayed. The username with which you have logged in is shown in the top-right corner. The Home page displays cards with information on the data planes status, top capabilities deployed, application overview, Kubernetes, and bare-metal assets. 

For TIBCO Operated Control Plane , the data displayed on all the cards and Kubernetes assets list includes the data from data planes registered across Control Plane instances. For self-hosted TIBCO Control Plane , the data displayed is from TIBCO Control Plane instance where you have signed in. 

Note: Region selector is available in TIBCO Operated Control Plane environment only, for self-hosted TIBCO Control Plane , region selector is not available. 

Note: To get more help on any of the features, click in the top-right corner and then click Help Documentation . 

## Data Planes Running 

The data planes Running card displays the number of data planes running successfully, running with warnings, and the number of data planes with critical errors. This includes data Planes running on both Kubernetes and bare-metal. Click View status in detail to view monitoring details page. 

## Data Plane Regions 

The data plane regions widget gives you a unified view of data plane regions and their geographical distribution. The data plane region is the region in which your Kubernetes cluster is deployed. You need to provide a data plane region when registering a data plane. Currently this widget displays regions for Kubernetes data planes and not bare-metal data planes. 

## Capability Overview 

This section displays a key metric for each capability across all the data planes registered in this subscription. 

BW6: Displays the count of TIBCO ActiveMatrix BusinessWorks 6.x applications deployed in bare-metal data planes. 

BE: Displays the count of TIBCO BusinessEvents applications deployed in bare-metal data planes. 

BW5: This is the count of TIBCO ActiveMatrix BusinessWorks 5 apps or adapters in bare-metal data planes that had at least one instance in running or stopped state during the 5-minute window before the refresh time. 

BW6 (Containers): This is the count of TIBCO BusinessWorks 6 (Containers) apps deployed in Kubernetes data planes at the time of refresh. 

Flogo: This is the count of Flogo apps deployed in Kubernetes data planes at the time of refresh. 

EMS: This is the count of TIBCO Enterprise Message Service capability instances across all the data planes registered in this subscription. 

## Application Overview 

This section displays the count of apps and adapters across all the data planes registered in this subscription. 

For Kubernetes data planes, the number represents the count of all BW6 (Containers) and Flogo apps in running, scaling, or warning state at the time of refresh. 

For Control Tower data planes, the number represents the count of BW5 apps or adapters that had at least one instance in running state during the 5-minute window before the refresh time. 

## Viewing Assets 

In the Assets section, the list of apps from your Kubernetes and bare-metal data planes is displayed. You can toggle between Kubernetes and Control Tower assets from the top. Click the app name to navigate to the app details page. The application list contains apps deployed using TIBCO Control Plane and auto discovered BW6 (Containers) apps. On the Control Tower tab, you can monitor the status of all the Control Tower applications under a single pane. To view app list for a product, select the product from the All Products drop-down. The data displayed is from data planes registered in TIBCO Control Plane instance where the user is logged in. 

Note: The application list on the Home page shows only applications from namespaces the logged-in user has permission to view. 

Note: You cannot click apps deployed on data planes registered in other Control Plane regions, they are in read-only mode.


## Switching Between TIBCO Control Plane Regions

TIBCO Control Plane supports switching between multiple regions - US West and Europe. You can switch between regions by using the region selector in the top-right corner. Regions are TIBCO Control Plane regions and not data plane regions. 

Note: Region instances are available for TIBCO Operated Control Plane environment. For self-hosted TIBCO Control Plane , region instances are not applicable. 

The region selector helps you to: 

- View data planes registered in multiple TIBCO Control Plane regions. 

Note: Data Planes not registered in the current TIBCO Control Plane region are in view only mode. You cannot edit, update, or delete them. 

- View health of data plane registered in multiple TIBCO Control Plane regions. 

- View Capabilities and applications deployed in multiple TIBCO Control Plane regions. 

Note: Capabilities and apps deployed on data planes registered in other TIBCO Control Plane region are in view only mode. You cannot edit, update, or delete them. 

- Work seamlessly on all regions. However, you can work in only one region at a time.


## Downloading TIBCO Control Plane Tools

You can download the tools such as TIBCO Business Studio for BusinessWorks ™, and TIBCO Flogo® Extension for Visual Studio Code from the Downloads page in TIBCO Control Plane . 

Procedure 
- Sign in to TIBCO Control Plane . 
- From the side navigation bar, click Downloads . 
- To download a tool, click Get on the card. It will redirect to TIBCO downloads site from where you can download the tools.
