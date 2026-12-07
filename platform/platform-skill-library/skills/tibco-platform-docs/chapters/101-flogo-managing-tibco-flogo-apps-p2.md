# Flogo: Managing TIBCO Flogo apps (Part 2)

## Deploying a Flogo App using Helm Charts

This topic describes how to deploy a Flogo application to a data plane using the Helm Charts. Before you begin, ensure that you have created an app build. To learn how to create an app build, see Building and Deploying a Flogo Application . 

Procedure 
- In the Deploy App dialog, click Deploy app in the Managed By Helm Charts card. 

Tip: You can access the Deploy App dialog in two ways: 

- If you have just created an app build, select Deploy App on the Finished tab. 

- In the App Builds section, click the menu next to the app you want to deploy, and then select Deploy . 

- On the App and Resource Configurations tab, specify the values for the following fields: 

Field Description 

Application Name 
Specify the name of your application. 

Default : The application name is automatically retrieved from the uploaded .flogo or .json file. 

Note: When naming your application, ensure that the name contains only lowercase letters (a-z), numeric characters (0-9), and hyphens (-). Hyphens must be placed in the middle of the name, not at the beginning or end. For example, abcdefg , 123458 , abcd458 , or 12-ab-4 are valid. Any other characters, such as uppercase letters, spaces, or special symbols, cause the deployment to fail. 

NameSpace 
Before specifying a namespace in this field, ensure that you have created it. As you type, the field autosuggests a list of existing namespaces. 

Tip: If you type a non-existing namespace, it suggests the commands to create it in your data plane. 

Note: If a namespace is not specified, the default namespace of the data plane is used. 

A data plane can have multiple namespaces, which are linked to a service account of the respective data plane. To create a namespace other than the default data plane namespace, see Deploying App Outside Data Plane Namespace . 

Chart Name 
Specify the chart name of the app managed by Helm Chart. 

Note: If the chart name is not specified, the default chart name of the data plane is used. 

Chart Version 
Specify the chart version of the app managed by Helm Chart. 

Note: If the chart version is not specified, the default chart version of the data plane is used. 

Retain Failed App Select this checkbox to retain the app if the deployment fails. If the checkbox is not selected, the app will not be retained in case of a deployment failure. 

Application Tags 

Click the icon to add tags for your application to enhance searchability and categorization. 

- Click Next . 

- On the YAML Editor tab, add or edit app configuration details. 

Tip: To configure custom metrics for Horizontal Pod Autoscaler (HPA) when deploying an app using the Helm chart, update the autoscaling.customMetrics section in the values.yaml file to define the desired scaling metrics. 
Here is a sample for adding custom metrics: 

Copy 
autoscaling: 
enabled: true 
customMetrics: 
- type: Pods 
metric: 
name: custom_requests_per_second 
target: 
type: AverageValue 
averageValue: "100" 

Tip: To attach a volume to an app container, add volumeMounts in the 'flogoapp' section and volumes at the parent level in the YAML file. 

• Here is a sample for adding volumeMount in the 'flogoapp' section: 

Copy 
flogoapp: 
volumeMounts: 
- name: app-volume 
mountPath: "<Path to mount the volume. Example: "/flogo-files"> 

To use this volume for a connector, add the mountPath to the file. For example: /flogo-files/<file name> . 

• Here is a sample for adding volumes at parent level in the YAML file: 

Copy 
volumes: 
- name: app-volume 
persistentVolumeClaim: 
claimName: "<Name of the PVC you created earlier>" 

Tip: To configure the Flogo application container's root filesystem as read-only, set readOnlyRootFilesystem to true when deploying a Flogo app using the Helm chart. The default value is false . You must use TIBCO Flogo version 2.25.11 or higher to enable the read-only root filesystem feature. 
Copy 
... 
flogoapp: 
securityContext: 
allowPrivilegeEscalation: false 
# To enable readOnlyRootFilesystem, the app build must use the flogo version 2.25.11 or higher. 
readOnlyRootFilesystem: false 
capabilities: 
drop: 
- ALL 
- CAP_NET_RAW 
... 

