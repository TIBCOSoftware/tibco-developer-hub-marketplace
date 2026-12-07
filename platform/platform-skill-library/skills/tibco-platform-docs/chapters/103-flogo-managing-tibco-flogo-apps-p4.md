# Flogo: Managing TIBCO Flogo apps (Part 4)

## Parameter Store Connection Parameters

Note: The information in this section is applicable for an app executable only. 

To connect to the AWS Systems Manager Parameter Store, configure the following properties at runtime. 

Property Required Data Type Description 

access_key_id Yes String Access ID for your AWS account. To protect the access key, an encrypted value can be provided in this configuration. For more information on how to encrypt a string, see Encrypting Password Values . 
Note: The encrypted value must be prefixed with SECRET: For example, SECRET:b0UaK3bTyD9wN+ZJkmlKRmojhAv+ 
This configuration is optional if use_iam_role is set to true . 

secret_access_key Yes String Secret access key for your AWS account. This account must have access to the Parameter Store. To protect the secret access key, an encrypted value can be provided in this configuration. For more information on how to encrypt a string, see Encrypting Password Values . 
Note: The encrypted value must be prefixed with SECRET: For example, SECRET:b0UaK3bTyD9wN+ZJkmlKRmojhAv+ 
This configuration is optional if use_iam_role is set to true . 

region Yes String Select a geographic area where your Parameter Store is located. This configuration is optional if use_iam_role is set to true and your Parameter Store is configured in the same region as the running service. When running in AWS services (for example, EC2, ECS, EKS), this configuration is optional if the Parameter Store is in the same region as these services. 

param_prefix No String This is essentially the hierarchy that your app follows to get to the app property location in the Parameter Store. It is the prefix to be prepended to the lookup parameter. This is helpful in case the parameter hierarchy is not fixed and may change based on the environment during runtime. 
This is also helpful in case that you want to switch to a different configuration service such as the Consul KV store. 
As an example of a param_prefix , if you have an app property (for example, Message ) that has two different values depending on the environment from which it is being accessed (for example, dev or test environment), the param_prefix for the two values can be /dev/<APPNAME / and /test/<APPNAME/ . At run time, the right value for Message is picked up depending on which param_prefix you specify in the FLOGO_APP_PROPS_AWS environment variable. Hence, setting a param_prefix allows you to change the values of the app properties at runtime without modifying your app. 

session_token Yes String Session token for your AWS account. This account must have access to the Parameter Store. This token expires in 24 hours. 

use_iam_role No Boolean Set to true if the Flogo app is running in the AWS services (such as EC2, ECS, EKS) and you want to use the IAM role (such as instance role or task role) to fetch parameters from the Parameter Store. In that case, access_key_id and secret_access_key are not required.


## Consul

Note: The information in this section is applicable for an app executable only. 

The Consul provides a key/value store for managing app configuration externally. Flogo allows you to fetch values for app properties from Consul and override them at runtime. 

Note: This section assumes that you have set up Consul and know-how Consul is used to store service configuration. Refer to the Consul documentation for consul-specific information. 

A Flogo app connects to the Consul server as its client by setting the environment variable FLOG_APPS_PROPS_CONSUL . At runtime, you must provide the Consul server endpoint for your app to connect to a Consul server. You have the option to enter the values for the Consul connection parameters. You have to type in their values as a JSON string. 

Consul can be started with or without acl_token . If using an ACL token, make sure to have the ACL configured in Consul. 

Subtopics


## Using Consul

Note: The information in this section is applicable for an app executable only. 

Below is a high-level workflow for using Consul with your Flogo app . 

Before you begin You must have access to Consul. 

Set up Consul and understand how Consul is used to store service configuration. For information on Consul, refer to the Consul documentation. 

To use Consul to override app properties in your app (properties that were set in Flogo ), perform the following steps: 

Procedure 
- Export your app. For instructions to export an app, see Exporting an App . 
- Configure key/value pairs in Consul for the app properties whose values that you want to override. At runtime, the app fetches these values from the Consul and uses them to replace the default values that were set in the app. 

Important: When setting up the Key in Consul, make sure that the Key name matches exactly with the corresponding app property name on the Environmental Controls tab on the Data Plane . If the property name does not match exactly, a warning message is displayed, and the app uses the default value for the property that you configured in Flogo . 

- Set the FLOGO_APP_PROPS_CONSUL environment variable to set the Consul server connection parameters. For more information, see Setting the Consul Connection Parameters .


## Consul Connection Parameters

Note: The information in this section is applicable for an app executable only. 

Provide the following configuration information during runtime to connect to the Consul server. 

Property Required Description 

server_address Yes Address of the Consul server, which could be run locally or elsewhere in the cloud. 

