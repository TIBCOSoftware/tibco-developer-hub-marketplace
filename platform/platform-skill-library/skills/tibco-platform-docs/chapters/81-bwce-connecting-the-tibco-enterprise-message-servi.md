# BW6: Connecting the TIBCO Enterprise Message Service capability

## Connecting the TIBCO Enterprise Message Service capability

To connect to the TIBCO Enterprise Message Service™ capability, ensure that you have provisioned EMS capability in your data plane. For more information, see Provisioning the TIBCO Enterprise Message Service Capability . 

After you have provisioned EMS capability, you can view the instance details on the TIBCO Enterprise Message Service™ Instance Details page. 

' 

Note: Ensure that the EMS client libraries are supplemented in the TIBCO BusinessWorks6 (Containers) capability. For more information, see Uploading Supplements for Plug-ins . 

Procedure 
- In TIBCO BusinessWorks6 (Containers) , add the EMS Server connection details in the Provider URL field for the JMS Connection Shared Resource. 

For more information, see JMS Connection in the TIBCO BusinessWorks6 (Containers) Bindings and Palette Reference . 
- Set the Provider URL field to the Client TCP URL option or the Client SSL URL option that is provided when the EMS capability is provisioned. 

For more information on EMS connection and Authentication, see Provisioning the TIBCO Enterprise Message Service Capability . 

Result After the shared resource is configured with the Provider URL, the connection is established with the EMS Server.
