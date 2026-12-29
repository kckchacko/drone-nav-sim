# Loads ROS 2, the PX4 messages and, once it has been built, this repo's workspace.
source /opt/ros/jazzy/setup.bash
source /opt/px4_msgs/local_setup.bash
if [ -f /workspace/ros2_ws/install/local_setup.bash ]; then
    source /workspace/ros2_ws/install/local_setup.bash
fi

# ROS brings its own cut-down `gz` command, which has no simulator in it. PX4 needs the full one.
unset GZ_CONFIG_PATH
PATH=${PATH//\/opt\/ros\/jazzy\/opt\/gz_tools_vendor\/bin:/}
