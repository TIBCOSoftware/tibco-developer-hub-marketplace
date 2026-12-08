# ${{ values.name }}

${{ values.description }}

{% if values.folder %}This folder was added{% else %}This repository was created{% endif %} by the TIBCO Developer Hub
template **${{ values.templateTitle }}**. It contains scripts that generate a Flogo app and a BusinessWorks 6 (BW6)
app for the API `${{ values.api }}`:

`${{ values.flow }}`

## Quick start

```bash
./run-bridge.sh                 # design and build the Flogo app and the BW6 app
./run-bridge.sh --test-local    # ... and test the bridge on this machine
./run-bridge.sh --deploy        # ... and deploy the bridge to the TIBCO Platform
./run-bridge.sh --undeploy      # delete the apps from the TIBCO Platform
./run-bridge.sh --help          # all options
```

`run-bridge.sh` reads its settings from `bridge.conf`. See [docs/index.md](docs/index.md) for the prerequisites and
all the details, and [bridge-scripts/README.md](bridge-scripts/README.md) for the scripts.
