#!/bin/bash
# Boots PX4 and Gazebo without a window, then checks that flight data and depth images both reach
# ROS 2. Runs inside the dev container.
set -eo pipefail
source /opt/env.sh

# Job control puts each background job in its own process group, so cleanup also stops the
# processes those jobs start, such as the Gazebo server that PX4 launches.
set -m
trap 'for job in $(jobs -p); do kill -- "-$job" 2>/dev/null || true; done' EXIT

logs=$(mktemp -d)
MicroXRCEAgent udp4 -p 8888 > "$logs/agent.log" 2>&1 &
HEADLESS=1 PX4_SIM_MODEL=gz_x500_depth px4-gazebo -d > "$logs/px4.log" 2>&1 &
ros2 run ros_gz_bridge parameter_bridge \
    /depth_camera@sensor_msgs/msg/Image[gz.msgs.Image > "$logs/bridge.log" 2>&1 &

wait_for() {
    echo "Waiting for $1"
    if ! timeout 60 ros2 topic echo --once --no-arr --qos-reliability best_effort "$1" "$2"; then
        echo "No message on $1. Logs:"
        tail -n 40 "$logs"/*.log
        exit 1
    fi
}

wait_for /fmu/out/sensor_combined px4_msgs/msg/SensorCombined
wait_for /depth_camera sensor_msgs/msg/Image
echo "Smoke test passed"
