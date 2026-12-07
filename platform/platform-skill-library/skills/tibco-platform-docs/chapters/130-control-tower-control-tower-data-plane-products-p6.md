# Control Tower: Control Tower Data Plane: Products (Part 6)

## Service Instance Configuration

Fields can be edited if this dialog is invoked from the Configuration Builder pane. If invoked from the Deployed Configuration pane, the fields are read-only. 

### General Tab 

The General tab displays the following information: 

Fields Description 

Software that will run the used by the service instance. 

Machine On which this instance has been set up to run. 

Operating System Operating system used by this machine. 

Service Instance Name 
Name of the service instance. 

Note: The name of the Service instance must not exceed 64 characters. 

Description Description for this service instance. 

Contact Contact for this service instance. 

### Server Settings Tab 

Procedure 
- In TIBCO Control Plane, click Applications . 

- Select an application and expand Configuration 

- Click the Process Archive . 

- Click the Server Settings tab. 
- Change options as required. 
- Click Save . 

#### General 

Fields Description 

Start on Boot Specifies that the service instance is started when the machine on which the service instance is installed restarts. The service instance is not restarted when the administration server is restarted. Make sure that Hawk Agent is working. For file based domain, service instance deployed with Start on Boot option starts only if the Administrator server is running. For a data-based domain, the Administrator server does not need to be running; the database must be up. 

Enable Verbose Tracing Enables verbose tracing, in particular, for TIBCO BusinessWorks service instances. 

Max Log File Size (KB) Specifies the maximum size (in Kilobytes) a log file can reach before the engine switches to the next log file. 

Max Log File Count 
Specifies the maximum number of log files to use. When log files reach the size specified in the Max Log File Size field, the engine begins writing to the first log file again. 

Thread Count Thread Count specifies the number of threads to use to execute process instances. The number of threads determines how many process instances can execute concurrently. Set the number of threads to a value that is appropriate for your operating system and physical machine configuration. You should measure the available CPU and memory resources on your system under a typical processing load to determine if the default value of 8 threads is appropriate for your environment. For example, if engine throughput has reached a plateau, yet measurements show that CPU and memory are not fully utilized, increasing this value can have a positive effect on throughput. Typical numbers of worker threads range between 4 and 32. Specifying too low a value can cause higher memory use and lower engine throughput even though spare CPU resources exist. Specifying too high a value can cause CPU thrashing behavior, or an increase in latency caused by a large number of messages in the message queue. 

#### Java 

This pane is only available for Java applications. 

Fields Description 

Prepend to Classpath The items you supply here are prepended to your CLASSPATH environment variable. You can specify a Java code editor, or the jar file from a JNDI provider if you wish to use TIBCO BusinessWorks to receive and process JMS messages. 

Append to Classpath The items you supply here are appended to your CLASSPATH environment variable. You can specify a Java code editor, or the jar file from a JNDI provider if you wish to use TIBCO BusinessWorks to receive and process JMS messages. 

Initial Heap Size (MB) Initial size for the JVM used for the process engine. Default is 32 MB. 

Maximum Heap Size (MB) 
Maximum size for the JVM used for the process engine. Default is 128 MB. 

Java Thread Stack Size (KB) Size for the thread stack. Default is 128 KB. 

#### NT Service 

Fields Description 

Run as NT Service Select to run this service as a Microsoft Windows Service. You can then manage the engine as you would any other service, and you can specify that it starts automatically when the machine reboots. 

Warning When running a service instance as an NT Service, you must use the TIBCO Control Plane GUI to start and stop the instance. Manually starting or stopping the instance directly from the NT Service console is not supported. 

Startup Type Choose one of the service startup types, Automatic, Manual, or Disabled. 

Login As 
Specify the login account for the service, if any. The domain name must be specified. If the user is defined on the local machine, the domain is ".". For example, user jeff on the local machine would be specified as .\jeff 

Password Click set to define the password for that service, if any. 

### Graceful Shutdown tab 

Procedure 
- In the TIBCO Control Plane GUI, click Application . 

- Select an application and expand it to view a process engine. 

- Click a process engine. 

- Click the Graceful Shutdown tab. 
- Change options as required. 
- Click Save . 

