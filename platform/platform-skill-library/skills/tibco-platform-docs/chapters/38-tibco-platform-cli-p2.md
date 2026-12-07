# TIBCO Platform CLI (Part 2)

## Base Commands

## tibcop 

Usage 
tibcop [COMMAND] 
Topics 

- plugins : Manage plugins of the TIBCO Platform CLI 

- thub : TIBCO Platform Commands for the TIBCO Developer Hub 

- tplatform : Commands for the TIBCO Platform 

Commands 

Command Description 

add-profile Add profiles to your configuration 

ap Add profiles to your configuration 

autocomplete Display autocomplete installation instructions. 

clean-all Remove all profiles, configurations, CLI plugins and cache data 

di Display installation details 

display-installation Display installation details 

help Display help for tibcop. 

init Initialize the CLI and create your default profile 

initialize Initialize the CLI and create your default profile 

list-profiles List all configured profiles 

login Relogin for a profile 

lp List all configured profiles 

plugins List installed plugins. 

refresh-token Refresh token for a profile 

remove-profile Remove profiles from the configuration 

rp Remove profiles from the configuration 

rt Refresh token for a profile 

sp Change the default profile 

switch-profile Change the default profile 

## tibcop initialize 

Initialize the CLI and create your default profile. 

Usage 
tibcop initialize [--no-warnings] [--config <value>] (--token <value> -c <value>) [-s <value>] 
Flags 

Flag Description 

-c, --cpurl=<value> Controle plane URL: https://<SUBSCRIPTION>.<REGION>.my.tibco.com 

-s, --software-statement=<value> <Software statement> 

--config=<value> Path to the local config file 

--no-warnings Disable warnings from command output 

--token=<value> OAuth token to interact with the TIBCO Platform 

Alias 
tibcop init 
Examples 
tibcop init tibcop init --cpurl https://<SUBSCRIPTION>.<REGION>.my.tibco.com tibcop init --cpurl https://<SUBSCRIPTION>.<REGION>.my.tibco.com --software-statement <software_statement> 

## tibcop login 

Relogin for a profile 

Usage 
tibcop login [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] 
Flags 

Flag Description 

--config=<value> Path to the local config file 

--cpurl=<value> TIBCO Control Plane URL 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

Examples 
tibcop login --profile "Existing profile name" 

## tibcop refresh-token 

Refresh token for a profile 

## Usage 
tibcop refresh-token [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [-d] 
Flags 

Flag Description 

--debug Enable debug logging 

--config=<value> Path to the local config file 

--cpurl=<value> TIBCO Control Plane URL 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

Alias 
tibcop rt 
Examples 
tibcop refresh-token tibcop refresh-token --profile <Profile Name> 

## tibcop remove-profile 

Remove profiles from the configuration. 

Usage 
tibcop remove-profile [NAME] 
Arguments 

Argument Description 

NAME Profile Name 

Aliases 
tibcop rp 
Examples 
tibcop remove-profile --profile=<value> 

## tibcop list-profiles 

List all configured profiles. 

Usage 
tibcop list-profiles [--json] [--no-warnings] [--config <value>] [-d] [--only-list-control-planes] 
Flags 

Flag Description 

--json Format output as json. 

--config=<value> Path to the local config file 

--only-list-control-planes List only control planes without dataplanes 

Aliases 
tibcop lp 
Examples 
tibcop list-profiles tibcop list-profiles --json 

## tibcop switch-profile 

Change the default profile 

Usage 
tibcop switch-profile [NAME] 
Arguments 

Argument Description 

NAME Profile Name 

Aliases 
tibcop sp 
Examples 
tibcop switch-profile "Profile Name" 

## tibcop update-profile 

Update profile in the configuration. 

Usage 
tibcop update-profile [--no-warnings] [--config <value>] [-c <value>] [-d] [-n <value>] [--default-dataplane <value>] [--dataplanes <value>] 
Flags 

Flag Description 

-c, --profile=<value> Profile Name 

-n, --name=<value> Updated Profile Name 

--config=<value> Path to the local config file 

--dataplanes=<value> Updated Dataplane Names (comma separated) 

--default-dataplane=<value> Updated Default Dataplane Name 

ALIASES 
tibcop rp 
EXAMPLES 
tibcop update-profile <OPTIONS> --profile=<value> 

## tibcop display-installation 

Display installation details 

Usage 
tibcop display-installation [--json] [--no-warnings] [--config <value>] 
Flags 

Flag Description 

--config=<value> Path to the local config file 

--no-warnings Disable warnings from command output 

Aliases 
tibcop di 
Examples 
tibcop display-installation tibcop display-installation --json 

## tibcop clean-all 

Remove all profiles, configurations, CLI plugins and cache data. 

Usage 
tibcop clean-all [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [-c] 
Flags 

Flag Description 

-c, --confirm Confirm that you want to remove all of your profiles, plugins and cache data 

--config=<value> Path to the local config file 

--cpurl=<value> 
TIBCO Control Plane URL 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> 
OAuth token to interact with the TIBCO Platform 

## tibcop autocomplete 

Display autocomplete installation instructions. 

Usage 
tibcop autocomplete [SHELL] [-r] 
Arguments 
SHELL (zsh|bash|powershell) Shell type 
Flags 

Flag Description 

-r, --refresh-cache Refresh cache (ignores displaying instructions) 

Examples 
tibcop autocomplete tibcop autocomplete bash tibcop autocomplete zsh tibcop autocomplete powershell tibcop autocomplete --refresh-cache 

## tibcop plugins 

List installed plugins. 

Usage 
tibcop plugins [--json] [--core] 
Flags 

Flag Description 

--core Show core plugins. 

Examples 
tibcop plugins 
Commands 

Commands Description 

plugins:inspect Displays installation properties of a plugin. 

plugins:install Installs a plugin into tibcop. 

plugins:link Links a plugin into the CLI for development. 

plugins:reset Remove all user-installed and linked plugins. 

plugins:uninstall Removes a plugin from the CLI. 

plugins:update Update installed plugins.
