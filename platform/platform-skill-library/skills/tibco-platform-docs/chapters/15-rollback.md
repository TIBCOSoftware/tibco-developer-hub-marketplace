# Rollback

Subtopics


## Control Plane Rollback

In case of any failures during upgrade, you can rollback to the previous TIBCO Control Plane version you have upgraded from. 

Important: It is recommended to perform a rollback on the Control Plane before upgrading any Data Planes or capabilities. Failing to do so may cause runtime failures due to API or schema incompatibilities. 

Before you begin 

- Run the following command to view the release history: 
helm history <release> -n <namespace> 
- Note the specific revision number you want to revert to. 

When installing TIBCO Control Plane , if manageDbSchema in Helm chart values is set to false, the chart does not manage database schemas. You must use the script provided in GitHub repository to create, upgrade, and delete databases externally. For more information, see PostgreSQL Database Management Script . Depending on manageDbSchema value, you can rollback using one of the following ways. 

## Automated Schema Management 

This case applies when manageDbSchema in tibco-cp-base chart values is set to true. The schema downgrade occurs automatically with the Helm rollback. 

Run the following command to perform the rollback: 
helm rollback <release> <revision-number> -n <namespace> --wait 

## User Managed Schema 

This case applies when manageDbSchema in tibco-cp-base chart values is set to false. You must manually manage the database schema rollback. 

Procedure 
- Ensure that you export the following values. 
export PGHOST=localhost
export PGPORT=5432
export MASTER_PGUSER=postgres
export MASTER_PGPASSWORD=postgres
export POD_NAMESPACE=cp1-ns
export DB_PREFIX=cp1_ 
- Ensure that you send port forward request. 
kubectl port-forward $(kubectl get pods -n tibco-ext | grep postgres | cut -d " " -f 1) -n tibco-ext 5432:5432 
- Run the database rollback script. The postgres-helper.bash script is located in GitHub Repository . 
postgres-helper.bash rollbackDbSchema <chart-version> 
For example: 
postgres-helper.bash rollbackDbSchema 1.16.0 
- Run the Helm rollback command: 
helm rollback <release> <revision-number> -n <namespace> --wait 

## Post Rollback Verification 

After completing the rollback, verify the system's state. 

- Check Pod Status: Ensure all Control Plane pods are running. 
kubectl get pods -n <namespace> 

- Check Helm Status: Confirm that the Helm release status shows deployed. 
helm status <release> -n <namespace> 

- Verify Database Schema Version: Run this command from within a Control Plane pod to check the database schema version. 
SELECT version FROM schema_version ORDER BY version DESC LIMIT 1; 

- Check EFS latest.json : Confirm that the latest.json file on EFS reflects the rolled-back version. 
cat /efs/latest.json


## Capability Rollback

In case of any failures during upgrade, you can rollback to the previous capability version you have upgraded from. 

Before you begin 

- You must have Capability Manager permission. For more information, see Permissions . 

Procedure 
- From the sidebar, click the Data Planes menu. 
- To navigate to the data plane details page, click Go to Data Plane . 
- Click Data Plane configuration . Navigate to Upgrade/Rollback page. 

- On the Capabilities tab, click Rollback next to the version that you want to roll back to. You can only roll back to the previous version that you have upgraded from. 

Note: For TIBCO Enterprise Message Service capability, rollback is not supported. 

Note: For TIBCO Developer Hub capability, rollback to a previous version is supported only if backstage version of the previous capability is same as the latest capability backstage version. For example, rollback from TIBCO Developer Hub 1.11.0 to TIBCO Developer Hub 1.10.0 is supported but not to 1.9.0 and earlier. Because backstage version is upgraded in the 1.10.0 release. 

- Click Yes, Rollback to confirm. 

Note: The linked resources will remain same as those of the current capability version and may need to be manually updated post rollback from Data plane configuration in case of any issues. 

Note: Post rollback, in case the linked resources are updated, the capability is required to be refreshed. 

Result After the rollback is completed, you can verify the capability version on the capability card.
