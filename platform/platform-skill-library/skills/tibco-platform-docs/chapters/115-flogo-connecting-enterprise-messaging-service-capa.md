# Flogo: Connecting Enterprise Messaging Service capability in TIBCO Flogo

## Connecting Enterprise Messaging Service capability in TIBCO Flogo

# Connecting Enterprise Messaging Service capability in TIBCO Flogo 

You can connect the Enterprise Messaging Service™ (EMS) capability with TIBCO Flogo®. To connect to the Enterprise Messaging Service™ capability, ensure you have provisioned EMS in your Data Plane. For more information, see Provisioning the TIBCO Enterprise Message
Service™ Capability . 

Once you have provisioned EMS, you can view the instance details on the TIBCO Enterprise Message Service Instance Details page. 

To connect EMS capability with TIBCO Flogo®, you need to follow the below-mentioned steps in TIBCO Flogo® Extension for Visual Studio Code . 

Before you begin 

- Download TIBCO Flogo® Extension for Visual Studio Code . See Downloading the Extension . 

- Build apps using TIBCO Flogo® Extension for Visual Studio Code . For more information, see TIBCO Flogo® documentation . 

Procedure 
- In TIBCO Flogo Extension for Visual Studio Code , open the Explorer view (Ctrl+Shift+E) from the activity bar of Visual Studio Code . 
- Navigate to your workspace and open the app for which you want to supplement the Enterprise Messaging Service™ (EMS) connection. 
- On the editor pane, click the Connections tab. 
- Click Create . 
- Select EMS Connection Configuration to create a connection. 
- Populate the fields available with the EMS server connection details. 
- Set the ServerUrl to the Client TCP URL that is provided when the EMS capability is provisioned. 
- Click Save . 

Result After the shared resource is configured with the EMS URL, the connection is established with the EMS Server.
