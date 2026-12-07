# TIBCO Platform CLI (Part 1)

## TIBCO Platform CLI

TIBCO Platform CLI is a command-line tool to interact with TIBCO Control Plane from command-line. You can manage data planes and capabilities from CLI. It allows the execution of commands through a terminal using interactive command-line prompts or a script. 

## Benefits of TIBCO Platform CLI 

- You can interact with the TIBCO Control Plane and data planes from a terminal. 

- You can record the commands in a script. Then you can run repeatable tasks by running a script. 

- The CLI for the TIBCO Platform enables you to create platform environments (Data plane, Capabilities, and Apps) automatically in a scripted and repeatable way. 

- You can quickly regenerate TIBCO Control Plane environments if they are destroyed. 

Subtopics


## Installing Platform CLI

You can download the Platform CLI installer file from the Downloads page in TIBCO Control Plane . 

You can install the Platform CLI on the following Operating Systems: 

- MacOS (ARM64 and AMD64) 

- Windows (AMD64) 

- Linux (AMD64) 

Prerequisites 

- See Platform CLI Compatibility Matrix . 

- You must have libsecret installed for Linux based machines. If not, use below commands: 

- Debian or Ubuntu: sudo apt-get install libsecret-1-dev 

- Red Hat-based: sudo yum install libsecret-devel 

- Arch Linux: sudo pacman -S libsecret{} 

Note: You do not need above if you are not using profiles feature and just going to set the token as a environment variable or pass it by using flag. 

## Procedure 

- Sign in to TIBCO Control Plane . 

- On the Downloads page, click Get for the Platform CLI. 

- Click Go to Download . 

- Select version. 

- Select the operating system. 

- Agree to the terms and conditions. 

- Click Individual file Download . 

- Download the binary file for your operating system, for example: tibco-platform-cli_1.5.0-win-amd64.zip. Extract the zip file . 

- Add the path to binary to environment variable Path. 

## Verify installation 

Run the following command in your terminal. 
tibcop --version 

## Proxy 

In case your machine is behind proxy. Set proxy in environment variables. 
export https_proxy="https://PROXY_SERVER:PORT"
export http_proxy="http://PROXY_SERVER:PORT" 
Known Issue 

- If you see the following warning, click Run anyway. 

- If TIBCO Control Plane is configured with self-signed certificate. TIBCO Platform CLI fails to connect to TIBCO Control Plane . 

As a workaround, set the environment variable NODE_TLS_REJECT_UNAUTHORIZED='0'. 
export NODE_TLS_REJECT_UNAUTHORIZED='0' 

Subtopics


## Platform CLI Compatibility Matrix

Refer the following table for TIBCO Control Plane and Platform CLI compatibility matrix. 

Platform CLI version 

Released with TIBCO Control Plane version 

Platform Plugin 

TIBCO Developer Hub Plugin 

BW 6 (Containers) Plugin 

TIBCO Flogo Plugin 

BW 5 (Containers) Plugin 

1.22.0 1.22.0 Yes Yes Yes Yes Yes 

1.21.0 1.21.0 Yes Yes Yes Yes Yes 

1.20.0 

1.20.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.19.0 

1.19.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.9.0 

1.18.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.8.0 

1.17.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.7.0 

1.16.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.6.0 

1.15.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.5.0 

1.14.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.4.0 

1.13.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.3.0 

1.12.0 

Yes 

Yes 

Yes 

Yes 

Yes 

1.2.0 

1.11.0 

Yes 

Yes 

Yes 

Yes 

No


## TIBCO Platform CLI Concepts

The following section explains some of TIBCO Platform CLI Concepts. 

## Profiles 

The TIBCO Platform CLI can be used to communicate to multiple Control Planes, which represent instances of the TIBCO Platform. Every instance of a TIBCO Platform is represented by a profile. These profiles are stored locally on disk. Every profile has a number of data planes, there is a default profile for the CLI and a default data plane for a profile. The following image represents these various profiles: 

The CLI can also be run from pipelines for example to manage multiple TIBCO Platform instances: 

## OCLIF Framework 

OCLIF framework is an open source framework to build command line tools. Platform CLI is based on the OCLIF framework. For more information see: https://oclif.io/ 

## Platform CLI Architecture 