key_prefix No Prefix to be prepended to the lookup key. This is essentially the hierarchy that your app follows to get to the Key location in the Consul. This is helpful in case the key hierarchy is not fixed and may change based on the environment during runtime. It is also helpful in case that you want to switch to a different configuration service such as the AWS param store. Although it is a good idea to include the app name in the key_prefix , it is not required. key_prefix can be any hierarchy that is meaningful to you. 
As an example of a key_prefix , if you have an app property (for example, Message ) that has two different values depending on the environment from which it is being accessed (for example, dev or test environment), the <key_prefix> for the two values can be /dev/< APPNAME >/ and /test/< APPNAME >/ . At run time, the right value for Message is picked up depending on which <key_prefix> you specify in the FLOGO_APP_PROPS_CONSUL environment variable. Hence, setting a <key_prefix> allows you to change the values of the app properties at runtime without modifying your app. 

acl_token No Use this parameter if you have key access protected by ACL. Tokens specify which keys can be accessed from the Consul. You create the token on the ACL tab in Consul. 
During runtime, if you use the acl_token parameter, Key access to your app is based on the token you specify. 

To protect the token, encrypt the token for the key_prefix where your Key resides and provides the encrypted value of that token by prefixing the acl_token parameter with SECRET. For example, "acl_token": "SECRET:QZLOrtN3gOEpXgUuud6jprgo/WzLR7j+Twv28/4KCp7573snZWo+hGuQauuR2o/7TJ+ZLQ==" . Note that the encrypted value follows the key_prefix format. 
Provide the encrypted value of the token as the SECRET. SECRETS get decrypted at runtime. To encrypt the token, you obtain the token from the Consul. Then, encrypt it using the app executable by running the following command from the directory in which your app executable is located: ./< app_ executable > --encryptsecret < token_copied_from_Consul > 
The command outputs the encrypted token that you can use as the SECRET. 
Note: Since special characters (such as `! | < > & `) are shell command directives, if they appear in the token string when encrypting the token, you must use a backslash (\) to escape such characters. 

insecure_connection No 
Set to True if you want to connect to a secure Consul server without specifying client certificates. This should only be used in test environments. 

Default: False


## Setting the Consul Connection Parameters

Note: The information in this section is applicable for an app executable only. 

You set the values for app properties that you want to override by creating a Key/Value pair for each property in Consul. You can create a standalone property or a hierarchy that groups multiple related properties. 

Before you begin This document assumes that you have access to Consul and are familiar with its use. 

To create a standalone property (without hierarchy), you simply enter the property name as the name of the Key when creating the Key in Consul. When you create a property within a hierarchy, enter the hierarchy in the following format in the Create Key field in Consul: <key_prefix>/<key_name> where <key_prefix> is a meaningful string or hierarchy that serves as a path to the key in Consul and <key_name> is the name of the app property whose value you want to override. 

For example, in dev/Timer/Message and test/Timer/Message , dev/Timer and test/Timer are the <key_prefix> which could stand for the dev and test environments and Message is the key name. During runtime, you provide the <key_prefix> value that tells your app the location in Consul from where to access the property values. 

Warning: 

- The Key name in Consul must be identical to its counterpart on the Environmental Controls tab on the Data Plane . 
If the key name does not match exactly, a warning message is displayed, and the app uses the default value that you configured for the property in Flogo . 

- A single app property, for example, Message , is looked up by your app as either Message or <key_prefix>/Message in Consul. An app property within a hierarchy such as x.y.z is looked up as x/y/z or <key_prefix>/x/y/z in Consul. Note that the dot in the hierarchy is represented by a forward slash (/) in Consul. 

After you have configured the app properties in Consul, you need to set the environment variable, FLOGO_APP_PROPS_CONSUL , with the Consul connection parameters for your app to connect to the Consul. When you set the environment variable, it triggers the app to run, which connects to the Consul using the Consul connection parameters you provided and pulls the app property values from the key_prefix location you set by matching the app property name with the key_name . Hence, the Key names must be identical to the app property names defined on the Environmental Controls tab on the Data Plane . 

You can set the FLOGO_APP_PROPS_CONSUL environment variable by directly entering the values as a JSON string. Add this JSON string to the FLOGO_APP_PROPS_CONSUL engine variable on the Data Plane . 

## Entering the Consul Parameter Values as a JSON String 

To enter the Consul parameters as a JSON string, enter the parameters as key/value pairs using the comma delimiter. The following examples illustrate how to set the values as JSON strings. 
FLOGO_APP_PROPS_CONSUL={"server_address":"[http://127.0.0.1:8500|http://127.0.0.1:8500/]"} 
For a description of the parameters, see Consul Connection Parameters . 

For more information on how to encrypt a string, see Encrypting Password Values .