This tab appears only if you have displayed this dialog from a process. You can specify how a graceful shutdown occurs. 

#### Kill Jobs Timeout 

Specifies the maximum timeout in seconds after you click the Stop button that the process engine will wait for jobs to finish before shutting down the engine. A zero (0) value means 0 seconds, which effectively turns the graceful shutdown into an immediate shutdown. 

#### Wait for Checkpoint 

When selected, causes the process engine to wait for all jobs to finish after you click the Stop button (up to the maximum timeout) before shutting down the engine, rather than removing jobs at their next checkpoint.


## Resource Management Overview

The Resource Management module allows you to manage application domains, view all installed software or product components registered in the administration domain, and manage machines in the domain. 

Subtopics


## Installed Software Dialog

Export 

Allows you to export inventory information for the selected item(s) to a .csv (comma-separated values) file, which can be opened with Microsoft Excel under Microsoft Windows and with other editors or spreadsheets on other platforms. 

Enable, Disable 

When a machine is part of an administration domain, all software from TIBCO becomes known to the corresponding administration server and visible in TIBCO Control Plane and updates occur automatically while TIBCO Hawk agent service is running on that machine. If the TIBCO Hawk agent is stopped, it checks for TIBCO software on that machine when it is restarted, and updates the information the administration server has about the software in the domain. 

When you disable software on a machine, that software on that machine is no longer available to applications. As a result, the software is not available in the deployment configuration dialog. For example, if you installed TIBCO BusinessWorks on two machines, you can disable the software on one machine to force any deployment to go to the other machine. 

Enabling software is usually done after you have disabled it and is not necessary otherwise. 

To Disable Installed Software 

Procedure 
- Click Resource Management > Installed Software . 

- In the Installed Software console, select the software to disable. 

- Click Disable . The software is displayed with a red X over it. 

Add Custom Software 

You can manage custom software from the Installed Software console in the TIBCO Control Plane UI. Once the software has been added to the domain, you can deploy applications that use that software just as you would deploy any other TIBCO application.
When a TIBCO product such as a TIBCO adapter or TIBCO BusinessWorks is installed on a machine that belongs to an administration domain, the software is automatically added to the domain. Similarly, if a machine is added to an administration domain, the TIBCO products on it are automatically added to the domain. However, custom software, such as adapters built using the TIBCO Adapter SDK must be added explicitly. 

You can remove custom software from the display by selecting the software and clicking Remove . 

Allows you to add custom software to this administration domain using TIBCO Control Plane UI. 

To Add Custom Software 

Procedure 
- Click Resource Management > Installed Software . 

- Click Add Custom Software . 

- Select the machine to which you wish to add the custom software, and then click OK. 

- Provide information in the panel that is displayed, and then click OK .
After selecting the machine on which the software is to be added and clicking OK, the following fields become available: 

- Machine: Name of the machine to which the software is to be added. Click Change to add to a different machine. 

- Software Type: Must match the software type used to build an enterprise archive file. 
- Software Display Name: Name displayed when monitoring the software. 
- Version: A four-component number indicating the software version, for example 5.1.3.0. This number is then matched against enterprise archive files loaded for this software. If the enterprise archive file specifies a later version, it cannot be deployed. 
- Executable (Full Path): The full path to the executable for this custom software. 
- Software is Adapter: Select this box if your custom software is an adapter, clear the box otherwise. 
- Java Software: Select this box if your custom software is written in Java, clear the box otherwise. 
- Java Start Class: Provide the Java start class. 
- Java Start Method: Provide the Java start method. 
- Java Stop Method: Provide the Java stop method. 
- Java Classpath: Provide the Java classpath 

Remove Custom Software 

Select the custom software package to remove from this list and click Delete . 

Software List 

- Software: Name of the installed software 
- Install Date: Time and date at which this component was installed. 
- Component Path: Location of the component on the machine displayed in the Machine column. 
- Machine: Name of the machine on which the component has been installed. 
- IP Address: IP address of the machine. 
- OS/Version: Operating system information. 
- Enabled: Displays enabled if this software has been enabled (the default), Disabled otherwise.


## Machines

Display information about the machine and processes running on the machine. 