Tip: To enhance your Flogo application with initialization or sidecar containers, you can add initContainers and sidecars sections to the values.yaml file. This allows for running preliminary tasks or auxiliary services alongside your main application container. 

- Here is a sample for adding an initContainer : 

Copy 
initContainers: 
- name: init-myservice 
image: busybox 
command: ['sh', '-c', 'echo The app init container is running! && sleep 60'] 

- Here is a sample for adding a sidecar container: 

Copy 
sidecars: 
- name: sidecar-myservice 
image: busybox 
command: ['sh', '-c', 'echo The app sidecar container is running! && sleep 3600'] 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Deploy App . 

Result The Flogo application is deployed on your data plane. On the Finished tab, you can click the respective buttons to view app builds, view deployed apps, or view app details. 

Note: 

- Apps deployed using a Helm chart are identified with the " Managed" label in the App Details page. This label indicates that the app deployment is managed through Helm, providing clear identification of Helm-managed applications. 

- Apps deployed using the Helm chart APIs cannot be managed using the Flogo provisioner APIs. You can manage these apps using the Helm Chart APIs for Application Management and Application and Build Management APIs . 

## Rotating the Client Certificate on Kubernetes Without Restarting the App 

Store the client certificate and key in a Kubernetes Secret, using the file names expected by the app: 

Copy 
kubectl create secret generic mtls-client-cert -n <namespace> \ 
--from-file=client.crt=<cert-file> --from-file=client.key=<key-file> 

Mount the Secret as a directory in the app container. Do not use subPath . Then set the app properties as follows: 

Copy 
CLIENT_CERT = file:///mnt/mtls/client.crt 
CLIENT_KEY = file:///mnt/mtls/client.key 

For Helm-managed apps, configure the volume and volume mount as follows: 

Copy 
volumes: 
- name: mtls-client 
secret: 
secretName: mtls-client-cert 
flogoapp: 
volumeMounts: 
- name: mtls-client 
mountPath: /mnt/mtls 
readOnly: true 

To rotate the certificate, update the Secret in place: 

Copy 
kubectl create secret generic mtls-client-cert -n <namespace> \ 
--from-file=client.crt=<new-cert-file> --from-file=client.key=<new-key-file> \ 
--dry-run=client -o yaml | kubectl apply -f - 

Kubernetes updates the mounted files in the running pod, usually within a minute. The app uses the new certificate on its next new TLS connection and logs Reloaded the client certificate of the REST invoke activity. No app or pod restart is needed. 

Note: The files are not updated when you mount the Secret using subPath . The CA/server certificate is not reloaded.


## Deploying a Flogo App using Custom Application Image

You can build Flogo applications outside TIBCO Platform by using TIBCO Flogo® - App Build Command Line Interface. You can deploy these applications to TIBCO Platform using your own custom application image with all dependencies preinstalled. This approach provides the capability to: 

- Deploy applications directly to TIBCO Platform without requiring Internet access to Flogo provisioner. 

- Eliminate the need to provisioning Flogo Connectors and supplements separately in your Data Plane. 

- Create lightweight application images based on Alpine or Debian, instead of using the default Amazon Linux image. 

Procedure 
- Build a Docker image for your application with all required dependencies. 

The following are the sample start.sh and Dockerfile: 

- start.sh 

Copy 
#!/usr/bin/env bash 
mkdir -p /app/logs/${HOSTNAME}/flogoapp 
export FLOGO_FILES_ROOT_DIR="${FLOGO_FILES_ROOT_DIR:-/tmp/flogo}" 
./flogo-app 2>&1 | tee >(rotatelogs -t /app/logs/${HOSTNAME}/flogoapp/otel.log 10M) 

- Sample Dockerfile 

Copy 
FROM alpine:3.19 
LABEL maintainer="Cloud Software Group, Inc." 

