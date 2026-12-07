# Control Tower: Control Tower Data Plane: Products (Part 16)

## AppNodes

An AppNode is a JVM process that hosts applications created in TIBCO Business Studio for BusinessWorks. An AppNode can belong to only one AppSpace. For more information, see AppNodes . 

On the Domain card, click AppNodes to access the AppNodes in the selected domain. On the AppNodes tab, the available AppNodes are listed along with the following data: 

Field Description 

Name The named instance of the AppNode. 

Status The status provides the information of each AppNode in the domain. For example, Running , Stopped , Unreachable , Deploying , and so on. 

AppSpace The AppSpace to which the AppNode is associated with. Click the AppSpace name to navigate to the AppSpace page. 

Config State The configuration status of the AppNode. 

Uptime The number of days and hours that the AppNode instance has been running. 

Applications The count of application instances to which the AppNode is associated with. Click the Application name to navigate to the Applications page. 

Machines The name of the machine on which the AppNode instance is running. Click the Machine name to navigate to the Machines page. 

Agents The name of the BWAgent associated with the AppNode. Click the Agent name to navigate to the Agents page. 

(Dropdown) Expand the dropdown arrow in the last column to view the following AppNode monitoring details: 

- PID : It shows the process ID. 

- Active Threads : It shows the count of the threads that are currently active or running. 

- CPU Usage : It shows the CPU usage by the selected AppNode. 

- Memory Usage : It shows the memory usage by the selected AppNode. 

- Heap-Memory Usage : It shows the heap-memory usage by the selected AppNode. 

- Max-Heap Usage : It shows the maximum amount of heap memory that is allowed to use by the selected AppNode. 

Note: You can sort all the above fields (the default values are in ascending order). 

## Additional Details of the Selected AppNode 

The header displays the AppNode name along with the AppNode status next to it. Click Details next to the AppNode's "status" to view additional details of the selected AppNode. The AppNode page displays the following AppNode-specific details: 

Field Description 

App Instance 
The App Instance tab lists all the ActiveMatrix BusinessWorks application process instances associated with the selected AppNode along with the following information: 

- Name : The named instance of the application associated with the selected AppNode. 

- Version : The version of the application instance. 

- Status : The information about the success or failure of each application instance. For example, Running , Stopped , Unreachable , Deploying , and so on. 

- Config State : The information about the configuration status of each application instance. 

- Profile : The application profile associated with the selected AppNode. 

Command History The Command History tab displays the details of the commands run for the selected AppNode along with the following information: 

- Command Name : The named instances of the commands used for running the selected AppNode. 

- Command Parameters : The information that the command needs to run. 

- Execution Status : The information about the success or failure of each command after execution. 

- Timestamp : The date and time at which the command has been run. 

- User : The name of the user who has run the command.


## AppSpaces

An AppSpace is a collection of one or more AppNodes. A domain contains one or more AppSpaces. AppSpaces span multiple physical machines across networks. An AppSpace manifests on the physical machine as a predefined folder structure that contains information about the applications deployed in that domain. One or more than one application can be deployed to an AppSpace. For more information, see AppSpaces . 

On the Domain card, click AppSpace to access the AppSpaces in the selected domain. On the AppSpace Details tab, the available AppSpaces are listed along with the following data: 

Field Description 

Name The named instance of the AppSpace. 

Status The status provides the information about the success or failure of each AppSpace in the domain. For example, Running , Stopped , Unreachable , Deploying , or so on. 

Deployment State The deployment status provides the information about the success or
failure of each deployed process in the application. 

MinNodes The minimum number of AppNodes for this AppSpace. 

Applications The count of application instances deployed to the AppSpace. Click the Application count to view the application instances. 

AppNodes The count of AppNodes in the AppSpace. Click the AppNode count to view the AppNodes in the selected AppSpace. 

Agents The count of BWAgents associated with the AppSpace. Click the Agent count to view the Agents. 

## Additional Details of the Selected AppSpace 

The header displays the AppSpace name along with the AppSpace status next to it. Click Details next to the AppSpace status to view additional details like the AppNodes , Deployment State and the Description of the selected AppSpace. The AppSpace page displays the following AppSpace-specific details: 

Field Description 

Application The Application tab lists all the ActiveMatrix BusinessWorks application instances deployed to the selected AppSpace along with the following information: 

- Name : The named instance of the application deployed to the selected AppSpace. Click the Application Name to navigate to the Application Details page. 

- Version : The version of the application instance. 

- Status : The information about the success or failure of each application. For example, Running , Stopped , Unreachable , Deploying , and so on. 

- Deployment State : The information about the deployment status of each application with the selected AppSpace. 

- Profile : The application profile associated with the selected AppSpace. 

AppNodes The AppNodes tab lists all the AppNodes comprising the selected AppSpace along with the following information: 

- Name : The named instance of the AppNode. Click the AppNode Name to navigate to the AppNode Details page. 
- Status : The information about the success or failure of each AppNode in the selected AppSpace. For example, Running , Stopped , Unreachable , Deploying , or so on. 

- Config State : The information about the configuration status of each AppNode with the selected AppSpace. 

- Uptime : The number of days and hours that the AppNode instance has been running. 

- Machines : The named instance of the machine on which the AppNode instance is running. Click the Machine name to navigate to the Machine Details page. 

Agents The Agents tab lists all the BWAgents associated with the selected AppSpace along with the following information: 

- Name : The named instance of the BWAgent associated with the selected AppSpace. Click the Agent Name to navigate to the Agent Details page. 

- Status : The information about the success or failure of each BWAgent. For example, Running , Stopped , Unreachable , Deploying , or so on. 

- Version : The version of the BWAgent network. 

