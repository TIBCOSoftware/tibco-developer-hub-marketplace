# BW6: TIBCO BusinessWorks6 (Containers) Capabilities Page

## TIBCO BusinessWorks6 (Containers) Capabilities Page

The TIBCO BusinessWorks6 (Containers) capabilities page displays information about the App Builds , Available TIBCO Software & Plugins On This Data Plane , and Available Supplements tabs. 

The following items of the TIBCO BusinessWorks6 (Containers) capabilities page are displayed. 

Item Description 

> Returns to the data plane page. 

Capability Name Displays TIBCO BusinessWorks6 (Containers) , which is fixed capability name. 

Description Gives a text description of the app. Click to enter a new description. 

Tags Show the tags that have been added to the app. Click to add, edit, or delete tags. 

Update Configuration Updates the capability-linked configurations for the existing TIBCO BusinessWorks6 (Containers) capability. 

Data Plane Configuration Opens the data plane configuration. 

API Docs Opens the API documentation page on the Swagger UI. 

ID Displays the capability instance ID. To copy the ID, click the copy icon. 

Public API Path Displays the Public API endpoint path for TIBCO BusinessWorks6 (Containers) capability APIs. It is used while deploying an application on the data plane via the TIBCO ActiveMatrix BusinessWorks 6.x Maven plug-in. 

Last Modified Shows the date when the app was last modified. 

Status Indicates whether the app is running, stopped, not pushed, ready, and incomplete. 

## App Builds 

The following items are shown for the App Builds tab. 

Item Description 

Name The App Build name. 

ID App Build ID. 

Created By The creator who created the app build. 

Created The date the app build is created on. 

Included Plugins The plug-ins that are included with the app build. 

## The Shortcut Menu 

On the right side of the App Builds tab, three icons appear to the right: a trash can icon, the hamburger menu, and a caret control: 

Item Description 

Delete Deletes the selected app build. If an application is running in the background for the selected build, then you cannot delete the app build and an Operation Failed error message is shown. To delete the app build, first delete the application. 

Check Usage This checks which apps are using the selected build and the status of the app. The version, app name, namespace, and status of the running app is displayed. 

Deploy Deploy an app from the selected build and provide the auto scaling and resource configuration details. For more information, see Deploying an App Build . 

Rebuild Rebuilds an app with new options. For more information, see Creating and Deploying a new App Build . 

Import Build Builds that are saved or exported previously can be imported in the capability. 

Export Archive Downloads the EAR archive for the selected build in the build list. 

## Available TIBCO Software & Plug-ins On This Data Plane 

The following items are shown for the Available TIBCO Software & Plugins On This Data Plane tab. 

Item Description 

Package The name of the software or plug-in. 

Version The version number of the software or plug-in. 

Supplement Required This shows if the package requires a supplement. The Uploaded , Not Required , Not Applicable , and Not Uploaded are the options. If the package is not uploaded, you can upload it by clicking the Upload Now link. 

Delete Deletes the selected software or plug-in. If an application or build is referencing the selected plug-in, then you cannot delete the app plug-in and an Operation Failed error message is shown. To delete the plug-in, first delete the applications and builds that are referencing the selected plug-in version. 

Show Base Images 
This icon displays the Base Version and Base Image Tags details available for the TIBCO BusinessWorks6 (Containers) Provision on the data plane page. You can also register (already pushed into data plane image repository) your own custom created base images. 

Users can provide values for the Base Image Name and Base Image Tag fields. If they want to reference a custom base image from a different repository, they can specify the Base image path accordingly. Click Add to save the new base image name and tag. 

Click Update . The new base image name and tag are available on the dataplane. These base image name and tag can be used to build apps. Use the delete option to delete the default or newly added TIBCO BusinessWorks6 (Containers) base image from dataplane. 

## Available Supplements 

The following items are shown for the Available Supplements tab. 

Item Description 

Name The name of the supplement. 

File The file used by the supplement. 

Date Uploaded The date the supplement was uploaded on. 

Uploaded By The user who uploaded the supplement. 

## The Shortcut Menu 

On the right side of the Available Supplements tab, two icons appear to the right: a trash can icon and the hamburger menu: 

Item Description 

Export Exports the supplement file.