Platform CLI has a plugin-based architecture, that can be extended by creating plugins. 

## Topics 

Every plugin corresponds to one topic, all commands for a topic are provided by this plugin. Every topic represents a logical grouping of commands, for example, all the commands for the TIBCO Platform are bundled in the tplatform topic. There are also top level commands that don’t have a topic related to it. 

## Interactive Mode 

When you start the CLI without any arguments you run CLI in the interactive mode. The interactive mode will guide you the commands that you can use to interact with TIBCO Control Plane and data planes. The interactive mode allows you to search for commands and scroll through them one by one. You can also browse the individual topics. After you have chosen a command it will interactively ask you for inputs for that command. After running it, it will provide you with a replay command. You can rerun your last command quickly and you can also see the history of all the commands run in the past. 

## Recorder 

In the interactive mode you have the option to switch on the recorder, this allows you to record the commands you have executed in a script file. In this way you can create scripts for the TIBCO Platform quickly. 

## JSON Output mode 

Every command that returns data will have a JSON output mode; this means that the data is printed in the terminal in JSON format. This is useful because in this way the output of commands can be injected into variables in scripts. This means that you can use those values in scripts later on. 

## Validation 

With the TIBCO Platform CLI you can validate certain states on the TIBCO platform, meaning that you can test if the actions you have done in your scripts have been successful. So if something is not done you can have the script fail. And you can be sure that after your script has run the required state of the platform is changed. Validation is also useful in script to implement a waiting for pattern, where you give the platform some time to get into a specific state, and after that your script can continue with the following steps. 

## Autocomplete 

Autocomplete enables you to type part of commands, options, or flags and TIBCO Platform CLI will automatically complete those commands or provide suggestions to complete those. To view the suggestion list, press the Tab key. Autocomplete can be enabled by executing the specific shell-dependent command.


## Command Format

TIBCO Platform CLI command must have following format: 
tibcop <topic>:<command> [flags] <args> 
For example: 
tibcop tplatform:list-dataplanes tibcop thub:list-entities 
Commands that interact with the same resources are grouped together under a group name. Such groups are called topics. 

For example, tplatform is a topic that manages all operations for TIBCO Control Plane, data planes, capabilities, and apps. 
USAGE
$ tibcop tplatform:COMMAND

COMMANDS
tplatform:cicr Create ingress resource inside a dataplane
tplatform:create-ingress-resource-instance Create ingress resource inside a dataplane
tplatform:create-storage-resource-instance Create storage resource inside a dataplane
tplatform:csr Create storage resource inside a dataplane
tplatform:delete-capability-instance Delete a capability instance from a dataplane
tplatform:delete-resource-instance Delete a resource instance from CP
tplatform:ldp List the available data planes.
tplatform:list-apps List apps on a control plane
tplatform:list-capabilities List capabalities on a control plane
tplatform:list-capability-instances List capabalities instances in a dataplane
tplatform:list-dataplanes List the available data planes.
tplatform:list-resource-instances List details of the resources in dataplane
tplatform:list-resources List all resources from Control Plane
tplatform:register-control-tower-dataplane Command to register a control tower dataplane
tplatform:register-k8s-dataplane Command to register a k8s dataplane
tplatform:unregister-dataplane Unregister a dataplane from CP
tplatform:validate Validates the existence/non-existence of a object. 
For example, thub is topic for managing all commands for TIBCO Developer Hub 
USAGE
$ tibcop thub:COMMAND

COMMANDS
thub:le List all entities from a developer hub
thub:list-entities List all entities from a developer hub
thub:rt Run a templane in TIBCO Developer Hub
thub:run-template Run a templane in TIBCO Developer Hub
thub:validate Validates the existence/non-existence of an entity. 

## TIBCO Platform CLI Help 

To learn more about any command usage, use the –help flag with the command. 

Example: 
tibcop initialize --help 

## Flags 

For flags, use -- before flag. 

For example: 
tibcop tplatform:list-dataplanes --cpurl "https://tibcohub.us-west.cp-platform-my.tcie.pro"


## Using Interactive Mode

You can use CLI interactive mode to guide you through the command usage. By default, interactive mode is enabled. 

