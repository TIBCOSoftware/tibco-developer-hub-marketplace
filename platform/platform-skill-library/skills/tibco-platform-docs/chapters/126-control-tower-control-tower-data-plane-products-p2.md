# Control Tower: Control Tower Data Plane: Products (Part 2)

## Deleting an Application

When you delete an application, all files associated with that application are removed and it becomes unavailable from TIBCO Control Plane. You must upload the related enterprise archive file again to recreate the application if you wish to use it. 

Note: A deployed application must be undeployed before it can be deleted. 

To Delete An Application: 

Procedure 
- Click Applications . 

- Select the application to delete. 

- Click Delete . 

- Click OK in the confirmation dialog.


## Truncating or Purging Application Revisions

You can specify how many recent revision entries to keep in the revision history for an application. By default, TIBCO Control Plane maintains the history of all application revisions.
This operation purgees old revisions from the revision histories of the selected applications. 

To Specify Maximum Revisions for an Application 

Procedure 
- Click Application Management . 

- Click Application > Configuration , where Application is the application created when you loaded the archive. 

- Click the application name in the Configuration Builder area. 

- Change the Max Deployment Revision field to the number of revisions you wish to keep. This is -1 by default, meaning all revisions are kept in the history. 

- Click Save , then click OK . 

The next time you deploy a new revision of the application, TIBCO Control Plane purges the extra old revisions from the revision history. 
For example, if there were ten revisions in the revision history and you specified 5 in the Max Deployment Revision field and deployed a new revision of your application, you can see that only the five most recent revisions are kept in the revision history. 

To Purge Revisions Immediately 

Click the Truncate Revision button in the application’s Configuration panel. TIBCO Control Plane purges old revisions immediately, according to the value you specify in the Max Deployment Revision field for the application.


## Reverting to a Previously Deployed Application

When you revert an application, you select a different version of the currently deployed application to deploy. When you deploy, service instances and process engines are stopped, updated, and restarted. Any component that is removed from a machine as a result of the revert operation is undeployed from that machine. 

Note: Reverting an application is only possible if you have deployed an application more than once. 

To Revert to a Previously Deployed Application 

Procedure 
- Click Application Management . 

- Click Application > Configuration , where Application is the application created when you loaded the archive. 

- In the Configuration Builder panel, click Revert . The deployed revisions and the time at which each was deployed display. 

- Click the button next to the revision you wish to use. 

- Click Revert . The application is now shown as ready to deploy in the Configuration Builder. 

- Click Deploy .


## Upgrading an Application

If you have installed a new version of TIBCO software on a machine that is part of your administration domain, and the software is used in one or multiple applications, you can use the Upgrade feature to enable the applications to use the upgraded software. 

Note: The All Applications console can be used to easily upgrade multiple applications. 

The Upgrade feature remaps properties in the service instances and process engines properties files to use the new software targets. After you have upgraded, you must continue to use the upgraded software. That is, you cannot revert to using the previous software version. 

You must redeploy your applications after upgrading. The Upgrade panel gives you the option to deploy after upgrading. However, if you wish to redeploy using the dynamic encryption key, you must manually redeploy using the Deploy Configuration dialog. See Deploying an Application . 

This operation upgrades the service instances and process engines in the selected applications to use a new software version. 

To Upgrade an Application 

Procedure 
- Click Application Management . 

- Click Application > Configuration , where Application is the application created when you loaded the archive. 

- In the Configuration panel, click Upgrade . 

- Select Deploy after upgrade to redeploy your application as part of the upgrade. You can redeploy later. 

- Select Start successfully deployed services to deploy, stop and restart your service instances and process engines. If Deploy after upgrade is not selected, this option is not available. 

- Select the software to upgrade. 

- Review the upgrade summary. 

- Click Upgrade .


## View History Dialog

History Number 

Indicates the number of times the deployment has been changed. 

Description 

Displays information about the deployment.


## Managing Folders

If the structure of the applications you expect to manage using TIBCO Control Plane is complex, you can organize the applications into folders. After creating a folder, you can add applications to the folder and can also create sub-folders to form a tree. 

Note: When you delete a folder, the folder contents are also deleted. 

To move a folder, you must have Administer permissions on the source folder (including its contents) and the destination folder. 

To Create a Folder 

To create a new folder, click either + or Create SubFolder . 

Procedure 
- Select either Application Management , or a previously created folder. 

- Click New Folder . When you are inside any folder, you can create a subfolder using three different options: 

- Plus (+) Icon – Click the “+” icon on the left panel to add a new subfolder. 
- Create SubFolder Button – Use the “Create SubFolder” button available in the folder view. 
- Kebab Menu (⋮) – Click the three-dot (⋮) menu next to the folder name and select “New Subfolder.” 

- Provide a folder name and, optionally, a description and contact. 

- Click Create . 

To Delete A Folder: 

Procedure 
- Select the folder’s parent, either Application Management, or a previously created folder. 

- Select the foldername and click the Kebab Menu (⋮) next to the folder name and select “Delete”. 

- Click Delete . 

Note: To create or delete a folder, add applications to a folder, or create sub-folders, you must have write permissions to the folder. 

To Move A Folder: 

Procedure 
- Select the folder’s parent, either Application Management, or a previously created folder. 

- Select the folder to move. 

- Click Move . 

Moving an Application to a Folder 

If you wish to organize your applications into folders, or need to move your application for other reasons, you can do so from the Application Management console. 

Note: To move an application, you must have Administer permissions on the application and the destination folder. 

To Move an Application to a Folder
: 

