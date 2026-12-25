# Filling and stoppering modules

The example line's modules, as a worked example of how a line's modules are specified, built from
common components and brought onto hardware. The specs are `cell/modules/filling.yaml`,
`stoppering.yaml`, `stoppering-2.yaml` and `capping.yaml`; the generated 4diac projects include
`cell/control/FillingModule` and `cell/control/StopperingModule`. Both run against the simulator
(`cell/sim/module_sim.py`) in `cell/tests/`. Each runs on its own Raspberry Pi 5 (the address is the
`pi` target's `host` in its spec), both wired: the filling module's axis, and since 11 Dec the
stoppering module's axis and servo arm.

Both began as ports of ESP32 stations (`arduino_cpp_examples/Physical-Stations`:
`FillingModule.cpp`, `StopperingModule.cpp`; a local reference copy, not in the repository). Since 8
Oct 2026 they are built from the components every module of the line is built from: a **linear
axis** (a stepper motor with a limit switch, moved to a position, with the same two skills in every
module) and one process component (the filling pump, the stoppering module's servo arm). The line
has these modules (since 11 Dec two stoppering modules instead of two filling modules; each Pi's
state is in the lab's network notes):

| Module | Components | State |
| --- | --- | --- |
| Loading | KUKA robot (KUKA1), gripper | run in Python: `cell/modules/python/loading.yaml`, served by modpy on the lab's server, its skills the robot's jobs; the robot driven over the C3 Bridge since 15 Dec and the gripper through its ESP32 since 16 Dec, both simulated without `--live` ([demo-modules.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/demo-modules.md)) |
| Filling | filling pump, linear axis (and a simulated scale) | generated, runs on FORTE on its Pi and with the simulator |
| Stoppering | servo arm, linear axis | generated, runs on FORTE on its Pi and with the simulator |
| Stoppering 2 | as Stoppering (`cell/modules/stoppering-2.yaml`) | generated (11 Dec), runs on FORTE on its Pi |
| Capping | cap crimper, linear axis | generated (3 Nov), runs on FORTE on its Pi and with the simulator; built as filling, the crimper simulated ([demo-modules.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/demo-modules.md)) |
| Inspection | side camera (USB) | generated (23 Dec), runs with the simulator; its Pi and camera are not set up yet. A camera service beside FORTE takes the image, simulates the verdict and sends the image to an image store over HTTP; `cell/modules/inspection.yaml` ([demo-modules.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/demo-modules.md)) |
| Unloading | KUKA robot (KUKA4), gripper | run in Python: as loading, `cell/modules/python/unloading.yaml` ([demo-modules.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/demo-modules.md)) |
| Rejecting | KUKA robot (KUKA5), gripper | run in Python (15 Dec): as loading, `cell/modules/python/rejecting.yaml`; takes a rejected vial off its shuttle into a bin; it offers `Rejecting`, which the agents look for when a vial did not pass ([demo-modules.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/demo-modules.md)) |

<figure markdown="span">
  [![The kinds of module side by side: filling, stoppering, capping, inspection and a robot](../figures/modules.svg)](../figures/modules.svg)
  <figcaption>The kinds of module on the line.</figcaption>
</figure>

The vials ride between them on the shuttles of the planar table (`planar-controller/`, Python over
OPC UA, not IEC 61499); the table and each shuttle have an AAS like a module's (`modreg profile
planar`, [locations-and-layout.md](locations-and-layout.md)).

We call them **modules** (not stations or units). Each module runs on its own Raspberry Pi (the robot
modules together on the lab's server) and is deployed on its own; it is orchestrated only through OPC UA methods and variables (MQTT may
come back later as an option). The structure of a generated module is in [work.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/work.md).

## What goes where

The ESP32 code has three layers. Only the bottom one is module-specific.

| ESP32 code | Becomes | Why |
| --- | --- | --- |
| `ESP32Module` (WiFi, MQTT, NTP, UUID, AAS registration from `data/config.yaml`), `PackMLStateMachine` (states, Occupy/Release, Halt, state publishing) | Nothing new: the generic module level (occupation, module state manager, skill state machine, OPC UA facade) | Same for every module; generated |
| The functions registered as MQTT actions (`runFillingCycle`, `attachNeedle`, `tareScale`, `runStopperingCycle`) and the homing in `initHardware` | Module level skills (composites) and module procedures | Sequences of motions |
| Each motion with its stop condition (`moveToBottom`, `moveDCDown`, `runServo`, ...), with its H-bridge direction bits, PWM duty, boost and brake pulses or servo angle | Skill primitives, each with the command table of its equipment (`EC_<Equipment>`) | One command on one equipment item until a sensor, a timer or a timeout |
| Pins | Equipment IO CFBs | They own the pins and write what their one holder sends; they know nothing about what the pins mean |

## Filling module (filling Pi)

<figure markdown="span">
  [![The filling module closed, and taken apart: case, stepper motor, home switch, carriage, ball screw, head, needle, Raspberry Pi 5, stepper driver, pump and scale](../figures/module-parts.svg)](../figures/module-parts.svg)
  <figcaption>The filling module and its parts. Outside as it is in the lab; inside, the parts are spread out to be seen, not at
  their real places.</figcaption>
</figure>

Since 8 Oct 2026 the module is built from the components every module of the line is built from
(a linear axis and one process component), no longer as the ESP32 station was: the needle is lifted
by a stepper motor with a limit switch, as on a 3D printer. It runs on a Raspberry Pi 5.
The axis is wired as below to a TB6600 driver, straight to the Pi's pins (21 Oct; a 3.3 V to 5 V level converter in between, as on 20 Oct, is not needed); its
limit switch is wired but not mounted yet. The travel is a placeholder until the axis is measured.

**The axis** is a RATTMMOTOR linear stage (300 mm stroke) with an SFU1605 ball screw (5 mm per turn)
and a 1.8° Nema 23 motor rated 3 A. **The stepper driver** is a TB6600, set to 4 microsteps (800
pulses per turn: SW1 on, SW2 and SW3 off) and 2.8 A (2.9 A peak: SW4 and SW5 off, SW6 on). That is
160 pulses per mm, so 12.5 mm/s at the Pi's 2 kHz. The RepRap Stepper Motor Driver v2.3 before it
never energised the motor. What the module's equipment item connects to the TB6600, straight from
the Pi's pins (the TB6600's optocoupler inputs take 3.3 V):

| TB6600 input | Equipment signal | Note |
| --- | --- | --- |
| PUL+ (PUL− on GND) | `Step` | one step per pulse: the Pi's PWM at 2 kHz while the axis moves |
| DIR+ (DIR− on GND) | `Down` | high is "forward"; which way that is depends on how the motor is connected |
| ENA+ (ENA− on GND) | `Enable` | ENA+ high switches the driver off: the motor is on while the line is low, so the Pi's line is set active low |

The home switch is an ordinary limit switch at the top, wired straight to the Pi: between GPIO23
(Pi pin 16) and GND, closing when pressed. The Pi's pull-up holds the line high otherwise, and the
line is set active low, so `AtHome` is true while the switch is pressed.

**Equipment IO** (each item is a component of the module, of a kind that other modules have too)

| Equipment (kind) | IO (Pi pin) | Commands |
| --- | --- | --- |
| `LinearAxis` (LinearAxis): stepper motor through the driver board above | out `Enable` (GPIO17, Pi pin 11, active low), `Down` (GPIO27, Pi pin 13), `Step` (PWM0 on GPIO18, Pi pin 12: 2 kHz, 50 % while it moves); in `AtHome` (GPIO23, Pi pin 16) | `Stop`: all off. `Up`, `Down`: enabled and stepping, with the direction. `MoveTo(position)`: see below |
| `Pump` (FillingPump) | none yet | `Run`: nothing to switch, so dispensing is a time |
| `Scale` (Scale) | none: the weight is simulated | simulated equipment with a value `Weight` |

**The axis knows its position without measuring it.** A stepper moves a known distance per step,
so the controller keeps the position itself: at the limit switch it is 0 (`Homed`), and while the
axis is stepping it changes at the axis' speed (12.5 mm/s here). The equipment block publishes
`ActualPosition`, `Homed` and `Moving`. Told to move to a position, it compares that with where it
is, drives up or down, stops after the time the distance takes and is there. A move that is cut
short leaves the position the elapsed time gives (to about a millimetre); driving the axis any
other way (homing that is cut short) leaves the position unknown until it has been at the switch
again. A blocked axis is noticed only when it is to find the switch: nothing measures a move.

**Skill primitives**

| Primitive | Equipment, command | Ends when | Timeout |
| --- | --- | --- | --- |
| `Home` | LinearAxis `Up` | `AtHome` | 60 s |
| `MoveAxis(Position = 0..60 mm)` | LinearAxis `MoveTo`; needs `Homed` | it is there | 30 s |
| `Dispensing(Volume, FlowRate = 1 mL/s)` | Pump `Run` | time: Volume / FlowRate | – |
| `Tare` | Scale | after 2 s | – |
| `Weigh` | Scale, publishes `Weight` | after 0.2 s | – |

**Module level skills and procedures**

`Filling` is the whole operation, a composite of the primitives above; `Dispensing` is one of its
steps, the pump's own skill. (Until 21 Dec 2026 the composite was called `Dispensing` and the pump's
skill `Dispense`; a module that has not had its program loaded since still answers to those names.)

| Skill | Sequence |
| --- | --- |
| `Filling(Volume = 1 mL, InsertPosition = 40 mm)` | Tare → MoveAxis(InsertPosition) → Dispensing(Volume) → Home → Weigh; when stopped: Home |
| Module procedure Resetting | Home → Tare |
| Module procedure Stopping | Home |

<figure markdown="span">
  [![The filling module in four steps: needle down, dose, needle up, weigh](../figures/steps-filling.svg)](../figures/steps-filling.svg)
  <figcaption>Filling, step by step: each step is one primitive.</figcaption>
</figure>

The needle goes back up by homing, after every operation: a position that is counted, not
measured, drifts a little with every move, and the switch takes that out again. Where `MoveAxis`
goes (the step `NeedleDown`) is Filling's `InsertPosition`; the flow rate of `Dispensing` is a constant
of the step that reconfiguration can change. The speed in the description (12.5 mm/s) follows from the screw, the
microsteps and the step rate; a move measured with a ruler confirms it. The
Filling capability's FillVolume is set by Filling's Volume. Gone with the DC motor: the skills
`MoveNeedleUp`, `MoveNeedleDown` and `AttachNeedle`, and the start boost and brake pulses. A plain
wait (`Dwell`) was removed on 8 Oct 2026: no skill used it.

## Stoppering module (stoppering Pi)

Built like the filling module since 8 Oct 2026: the head is brought down onto the vial by a linear
axis. Since 22 Dec 2026 a servo arm loads the stopper from the magazine and the axis itself presses
it in; there is no piston. Of the ESP32 station's drives (a piston on a DC motor, a servo arm, a
plunger) only the servo arm is left. Travel, positions and the servo's range are placeholders until
the station is measured. Stoppering 2 (`cell/modules/stoppering-2.yaml`) is the same station on its
own Pi, with the direction line of its axis not inverted.

**Equipment IO**

| Equipment (kind) | IO (Pi pin) | Commands |
| --- | --- | --- |
| `LinearAxis` (LinearAxis): stepper motor through a step and direction driver | as the filling module's axis: out `Enable` (GPIO17), `Down` (GPIO27), `Step` (PWM0, GPIO18); in `AtHome` (GPIO23) | `Stop`, `Up`, `Down`, `MoveTo(position)` |
| `Arm` (StopperArm): hobby servo | out `Angle` (PWM1, GPIO19, Pi pin 35; 50 Hz, 0 to 180 degrees) | `Detach`, `Turn(Angle)`, `Back` (0 degrees), `Load`: to 180 degrees for 2.5 s, then back to 0 |

**Skill primitives**

| Primitive | Equipment, command | Ends when | Timeout |
| --- | --- | --- | --- |
| `Home` | LinearAxis `Up` | `AtHome` | 60 s |
| `MoveAxis(Position = 0..60 mm)` | LinearAxis `MoveTo`; needs `Homed` | it is there | 30 s |
| `LoadStopper` | Arm `Load`; when stopped: `Back` | time: 5 s | – |
| `InsertStopper(Position = 50 mm)` | LinearAxis `MoveTo`, from the approach position (40 mm) | it is there | 30 s |
| `TurnArm(Angle, Settle = 1 s)` | Arm `Turn` | after `Settle` | 25 s |

`InsertStopper` is a move that presses: its force and precision are the stage's, and neither is
measured yet. `LoadStopper` is open loop, by time.

**Module level skills and procedures**

| Skill | Sequence |
| --- | --- |
| `Stoppering` | LoadStopper → MoveAxis(40 mm) → InsertStopper(50 mm) → Home; when stopped: Home |
| Module procedure Resetting | Home → TurnArm(0 degrees), the head up before the arm turns |
| Module procedure Stopping | Home |

<figure markdown="span">
  [![The stoppering module in four steps: load, approach, press, head up](../figures/steps-stoppering.svg)](../figures/steps-stoppering.svg)
  <figcaption>Stoppering, step by step: the arm brings the stopper, the axis presses it in.</figcaption>
</figure>

## IO on the Raspberry Pi

- **Digital in and out**: each IO point's block (`IO_DI`, `IO_DO` of ModLib) sets up its line from
  its address (`gpio[0:23:pull_up:active_low]`) with a `GPIOChip` inside it and reads or writes it
  with `IX`/`QX`. No separate line blocks since 21 Oct.
- **PWM** (motor speed, servo): FORTE 3.3 has none for Linux, so the runtime carries a small
  module for Linux sysfs PWM (`forte-runtime/forte-patches/0002-pwmsysfs-module.patch`): a config FB
  `PWMChip` per channel, which the IO point's block (`IO_AO`) holds with the standard `QW` output FB,
  set up from its address `pwm[...]` (duty 0..65535; the servo angle is converted by the generated
  IO block). It drives the Pi's two hardware channels
  (`dtoverlay=pwm-2chan`, PWM0 on GPIO18, PWM1 on GPIO19) and would drive a PCA9685 board through
  the kernel `pwm-pca9685` driver. Tested on the aarch64 binary under emulation and on the lab Pi.
- **Channel count** (one Pi per module): each module needs 1 PWM channel, for the step pulses of
  its linear axis (PWM0, one step per period, 50 % duty while it moves, 2 kHz), and a stoppering
  module a second one for its servo (PWM1, 50 Hz). A filling pump on a stepper would take the
  filling Pi's second hardware channel.
- **Step pulses by PWM**: a time-based position (the line's specs today) counts the time the PWM is
  on at the spec's speed. A step rate of 1 to 2 kHz and the 1 ms it takes to switch give a position to
  a few steps; how many millimetres that is depends on the driver's microstepping and the screw: on
  the filling axis 160 pulses per mm (4 microsteps, 5 mm screw), so a few hundredths of a millimetre.
- **Counted steps** (since 15 Dec, `forte-runtime/forte-patches/0010-pwmsysfs-step-budget-and-count.patch`):
  the `PWMChip` also sets up `<channel>/budget` (a `QW`: the steps of a run, after which the channel
  stops by itself) and `<channel>/steps` (an `IW`: the steps sent, modulo 65536). A spec's
  `position.steps_per_unit` (with a `steps` input and a `budget` output) makes modgen keep the
  position in steps: a move gives the channel its steps and ends when they are counted. The steps
  per mm are measured with `deploy/jog.py`.
- **Analog inputs**: none needed by these two modules (the weight is simulated). Later: an ADC
  with a Linux IIO driver (ADS1115, MCP3008) read by the same kind of module (`IW`).
- **Wiring**: the end switches are wired as on the ESP32
  (to GND, internal pull-up, pressed = TRUE; `bias: pull_up` in the spec). The pin of every IO
  point is in the module spec, next to the ESP32 pin it replaces.

## Interface to the orchestrator

Decided: OPC UA methods and variables, as the generated modules have them (Occupy/Release,
module Reset/Start/Stop/Abort/Clear, skill Start/Stop/Abort/Reset with parameters, State and
ErrorID variables). The ESP32s' MQTT topics (`NN/Nybrovej/InnoLab/<Module>/CMD/<Action>` with
a JSON `Uuid`, answers on `/DATA/...`) are not carried over; an MQTT facade may be added later
as an option, since FORTE has MQTT. Both orchestrators of the demo use these calls
([framework-plan.md](https://github.com/AAU-AASPIRE/aaspire-internal/blob/main/docs/framework-plan.md), section 1): straight over OPC UA, or through the AAS
server, where the DMP turns an invoked Operation into the method call.