You can view the list of machines in a grouped manner based on Hawk Cluster and OS/Version by using Group By . 

General Tab 

General Information: Displays general information about the machine including: 

- Uptime: Displays the number of days and hours this machine has been running since the machine has been rebooted. 
- IP Address: IP address of this machine 
- OS/Version: Operating system and version. 
- Virtual Memory Usage: The virtual memory usage for this machine. If any bars are yellow or red, there might be a problem. 
Note: Memory usage (in KB) displayed on Tibco Admin GUI represents the virtual memory consumption by a running process on the UNIX/Linux platform which indicates how much memory the program is able to access at present. This is not the actual physical memory a process consumes. While on the windows platform, memory usage (in KB) displayed represents the working set memory. The working set of a process is a collection of those pages in its virtual address space that have been recently referenced. It includes both shared and private data. 

- CPU Usage: CPU usage for that machine. There is one bar for each CPU. Bars change to yellow or red for high usage. 
- Disk Usage: Disk usage on that machine. There is one bar for each disk on the machine. Bars change to yellow or red for high usage. 
Note: It requires a TIBCO Hawk agent to be running on the machine. 

Processes Tab 

When you click the Processes tab, the display changes to show processes running on that machine. By default, only TIBCO processes are displayed. You can click Show All Processes for a display of all processes running on that machine; then click Hide Non-TIBCO Processes to show only TIBCO processes (the default). 

Show All Processes: The following information is available in the Processes display: 

- PID: Process identifier. 
- Process name: Name of the process. 
- CPU (%): Percent of CPU this process is currently consuming. 
- Memory (KB): Number of kilobytes used by this process. 
- TIBCO Components: Product name of the deployed application or TIBCO service. 
Note: It requires a TIBCO Hawk agent to be running on the machine. 

Agent Tab 

When you click the Agent tab, it displays the list of the available agents, their description and the instance details of the agents running on the particular selected machine. 

- Name: Name of the Agent. 
- Instance: Instance details 
- Description: Description about the agent in brief. 

Active Alerts: 

Shows all currently active alerts on this machine. Alerts can be configured using the Configure Monitoring tab. 

- Date/Time: Date and time of this alert. 

- Alert Level: Depending on whether you chose High, Medium, or Low when you configured this alert, the display will change 

- Source: Alert source, such as Machine, Software Container, or Process 

- Text: Alert text. 

Subtopics


## Configuring Monitoring for a Machine

You can specify when and how you wish to be alerted by Control Tower if problems occur. You can either use a preconfigured TIBCO Hawk rulebase or configure alert events manually. A Hawk rulebase is created using the TIBCO Hawk product. You can use the TIBCO Hawk to specify a very large number of alert conditions and alert results. You must have purchased the full TIBCO Hawk product to configure and use custom TIBCO Hawk rulebases. A TIBCO Hawk agent service must run on the machine to which you wish to send the alert if you wish to create, modify, or delete alerts. 

Removing a rulebase from the list and then sending the updated list of rulebases to the machine will not cause the removed rulebase to be cleared. You must explicitly clear the monitoring configuration first and then send the updated monitoring information using the Send Configuration to Machine button. However, for modifying existing rulebases, you can just send without clearing. 

Procedure To Add a Preconfigured TIBCO Hawk Rulebase 
- Click Machines tab. 

- Click a machine name. 

- Click Configure Monitoring tab. 

- Click Add Rulebase. 

- Click Browse and navigate to the directory where your TIBCO Hawk rulebases are defined. Select a rulebase and click Open. 

- Upload and complete. 

Procedure To Add an Event 
- Under Events, click Add Event . 

- Define the event that should trigger the alert. Depending on the event type, the rest of the event panel will change. 

- Click Save , and then in the next screen. 

- Click Send Configuration to Machine . 

Procedure To Clear a Monitoring Configuration From a Machine 
- Click Clear Configuration from Machine . 

- The alerts are now deactivated, but are still stored on your machine for later use, if required. Click Send Configuration to Machine if you wish to reactivate the alerts. 

Procedure To Delete a Monitoring Configuration From a Machine 
- Under Rulebases or Events, select the configuration to remove and then click Delete .
