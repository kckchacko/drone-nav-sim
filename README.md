# drone-nav-sim

A simulated drone that flies from point A to point B through a GPS-denied parking garage, using a depth camera and an IMU. Navigation is split into four blocks. Each has a classical and a learned version behind the same contract, so either one can be chosen at launch and scored on the same harness.

**Status:** P0, repo skeleton. The ROS 2 packages are empty stubs: they build, but contain no nodes yet.

## Stack

PX4 SITL, Gazebo Harmonic and ROS 2 Jazzy on Ubuntu 24.04, flying the stock `gz_x500_depth` model.

## Getting started

Everything runs in one Docker container, on Linux or WSL2. [docker/README.md](docker/README.md) covers installing Docker and turning on the GPU. After that:

```bash
docker compose up -d --build
```

```bash
docker compose exec dev docker/check.sh
```

The second command runs the same lint, tests and workspace build as CI.

## Layout

| Path | Contents | Owner |
| --- | --- | --- |
| `contracts/` | Block contracts: topics, messages, frames, rates | Joint |
| `configs/stacks/` | Which version of each block to run | Joint |
| `configs/scenarios/` | Garage levels 1 to 4 and seed lists | Joint |
| `configs/vehicle/` | Vehicle model settings | Edward |
| `ros2_ws/src/` | ROS 2 packages (below) | Mixed |
| `sim/worlds/` | Garage worlds and generator | Kevin |
| `sim/px4_params/` | Failsafes, geofence, EKF2 vision settings | Edward |
| `sim/scripts/` | One-command start | Kevin |
| `harness/` | Runs scenarios, scores metrics, writes results rows | Joint |
| `learning/` | Datasets, training scripts, model export | Kevin |
| `analysis/` | ULog and rosbag parsing, plots | Kevin |
| `docs/se/` | ConOps, requirements, verification, reviews | Edward |
| `docker/`, `compose*.yaml` | Dev container and the scripts CI runs | Kevin |
| `tests/` | Repo-level tests | Joint |

### ROS 2 packages

| Package | Purpose | Owner |
| --- | --- | --- |
| `nav_interfaces` | Custom messages, including block status | Joint |
| `flight_bridge` | Offboard link to PX4, ENU/NED conversion | Edward |
| `localization_classical` | Visual-inertial odometry | Edward |
| `localization_learned` | Learned odometry | Kevin |
| `mapping_classical` | Voxel map | Edward |
| `mapping_learned` | Depth or segmentation models | Kevin |
| `planning_classical` | A\* and trajectory smoothing | Edward |
| `planning_learned` | Imitation or RL planner | Kevin |
| `tracking_classical` | PID, then MPC | Edward |
| `tracking_learned` | Residual or RL tracker | Kevin |
| `ground_truth` | Simulator stand-ins for any block | Joint |
| `safety` | Safety filter, fallback monitor | Edward |
| `bringup` | Launch files that read `configs/stacks/` | Joint |

## Working rules

- Every pull request is reviewed by the other person.
- A change to a contract or the harness needs both to approve.
- Scenario seeds are frozen at gate G0 and only extended jointly.
