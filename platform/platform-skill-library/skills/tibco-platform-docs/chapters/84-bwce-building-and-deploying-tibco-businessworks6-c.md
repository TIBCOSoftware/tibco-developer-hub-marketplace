# BW6: Building and Deploying TIBCO BusinessWorks6 (Containers) Applications

## Building and Deploying TIBCO BusinessWorks6 (Containers) Applications

You can build and deploy TIBCO BusinessWorks6 (Containers) applications in TIBCO Business Studio for BusinessWorks to data plane using the deploy maven goal. 

Note: This feature is available only when the Deployment Target in TIBCO Business Studio for BusinessWorks is set to Container . 

Procedure 
- In TIBCO Business Studio for BusinessWorks , right-click the .application file and
select Generate POM for Application . 
- From the Generate POM for Application window, select Platform as Deploy Options and click Next . 

- Specify the values for the following fields: 

Build name : The name of the build. 

Application name : The name of the application. 

Profile : Select the profiles from the dropdown the are available for the applications. 

Replicas : The number of instances started for the application. 

Enable Auto Scaling : Select the checkbox to enable auto scaling for an application. 

EULA : Select the EULA checkbox to deploy applications to the TIBCO Control Plane . 

- Click Finish . 
It converts the existing projects to Maven type and a new project *.application.parent , is added. It also creates a pom.xml file. 
- To run the Maven goal, right-click the .parent application , and select Run As > Maven build . 

- Provide the Maven goal deploy in the Goals field, then click Apply and Run . 

Result Once the build is successful, you can view the app build in the App Builds tab on the TIBCO BusinessWorks6 (Containers) capabilities page. You can also view the running applications on the data plane details page. 

The deploy maven goal has five parameters that you must pass when adding the goal. 

deploy -DdpUrl="Dp_URL" -DauthToken="Authentication_Token" -DbaseVersion="Base_Version" -DbaseImageTag="Base_Image_Tag" -Dnamespace="Dp_Namespace" 

For example, deploy -DdpUrl="https://api.bw-dp.us-west.epass-dev.dataplanes.pro/tibco/bwce/" -DauthToken="<oauth-access-token>" -DbaseVersion="2.9.0" -DbaseImageTag="94-2.9.0-V23.2-GA-temurin" -Dnamespace="dp-bw-dev-ns" 

To deploy apps to data plane from TIBCO Business Studio for BusinessWorks using helm deployment, use the maven command: 
deploy -DplatformDeployViaHelm=true -DdpUrl="DP URL" -DauthToken="Authentication_Token" -Dnamespace="Dp_Namespace" -DvaluesYamlPath="yaml file path" 

Note: If values.yaml file is already present in the application project, then in the maven command file path argument " DvaluesYamlPath " can be skipped. 

To use the deploy maven goal, configure the following parameters: 

- Dp URL : The data plane URL. To copy the URL, click the copy icon of the Public API Path for your data plane. 

- Authentication Token : Generate this token from Settings when you log in to your data plane. 

- Base Version : The TIBCO BusinessWorks6 (Containers) base version details available for the TIBCO BusinessWorks6 (Containers) Provision on the data plane page. 

- Base Image Tags : The base image tag name details available for the TIBCO BusinessWorks6 (Containers) provisioned on the data plane page. 

- Namespace : The namespace of the data plane. To copy the namespace, click the copy icon . 

You can also perform specific actions using the flags below: 

- Build: To create app build on platform use the maven command, 
deploy -DplatformBuild=true -DdpUrl="Dp_URL" -DauthToken="Authentication_Token" -DbaseVersion="Base_Version" -DbaseImageTag="Base_Image_Tag" -Dnamespace="Dp_Namespace" 

- Deploy: To create app instance of build use the maven command, 
deploy -DplatformDeploy=true -DdpUrl="Dp_URL" -DauthToken="Authentication_Token" -DbaseVersion="Base_Version" -DbaseImageTag="Base_Image_Tag" -Dnamespace="Dp_Namespace - DbuildId="Buid_ID" -Deula=true 

- Scale: To scale the apps use the maven command, 
deploy -DplatformScale=true -DdpUrl="Dp_URL" -DappId="App ID" -Dreplicas=1 -DauthToken="Authentication_Token" -Dnamespace="Dp_Namespace" 

- Upgrade: To upgrade the apps use the maven command, 
deploy -DplatformUpgrade=true -DdpUrl="Dp_URL" -DauthToken="Authentication_Token" -DbuildId="Buid_ID" -DbaseVersion="Base_Version" -DbaseImageTag="Base_Image_Tag" -Dnamespace="Dp_Namespace" -Deula=true 

After you upgrade to the third hotfix for TIBCO BusinessWorks6 (Containers) 2.10.0, the bwdeploy maven goal is available. 

Note: The bwdeploy maven goal must be run on the application project and not on the parent project. 

The bwdeploy maven goal has five parameters that you must pass when adding the goal. 

com.tibco.plugins:bw6-maven-plugin:bwdeploy -DdpUrl="Dp_URL" -DauthToken="Authentication_Token" -DbaseVersion="Base_Version" -DbaseImageTag="Base_Image_Tag" -Dnamespace="Dp_Namespace" 

For example, com.tibco.plugins:bw6-maven-plugin:bwdeploy -DdpUrl="https://api.bw-dp.us-west.epass-dev.dataplanes.pro/tibco/bwce/" -DauthToken="<oauth-access-token>" -DbaseVersion="2.9.0" -DbaseImageTag="94-2.9.0-V23.2-GA-temurin" -Dnamespace="dp-bw-dev-ns" 

To deploy apps to data plane from TIBCO Business Studio for BusinessWorks using helm deployment, use the maven command: 
com.tibco.plugins:bw6-maven-plugin:bwdeploy -DplatformDeployViaHelm=true -DdpUrl="DP URL" -DauthToken="Authentication_Token" -Dnamespace="Dp_Namespace" -DvaluesYamlPath="yaml file path" 

Note: If values.yaml file is already present in the application project, then in the maven command file path argument " DvaluesYamlPath " can be skipped. 

To use the bwdeploy maven goal, you can configure the parameters and perform specific actions similar to that of the deploy maven goal.
