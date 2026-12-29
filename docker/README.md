# Dev container

One image with everything needed to build and run the project. CI builds the same image, so code that passes locally should pass there too.

| Part | Version | Where it comes from |
| --- | --- | --- |
| Ubuntu | 24.04 | PX4's image |
| PX4 SITL and Gazebo Harmonic | PX4 v1.18.0 | `px4io/px4-sitl-gazebo`, pinned by digest |
| ROS 2 | Jazzy | ROS apt packages |
| Micro XRCE-DDS Agent (PX4 to ROS 2 bridge) | v2.4.3 | Built from source |
| `px4_msgs` | v1.18.0 | Built from source |

PX4 and `px4_msgs` must stay on the same version. When upgrading, change both in the `Dockerfile`.

The image has no PyTorch or CUDA. Model training needs its own environment.

## Setup

Install Docker (Ubuntu or WSL2), then open a new terminal so the group change takes effect. On WSL2, run `wsl --shutdown` from Windows first.

```bash
sudo apt install docker.io docker-buildx docker-compose-v2 && sudo usermod -aG docker $USER
```

On WSL2 with an NVIDIA GPU, turn on GPU rendering. This writes a `.env` file that git ignores:

```bash
echo 'COMPOSE_FILE=compose.yaml:compose.wsl.yaml' > .env
```

Then, from the repo root, build the image and start the container:

```bash
docker compose up -d --build
```

## Daily use

Open a shell in the container. Use as many as you need:

```bash
docker compose exec dev bash
```

The repo is mounted at `/workspace`, so edits on either side show up on the other. Build output stays in `ros2_ws/` between sessions.

To fly the simulated drone, run each of these in its own container shell:

```bash
MicroXRCEAgent udp4 -p 8888
```

```bash
PX4_SIM_MODEL=gz_x500_depth px4-gazebo
```

Add `HEADLESS=1` in front to run without a window. PX4 topics then appear in ROS 2 under `/fmu/`. Subscribe to them with best-effort QoS, or no messages arrive.

Stop the container with `docker compose down`.

## Checks

These are the two scripts CI runs. Run them inside the container:

- `docker/check.sh`: lint, unit tests and a full workspace build.
- `docker/smoke_test.sh`: boots PX4 and Gazebo without a window, and checks that flight data and depth images reach ROS 2.

## Depth camera speed on WSL2

Measured on an RTX 4070 Ti SUPER, counting `gz_x500_depth` frames that reached a Python ROS 2 node in an empty world:

| Rendering | Depth frames per second | Simulator speed |
| --- | --- | --- |
| CPU | 11 | 0.81x real time |
| GPU (`compose.wsl.yaml`) | 22 | 1.00x real time |