In interactive mode, you can scroll through the list of commands using arrow key or TAB key. To run the command, press the ENTER key. 
Interactive mode
tibcop
# |-------------------------------------------------------|
# | Welcome to the TIBCO Platform CLI - (0.9.0) |
# | Compatible with TIBCO Control Plane version: 1.6.0 |
# |-------------------------------------------------------|
(1): [add-profile] Add profiles to your configuration
(2): [display-installation] Display installation details
(3): [initialize] Initialize the CLI and create your default profile
(4): [list-profiles] List all configured profiles
(5): [remove-profile] Remove profiles from the configuration
(6): [switch-profile] Change the default profile
(7): [tplatform:create-ingress-resource-instance] Create ingress resource inside a dataplane 
(8): [tplatform:create-storage-resource-instance] Create storage resource inside a dataplane
(9): [tplatform:delete-capability-instance] Delete a capability instance from a dataplane
(10): [tplatform:delete-resource-instance] Delete a resource instance from CP
(11): [tplatform:list-apps] List apps on a control plane
(12): [tplatform:list-capabilities] List capabalities on a control plane
(13): [tplatform:list-capability-instances] List capabalities instances in a dataplane
(14): [tplatform:list-dataplanes] List the available data planes.
(15): [tplatform:list-resource-instances] List details of the resources in dataplane
(16): [tplatform:list-resources] List all resources from Control Plane
(17): [tplatform:register-control-tower-dataplane] Command to register a control tower dataplane
(18): [tplatform:register-k8s-dataplane] Command to register a k8s dataplane
(19): [tplatform:unregister-dataplane] Unregister a dataplane from CP
(20): [tplatform:validate] Validates the existence/non-existence of a object.
(21): [thub:list-entities] List all entities from a developer hub 
(22): [thub:run-template] Run a templane in TIBCO Developer Hub
(23): [thub:validate] Validates the existence/non-existence of an entity.
(24): [help] Display help for a command.
quit
start-recording
show-history
browse-topics
repeat-last-task-interactively
repeat-last-task 
In interactive mode, if you press Up arrow key one or more times, you will get the following options. 

Command Description 

repeat-last-task To run the last command again with the same command parameters specified earlier. 

repeat-last-task-interactively To run the last command again and specify command parameters when running command. 

browse-topics This command lists the different topics. If you press Enter to select topic, you will get list of commands available for that topic. 

show-history This command displays the history of all previous commands run.


## Using Profiles

Profile is a set of configurations grouped together. A profile connects to one Control Plane and has zero or more data planes. There is always default profile and there can be default data plane within profile. You can configure one or more profiles and switch between profiles as per needs. 

## Initializing Profiles 

You must initialize profile to authenticate and connect with TIBCO Control Plane . Use the following command to initialize profile: 
tibcop initialize 
You will be prompted to specify Control Plane URL. After Control Plane URL is specified, you will be redirected to Control Plane UI in the browser. You must sign in to TIBCO Control Plane and authorize TIBCO Platform CLI. After you have authorized CLI, you can close browser and return to CLI. After the profile is initialized, you can run the Platform CLI commands. You don't need to authenticate each time you run a command. 

## Adding Profiles 

You can add multiple profiles for different Control Plane instances using the following command. 
tibcop add-profile 

## Using Profile in Interactive Mode 

After running the following command, all subsequent commands in interactive mode will run with profile as specified profile. 
tibcop --profile <profilename> 

## Switching Profiles 

You can change the default profile by using the following command: 
tibcop switch-profile 

## Removing Profiles 

You can remove the existing profile by using the following command: 
tibcop remove-profile 

## Authentication by Using OAuth Token 

Instead of using profiles, you can run commands and authenticate by using OAuth token. You need to specify --token parameter when running commands. You must generate the OAuth token from TIBCO Control Plane UI. 
tibcop tplatform:list-capabilities --cpurl "https://tibcohub.us-west.cp-platform-my.tcie.pro/" --token=<OAuth token> 

## Troubleshooting 

In case you get any of the following errors while running command tibcop initialize : 

Solution 

- Navigate to the path Apple menu > System Preferences > Security & Privacy > General . 

- Click the Allow anyway button.


## TIBCO Platform CLI Reference

The following section lists the different commands available in TIBCO Platform CLI. 

Subtopics
