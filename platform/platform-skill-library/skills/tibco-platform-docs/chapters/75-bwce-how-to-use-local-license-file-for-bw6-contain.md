# BW6: How to use local license file for BW6 (Containers) Apps running in Platform

## How to use local license file for BW6 (Containers) Apps running in Platform

Procedure 
- Create a local license file. 
- Create a kubernetes secret from a license file in the dataplane namesapce where BW6 (Containers) capabilities are deployed. 
For example, 
kubectl create secret generic license-file -n cp1-ns --from-file=All_S_QWASZ_LOCAL_Retail-DoNotREDISTRIBUTE.bin 
- Deploy the BW6 (Containers) app using helm managed way. For more information, see Deploying an App using Helm Charts . 

- Add the secret created in step 2 as volume to pod and volumemount in the app container from Helm configuration tab. 

volumes:
- name: license-volume
secret:
defaultMode: 420
optional: false
secretName: license-file 

volumeMounts:
- mountPath: /temp/
name: license-volume 

- Update the activationServiceUrl value under the dpConfig: to /temp . This is where license file is volume mounted in the app container. 

- Start the app. 
App will start and will refer license file from /temp location.