- Deployment State : The information about the deployment status of each BWAgent with the selected AppSpace. 

- Config State : The information about the configuration status of each BWAgent with the selected AppSpace. 

- Installations : The path where the BWAgent has been installed. 

Machines The Machines tab lists all the machines on which the selected AppSpace is running, along with the following information: 

- Name : The named instance of the machine on which the selected AppSpace is running. Click the Machine Name to navigate to the Machine Details page. 

- Status : The information about the success or failure of each machine. For example, Running , Stopped , Unreachable , Deploying , or so on. 

- Operation System : The operating system along with its version on which the machine is running. 

- IP Address : The IP address of each machine. 

- AppNodes : The count of AppNodes running on each machine. Click the AppNode count to navigate to the AppNode Details page. 

- Agents : The count of BWAgents associated with each machine. Click the Agent count to navigate to the Agent Details page. 

Installations The Installations tab displays the details of ActiveMatrix BusinessWorks 6 home using which AppSpace is created along with the following information: 

- Name : The named instance of the installation file for the selected AppSpace. 

- Machines : The named instance of the machine on which the AppSpace is running. Click the Machine name to navigate to the Machines page. 

- Agents : The named instance of the BWAgent associated with each AppSpace. Click the Agent name to navigate to the Agent Details page. 

- Location : The path where the ActiveMatrix BusinessWorks 6 product has been installed. 

Command History The Command History tab displays the details of the commands run for the selected AppSpace along with the following information: 

- Command Name : The named instances of the commands used for the selected AppSpace. 

- Command Params : The information that the command needs to run. 

- Execution Status : The information about the success or failure of each command after execution. 

- Timestamp : The date and time on which the command has been run. 

- User : The name of the user who has run the command.


## Machines

On the domain card, click Machines to access the machines in the selected domain. On the Machines tab, the available machines are listed along with the following data: 

Field Description 

Name The named instance of the machine. 

Status The status provides the information about the success or failure of each machine. For example, Running , Stopped , Unreachable , or so on. 

OS The operating system on which the machine is running. 

IP Address The IP address of the machine. 

AppNodes The count of AppNodes running on the machine. Click the AppNodes count to view the AppNode-specific details. 

Agents The count of BWAgents running on the machine. Click the Agents count to view the Agent-specific details. 

Installations The count of installations performed on the machine. Click the Installations count to view the installation-specific details. 

## Additional Details of the Selected Machine 

The header displays the machine name along with the machine status next to it. Click Details next to the machine's "status" to view additional details of the selected machine. The Machines page displays the following machine-specific details: 

Field Description 

AppNodes The AppNodes tab lists all the AppNodes running on the selected machine along with the following information: 

- Name : The named instance of the AppNode. Click the AppNode Name to navigate to the AppNode Details page. 
- Status : The information about the success or failure of each AppNode. For example, Running or Stopped . 

- AppSpace : The AppSpace in which the AppNode is running. Click the AppSpace Name to navigate to the AppSpace Details page. 

- Config State : The information about the configuration status of each AppNode associated with the machine. 

- Uptime : The number of days and hours that the AppNode instance has been running. 

- Agents : The named instance of the BWAgent associated with each AppNode on the machine. Click the Agent name to navigate to the Agent Details page. 

Agents The Agents tab lists all the BWAgents running on the selected machine along with the following information: 

- Name : The named instance of the BWAgent running on the selected machine. Click the Agent Name to navigate to the AppNode details page. 

- Status : The information about the success or failure of each BWAgent. For example, Running , Stopped , Unreachable , Deploying , or so on. 

- Version : The version of the BWAgent network. 

- Uptime : The number of days and hours that the BWAgent has been running. 

- Config State : The information about the configuration status of each BWAgent with the selected machine. 

- AppNodes : The count of AppNodes associated with each BWAgent. Click the AppNode count to navigate to the AppNode Details page. 

- Installations : The path where the BWAgent has been installed. 

Installations The Installations tab displays the installation history for the selected machine along with the following information: 

- Name : The named instance of the ActiveMatrix BusinessWorks 6 installation file on the machine. 

- Agents : The named instance of the BWAgent running on the machine. Click the Agent name to navigate to the Agent details page. 

- Location : The path where ActiveMatrix BusinessWorks 6 has been installed on the machine. 

Post-clicking an Installation 

By clicking the installation Name , on the Software tab, you can view the following installation details: 

- Palette Name : The named instance of the palette. 

- Version : The ActiveMatrix BusinessWorks 6 product version. 

- Build : The build version used for installation. 

- Hotfix : The hotfix version used for installation. 

- Extensions : The count of extensions used for installation. 

To view more details about a palette, click the dropdown arrow . Then the following tabs are displayed: 

- Palettes : The Palettes tab lists all the palettes available after the ActiveMatrix BusinessWorks 6 installation. 

- Shared Resources : The Shared Resources tab lists the details about the shared resources available after the ActiveMatrix BusinessWorks 6 installation. 

## Machines (Global) 

On the Domain Management page, click Machines to access the global machines. On the Machines tab, all the machines available in the selected BW6 Network are listed along with the following data: 

Field Description 

Name The named instance of the machine. 

Status The status provides the information about the success or failure of each machine. For example, Running , Stopped , Unreachable , Deploying , or so on. 

Operating System The operating system on which the machine is running. 

IP Address The IP address of the machine. 

AppNodes The count of AppNodes running on the machine. Click the AppNodes count to view the AppNode-specific details. 

Agents The count of BWAgents running on the machine. Click the Agents count to view the Agent-specific details. 

Installations The count of installations performed on the machine. Click the Installations count to view the installation-specific details. 

For more information about post-clicking a machine Name , see Additional Details of the Selected Machine .