Procedure 
- Click Application Management or All Applications . 

- Create folders, as required. 

- Select the application you wish to move. 

- Select the destination folder path. 

- Click Yes .


## Services

This section explains how to start,stop and kill process engines and service instances. It also explains how to view the log files generated by the processes. 

In the Services tab, the services instance of an application is listed along with the following data: 

Fields Description 

Service Instance Name The named instance of the application running on a particular machine. Click the Service Instance Name to view the detailed information. And click the Service Instance Name tab to search for the running service instances. 

Uptime Displays the number of days and hours that this service instance has been running.
You can sort the uptime (the default values are in ascending order). 

Process ID The Process ID for this service instance . 

Domain The TIBCO Runtime Agent domain registered on the Data Plane. 

State The state of a particular service instance or process engine. Click the State tab to filter the state of a service instance according to All, Running, Stopped, Initializing . 

FT Group The name of the fault-tolerant group for the specific service instance. 

Machine Name The name of the machine on which this process engine or service instance is running. Click the Machine Name to navigate to the machine page. 

Application Name Application name in which the service instance is present. 

Software 
The name of the TIBCO product to which the service instance belongs, with its version number. 

#### Process Engines and Service Instances Overview 

To view all process engines and service instances for the administration domain in the TIBCO Control Plane, select the Services console. It allows you to view and change the status of all instances running in the administration domain. The console displays the service instance name, uptime value, Process ID, Domain Name, State of the service instance, FT group, Machine Name and Application name to which this Service Instance belongs to. 

To view all process engines and service instances for an application, select the corresponding application, and then choose Service Instances. Only process engines and service instances for that application are displayed. 

### Starting or Stopping a Service Instance or Process Engine 

After you have deployed an application, you can change the service instance or process engine state from different parts of the TIBCO Control Plane. 

Procedure 
- Under Services , select the check box next to a service or process, and then choose the appropriate button, which becomes available. 

- After clicking on an application , select the Services option in the left hand side pane. Select the check box next to a service instance, and then choose the appropriate button, which becomes available. 

- TIBCO Administrator itself is also listed as component software. 

To Stop or Stop a Service Instance or Process Engine 

Procedure 
- Under Services , or go directly to a specific application and select Services. 

- Select the service instances, process engines or both to start and click Start . Click Stop or Kill to shut down the service. 

### Services Dialog 

- Refresh: Updates the status of the service instance. 
- Start: Starts the selected service instance or process engine. 
- Restart: Restarts the selected service instance or process engine. 
- Stop: Stops the selected service instance or process engine. 
- Kill: Forces an immediate shutdown of each selected service instance or process engine. 

To view the complete path of the deployed application, hover over the icon. 

Click Service Instance Name ( TIBCO ActiveMatrix BusinessWorks™ 5 or TIBCO ActiveMatrix® Adapters ), to view the following details: 

- Processes 

- Monitoring 

- Logs 

- Traces 

Subtopics


## Application Services

Subtopics


## Processes

The Processes tab renders the graphical process definition diagram for a deployed BW5 service instance, as designed in TIBCO Designer, directly in Control Plane. 

It removes the need to open the EAR or TIBCO Designer to see how a process is wired. The diagram is read-only and shows the design-time flow, including activities, transitions, groups, and process starters, as published in the deployed archive. 

## Prerequisites 

Note: On a data plane whose TIBCO Runtime Agent is older than the required version, the Processes tab is not displayed and the Service Instance page opens on Monitoring instead. 

Item Requirement 

Minimum TRA version 5.13.0 HF7 

Scope BW5 service instances only. The tab is not available for ActiveMatrix Adapter service instances. 

Note: In mixed environments, the Processes tab appears only for service instances running a supported agent. The tab may be visible for some instances and not others within the same domain. 

## Viewing a Process Diagram 

Procedure 
- Go to the Control Tower data plane and open the BW5 domain. 

- Open the application, then select the service instance. You can reach it from the domain Services list, the application Service Instances list, or the application configuration Services view. 

- The Service Instance page opens on the Processes tab by default. 

- Select a process in the left pane to display its diagram in the right pane. 

Note: Service instance links now land on Processes rather than Monitoring . Existing bookmarks to the Monitoring tab still work. 

## Page Layout 

The Processes tab uses a two-pane layout. 

The left pane lists every process definition in the deployed archive. Each entry shows the short process name. Hovering over an entry shows the full folder path of the process definition. 

The right pane shows the selected process name, its full path, the zoom toolbar, and the diagram canvas. The first process in the list is selected automatically when the tab opens. 

## Fields and Controls 

Field Description 

Search Process Name Filters the process list as you type. Matching is on the process name and is not case sensitive. Use the clear icon to reset the list. 

Process list All process definitions in the deployed archive for the selected service instance. Select an entry to load its diagram. 

Process name and path The name of the selected process and the full path of its process definition file within the archive. 

Diagram canvas The graphical view of the selected process. Activity names longer than the display limit are shortened. Hover an activity to see its full name. 

## Zoom and Navigation Controls 

Control Description 

Zoom out , Zoom in Steps the zoom by a fixed increment. The current percentage is shown between the two buttons. 

Reset Returns the diagram to its original size. Disabled when already at original size. 

Ctrl and mouse wheel Zooms in and out over the canvas. 

Mouse wheel alone Scrolls the canvas. 

Click and drag Pans a diagram that is larger than the visible area. 

## Zoom Range 

Property Value 

Minimum zoom 25% 

Maximum zoom 400% 

Step 25% 

Default 100%
