<img src=".github/icon.png" alt="" width="96" align="right">

# AASPIRE

**AAS-based Planning, Integration, Reconfiguration and Execution**: plug and produce with the Asset
Administration Shell, for modular production lines whose modules run IEC 61499. Built at the AAU
Smart Production Lab in the AP2030 project.

A module describes itself in its AAS: its skills, the capabilities they realize, its interfaces and
where it stands. From those AASs the line plans new skills, creates them online in the running
IEC 61499 program, connects the modules to the AAS server, and orchestrates production, centrally or
with agents that bid for the steps.

**Documentation:** <https://aaspire.readthedocs.io> (built from `docs/` in this repository).

![AASPIRE: the web UI's apps on top, the AAS server in the middle with planning, integration,
reconfiguration and execution around it, the aseptic line below](docs/figures/framework.png)

## The repositories

![The repositories of AAU-AASPIRE by pillar, and where each came from](docs/figures/repository-map.png)

| Pillar | Repository | What it is |
| --- | --- | --- |
| AAS | [ontologies](https://github.com/AAU-AASPIRE/ontologies) | ARSO, APSO, AProSO and PPRL: the resource, product, process and link ontologies, with the capability and skill vocabulary |
| AAS | [aas-model](https://github.com/AAU-AASPIRE/aas-model) | The lab's AAS model: the types, templates and instances of the product, process and resource AASs |
| All | [aaspire-tools](https://github.com/AAU-AASPIRE/aaspire-tools) | The tools, one package each: modplan plans new skills from a module's Capability Description (planning); modreg builds, checks, derives and publishes the AASs and is the registration and skill service, modlink runs a module's skills over OPC UA from its AAS (integration); ModLib is the IEC 61499 library for skill-based modules, modgen generates a module's program, modsync keeps a running program in step with its AAS (reconfiguration); modpy runs a module in Python for devices FORTE does not reach (execution) |
| AAS | [mqtt_schemas](https://github.com/AAU-AASPIRE/mqtt_schemas), [submodel-templates](https://github.com/AAU-AASPIRE/submodel-templates) | aas-model's submodules: the MQTT message schemas, and IDTA's submodel templates with our fixes |
| Integration | [aas-camel-dmp](https://github.com/AAU-AASPIRE/aas-camel-dmp) | The data-mapping processor: the AASs' Operations call the modules, their values fill the time series and the state store |
| Integration | [state-store](https://github.com/AAU-AASPIRE/state-store) | The state store: a line's current symbolic state (Oxigraph, SPARQL), with the lab vocabulary |
| Reconfiguration | [iec61499-mgmt-py](https://github.com/AAU-AASPIRE/iec61499-mgmt-py) | A Python client for the management protocol of Eclipse 4diac FORTE |
| Reconfiguration | [forte-runtime](https://github.com/AAU-AASPIRE/forte-runtime) | FORTE with ModLib built in, for the PC and the Raspberry Pi; our patches; the Pi installer |
| Execution | [aaspire-mas](https://github.com/AAU-AASPIRE/aaspire-mas) | The multi-agent orchestrator and its runtime: order, product and resource agents bidding (VDI/VDE 2193), in-process or over Zenoh |
| Planning | [pddl-planner](https://github.com/AAU-AASPIRE/pddl-planner), [unified-planning](https://github.com/AAU-AASPIRE/unified-planning) | The production planner (PDDL 2.1 with ENHSP; the older FOND pipeline beside it) on a fork of Unified Planning: the process AAS with its process graph |
| Execution | [bt-controller](https://github.com/AAU-AASPIRE/bt-controller) | The behaviour-tree controller: runs a process's tree, calls the skills through the AAS, checks conditions and applies effects in the state store |
| Execution | [station-simulator](https://github.com/AAU-AASPIRE/station-simulator) | Simulated PackML stations (MQTT, OPC UA) as their AASs describe them |
| Execution | [planar-controller](https://github.com/AAU-AASPIRE/planar-controller) | The planar table's controller: its shuttles as OPC UA modules, multi-shuttle planning |
| Interfaces | [basyx-aas-web-ui](https://github.com/AAU-AASPIRE/basyx-aas-web-ui) (a fork of BaSyx's) | The BaSyx web UI with the skill editor, matching and planning, the Configurator, and Production: the line live on its table, the modules' health |
| Interfaces | [iec61499-opcua-hmi](https://github.com/AAU-AASPIRE/iec61499-opcua-hmi) (from the lab's) | The modules' HMI in Python (FastAPI, OPC UA): PackML state, skills, parameters and results, operated through methods; its module simulator |
| Deployment | [deploy](https://github.com/AAU-AASPIRE/deploy) | The lab stack (BaSyx, MongoDB, the DMP, InfluxDB, the services and the agents), the Pi tooling, each module's service and its registration from the switch, the robot modules on the server, the bench tools |
| Lines | [aseptic-line](https://github.com/AAU-AASPIRE/aseptic-line) | The lab's aseptic filling line: module specs, generated programs, example AASs, evaluation |

## Working on all of them

The repositories are cloned side by side into one folder, and the Python parts installed editable,
so a change can span several repositories without submodules:

```powershell
mkdir AAU-AASPIRE; cd AAU-AASPIRE
git clone https://github.com/AAU-AASPIRE/aaspire.git
.\aaspire\workspace\clone.ps1 -Install          # every other repository beside it, the Python parts installed
```

(`workspace/clone.sh --install` on Linux and macOS.) It needs Python 3.11 or newer, and installs the packages the parts
and their tests need from PyPI as well (`workspace/dependencies.py` lists them). Each repository finds the others beside it:
the tools find the ontologies in `../ontologies`, modgen the line's specs in `../aseptic-line/cell`,
the Pi tooling FORTE in `../forte-runtime`.

## This site

```powershell
python -m pip install -r docs/requirements.txt
python -m mkdocs serve           # http://127.0.0.1:8000, rebuilt on every save
python -m mkdocs build --strict  # into site/ (not committed)
```

Read the Docs builds it on every push (`.readthedocs.yaml`). How the pages and figures are made:
[docs/how-to/this-site.md](docs/how-to/this-site.md).

## Licence

MIT, as every AASPIRE repository. Eclipse 4diac FORTE, Eclipse BaSyx and the other components it
builds on keep their own licences.