# Set language and locale related variables 
# Set LD_LIBRARY_PATH for native libraries 
# Update PATH to include required directories 
ENV LANG=C.UTF-8 \ 
LC_ALL=C.UTF-8 \ 
LD_LIBRARY_PATH=/opt/oracle/instantclient_21_13 \ 
PATH=/opt/oracle/instantclient_21_13:$PATH 

# Install dependencies: 
# - apache2-utils: required by rotatelogs command in the buildpack script 
# - bash: required for running shell scripts 
# - ca-certificates: for SSL/TLS support 
# - curl: to download Oracle Instant Client 
# - gcompat: provides compatibility for glibc applications on Alpine 
# - libaio, libnsl: required for Oracle 
# - libstdc++: required for C++ applications, including Oracle Instant Client 
# - libpq: required for PostgreSQL 
# - shadow: to run groupadd and useradd commands 
# - unixodbc, unixodbc-dev: required for TDV 
# - unzip: to extract supplement zip files 
RUN apk add --no-cache apache2-utils bash ca-certificates curl gcompat libaio libnsl libstdc++ shadow unzip && \ 
mkdir -p /opt/oracle /home/flogo /app/logs /usr/tp/flogo && \ 
groupadd -g 1000 flogo && \ 
useradd -u 1000 -g 1000 -s /bin/sh -M flogo 

# Download and extract Oracle Instant Client 
WORKDIR /opt/oracle 
RUN curl -O https://download.oracle.com/otn_software/linux/instantclient/2113000/instantclient-basic-linux.x64-21.13.0.0.0dbru.zip && \ 
unzip instantclient-basic-linux.x64-21.13.0.0.0dbru.zip && \ 
rm instantclient-basic-linux.x64-21.13.0.0.0dbru.zip 

# Set working directory and copy application files 
WORKDIR /usr/tp/flogo 
COPY start.sh flogo-app ./ 

# Set permissions and ownership 
RUN chown -R flogo:flogo /opt/oracle /home/flogo /app/logs /usr/tp/flogo && \ 
chmod +x start.sh flogo-app 

# Run as non-root user 
USER flogo 

# Start the application 
ENTRYPOINT ["./start.sh"] 

- Push the application image to your registry, such as Docker Hub or a private registry. 

- Obtain the fully qualified image name from your image registry. For example: us-central1-docker.pkg.dev/my-username/flogo-app:v1.0.1 

- Create a context by specifying the appropriate flags using TIBCO Flogo® - App Build Command Line Interface and TIBCO Flogo® Extension for Visual Studio Code version 1.3.2 or higher. For more information on how to install and use TIBCO Flogo - App Build CLI, see Installing TIBCO Flogo - App Build CLI . 

Example: 
flogobuild create-context -n " <context-name> " -v " <path-to-.vsix file> " --set-default 
- After creating the context, create the TIBCO Platform deployment zip file for your Flogo application using Flogo® - App Build Command Line Interface (CLI). 

Example: 
flogobuild build-tp-deployment -f " <path-to-flogo-app-file> " -i " <fully-qualified-custom-container-image-name> " -c " <context-name> " -t " <tag1, tag2> " -o " <path-for-zip-file> " -z " <zip-file-name> " 
Note: The -t and -z flags are optional. If you want to use the default context, you do not need to specify the -c flag. For more information about the build-tp-deployment command, see Building Flogo App Executable and Docker Image Using Flogo - App Build CLI . 

- Import the generated build.zip file to TIBCO Platform. For more information, see App Builds . 

- Deploy your custom app image build using either the Flogo provisioner or Helm chart. For more information, see Deploying a Flogo App using Flogo Provisioner or Deploying a Flogo App using Helm Charts . 

Note: 

- If you use a private image repository, specify the repository password in the imagePullSecret field of the values.yaml file to enable image pulling in the container. 

- To view the custom image tag or application metadata, go to the hamburger menu on the App Details Page and click App Information . You can also view the custom image tag in the YAML editor under the Helm Configuration tab of the application. 

- You cannot upgrade applications deployed with a custom Docker image using the TIBCO Platform Web UI.
