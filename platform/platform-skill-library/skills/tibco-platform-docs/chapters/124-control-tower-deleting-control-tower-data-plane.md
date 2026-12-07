# Control Tower: Deleting Control Tower Data Plane

## Deleting Control Tower Data Plane

Before you begin 
You must have Data Plane Manager permission to delete the Control Tower Data Plane . 

## Delete Data Plane 

If the tibtunnel is never connected 

Click the vertical ellipsis on the Data Plane card and click Delete Data Plane . 

Note: You can view only the Delete Data plane option if the tibtunnel was never connected. 

If the tibtunnel is connected 

Perform the following steps to delete a Control Tower Data Plane : 

Procedure 
- In the TIBCO Control Plane, click the Data Planes menu on the sidebar. 

- Click the vertical ellipsis icon on the Data Plane card. 

- Click Delete Data Plane. 

- Copy or download the commands displayed on the dialog. And select the confirmation checkbox. 

- Click Delete . The data plane gets deleted from the UI. 

- Run the commands which you have copied or downloaded in step 4. This is required to manually delete remaining artifacts of the data plane from your cluster. 

## Force Delete Data Plane 

For Control Tower Data Plane , if the user is unable to delete the data plane because of lost tunnel connectivity, the user can use the force delete option. 

Note: Force Delete Data Plane option is available only if the tunnel is connected at least once. Even if the unregistering domain fail, the data plane can still be deleted from the Control Plane UI. 

Follow the below steps to force delete Control Tower Data Plane . 

Procedure 
- In the TIBCO Control Plane, click the Data Plane menu from the sidebar. 

- Click the vertical ellipsis icon on the Data Plane card. 

- To force delete a data plane, click Force Delete Data Plane . The confirmation dialog opens. 

- Copy or download the cleanup commands displayed on the confirmation dialog. 

- Click Delete Data Plane . 

- Run the commands which you have copied or downloaded in step 4. This is required to manually delete remaining artifacts of the data plane from your cluster. 

Subtopics
