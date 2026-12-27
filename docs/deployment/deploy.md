# Deployment

<span class="pillar deployment">Deployment</span> A line needs two kinds of deployment: the server stack
that holds the AASs and the services around them, started on one computer with Docker Compose, and each
module's device, turned into an IEC 61499 module that runs FORTE. Repository
[deploy](https://github.com/AAU-AASPIRE/deploy), with the device installer in
[forte-runtime](https://github.com/AAU-AASPIRE/forte-runtime).

<figure markdown="span">
  [![The server stack's containers on the left with the processes beside it; an edge device with its
  FORTE container, ports and file server on the right, reached from a workstation over SSH](../figures/deploy.png)](../figures/deploy.png)
  <figcaption>The stack runs the AAS server, the DMP, the time series, the brokers and the web UI; a
  device runs FORTE in a container and serves its module's AASX file; the registration service finds it.</figcaption>
</figure>

<figure markdown="span">
  [![The server, a browser, the switch, four modules, the planar table and a robot, joined by cables](../figures/network.svg)](../figures/network.svg)
  <figcaption>Where everything runs in the lab: one server, one switch, a small computer in every module.</figcaption>
</figure>

## The server stack

| Container | Port | Does |
| --- | --- | --- |
| MongoDB | | Where BaSyx keeps the shells and submodels, in a volume, so they outlast a restart |
| AAS environment (BaSyx) | 8081 | The shells and submodels |
| AAS and submodel registries, discovery (BaSyx) | | Where each AAS and submodel is |
| web UI | 3000 | The [apps](../interfaces/web-ui.md) |
| DMP | 8085 | AAS Operations to OPC UA, values to the time series ([DMP](../integration/dmp.md)) |
| InfluxDB | 8086 | The time series; its data kept in a volume |
| State store (from `state-store`) | 7878 | A line's current symbolic state (Oxigraph, SPARQL), its vocabulary loaded at each start |
| Mosquitto | 1883, 9001 | The AAS server's events (a shell or submodel created, changed, deleted) and the planar table's state; 9001 over WebSockets, for the web UI |
| The skill service | 8090 | Registration and capability matching (`modreg serve`) |
| The simulation service | 8097 | Runs the web UI's [simulated lines](../interfaces/web-ui.md#the-line-simulated) on the agents' own code (`python -m aaspire_mas.simulation`); apart from the line |
| The scheduler's simulation service (with `--scheduler`) | 8099 | Runs the same simulated lines under the lab's own scheduler and behaviour trees (`python -m modsim` in aaspire-tools): bt-controller itself in simulated time; reads the lab's AASs and changes nothing. Its image is built on bt-controller's (`docker build -t bt-controller:main bt-controller`) |
| The registration (on the lab's server only, `aas/server.yaml`) | | Finds the modules on the network, takes their places from the switch ports and keeps their AASs in step (`register.py`) |
| Zenoh router, Zenoh for the browser | 7447, 10000 | The [agents](../execution/agents.md) in other processes; the web UI reads their keys over WebSockets |
| The agents (with `--agents`) | 8095 | The agents in a container of their own; orders over HTTP; each module's stock from `aas/stock.yaml` |
| The order manager (with `--orders`) | 8098 | Plans the web UI's orders and runs them on bt-controller (`modorder` in aaspire-tools) |
| The gateway (with `--agents` or `--orders`) | 8096 | The line's state, its unit mode and its commands, and the modules' stock refilled, for the web UI's line controls ([line agents](../execution/agents.md#the-lines-state-and-its-modes)). With `--orders` alone the [behaviour tree](../execution/agents.md#under-the-behaviour-tree) is in charge at the first start |

From the workspace folder:

```powershell
python deploy/aas.py up                 # writes the secrets to deploy/aas/.env if there are none, starts it all
python deploy/aas.py status             # the containers, and what the DMP made of the mappings
python deploy/aas.py rows <Module>AAS   # a module's latest values
python deploy/aas.py logs dmp
python deploy/aas.py down
```

The registration service and the agents may also run as processes beside the stack (`python -m modreg serve
--ontology ontologies/ARSO --basyx http://localhost:8081 --discover`, `python -m aaspire_mas --aas
http://localhost:8081 --mqtt localhost:1883`). On the lab's own server one script pulls the repositories,
builds, starts and checks every part (`deploy/lab_server.py deploy`; with `--agents` also the agents and the
gateway, which bring every module they find to Execute: a Reset homes its axes, so only with the go of whoever
is at the line). Its commands that change something (`deploy`, `pull`, `down`) run only on the lab's server
itself, unless `--here` is given: a pull resets each repository to what is pushed, and stops before it touches
anything when one has changed files or commits that are not pushed. The secrets are in `deploy/aas/.env`;
never commit them.

## An edge device as a module

Any 64-bit Linux device with GPIO can become an IEC 61499 module; the installer is made and tested for
a Raspberry Pi 4 or 5. Run one command on the device, as a user with sudo:

```bash
curl -fsSL https://raw.githubusercontent.com/AAU-AASPIRE/forte-runtime/main/install.sh | bash
```

It installs Docker if it is missing, starts FORTE (with every module's block types) in a container that
comes back after a reboot, gives it the GPIO lines and the hardware PWM channels (reboot once for
them), and keeps the clock across restarts (`fake-hwclock`, for devices without a battery-backed
clock). Running it again updates FORTE and keeps the program.

| On the device | |
| --- | --- |
| `~/forte` | The container (`docker compose ps`, `logs -f`): host network, the GPIO chip, the PWM channels |
| `~/forte/boot/forte.fboot` | The module's program, loaded at every start |
| port 61499 | FORTE's management protocol: no login, keep it on a trusted network |
| port 4840 | The module's OPC UA server, announced by mDNS |
| port 8088 | `<Module>.aasx`: the module's AASs with their pictures and CAD, for discovery |

From a workstation, over SSH (the device's address and login come from the module spec's `pi` target,
or `--host` and `--user`):

```powershell
python deploy/pi.py install --spec <module-spec.yaml> --forte forte-runtime/bin/forte-aarch64
python deploy/pi.py module --spec <module-spec.yaml>    # the program as the boot file, FORTE restarted
python deploy/pi.py status --spec <module-spec.yaml>
python deploy/pi.py log --spec <module-spec.yaml>
```

On a Raspberry Pi 5 the PWM channels are numbered differently (GPIO18 is channel 2); set `board: pi5`
in the spec's target. Step by step: [deploy a module to an edge device](../how-to/raspberry-pi.md).

## A module's service and its place

Each module's device also runs a small HTTP service of its own on port 8000 (`deploy/module_service`,
`pi.py service`): `GET /` (which module, the device's MAC), `/aas` (its AASX file), `/position` (where
it stands, also `PUT`) and `/health` (its containers, its program, the module's state, the device). The
registration (`deploy/register.py`) finds the services, reads from the network switch which port each device
is plugged into, and writes the place that port stands for (`deploy/places.yaml`) to the module and to its
AAS, as its base frame relative to the planar table. So a module moved to another port is placed again by
itself, and the web UI shows each module's place and health from its service.

## The inspection module's camera

The inspection module has a Pi of its own like the others, but is run in Python instead of FORTE (`pi.py modpy`, next section): one
container serves it over OPC UA and drives its camera. It takes the image and gives the verdict, simulated in the lab. The images go over HTTP
to the image store in the lab's stack (SeaweedFS, an S3 store: `image-store` in `deploy/aas/compose.yaml`), never through OPC UA. If the store does not
answer, the line goes on and the images are sent later. Anyone in the lab network opens an image by its address, which the
vial's own AAS holds; only the camera's key can write. The images of vials that passed are deleted after two days; those of vials that did not pass stay.
The batch record that the agents write as an order ends (`--records`) has the images themselves in its AASX file.

## Modules run in Python: the robots and the camera

A module whose skills are a device's own programs, such as a robot's jobs, runs in Python instead of FORTE
([modpy](https://github.com/AAU-AASPIRE/aaspire-tools)), with the same OPC UA interface. The lab's three
KUKA robot modules (Loading, Unloading, Rejecting) run in one container on the lab's server
(`deploy/modpy/robots.compose.yaml`): one OPC UA server on port 4840, the three AASX files on 8088, and the module
service for the three on 8000, each module at `/modules/<Module>/`. A robot module stands where its robot is
bolted, whatever port its host is on: its place is fixed in `places.yaml` (`fixed`).
