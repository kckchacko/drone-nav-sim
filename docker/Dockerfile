# Dev image for drone-nav-sim, used for local development and in CI.
#
# PX4 and Gazebo Harmonic come ready-built from PX4's official image. This adds the ROS 2 side:
# Jazzy, the agent that bridges PX4 to ROS 2, and PX4's message definitions.
#
# PX4 and px4_msgs must be the same version. Change both together.
FROM px4io/px4-sitl-gazebo:v1.18.0@sha256:3b8c020d54dc23f508e90ba39566611a2606138aface2a6404991648382e1a52

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 LC_ALL=C.UTF-8
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# ROS 2 Jazzy, build tools and the Gazebo bridge.
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && curl -fsSL -o /tmp/ros2-apt-source.deb \
        https://github.com/ros-infrastructure/ros-apt-source/releases/download/1.3.0/ros2-apt-source_1.3.0.noble_all.deb \
    && echo "f31d84adf5054c7d60ded0e82c0f776a77ea33af53d08f40b9ad7c94cca55296 /tmp/ros2-apt-source.deb" | sha256sum -c \
    && apt-get install -y --no-install-recommends /tmp/ros2-apt-source.deb \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        git \
        less \
        mesa-utils \
        python3-pip \
        python3-pytest \
        python3-yaml \
        ros-dev-tools \
        ros-jazzy-ros-base \
        ros-jazzy-ros-gz-bridge \
        ros-jazzy-ros-gz-image \
        sudo \
    && rm -rf /tmp/ros2-apt-source.deb /var/lib/apt/lists/*

RUN pip install --no-cache-dir --break-system-packages ruff==0.17.8

# Micro XRCE-DDS Agent v2.4.3, linked against the DDS library that ROS 2 already uses.
RUN source /opt/ros/jazzy/setup.bash \
    && git clone --depth 1 --branch v2.4.3 https://github.com/eProsima/Micro-XRCE-DDS-Agent.git /tmp/agent \
    && cmake -S /tmp/agent -B /tmp/agent/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DUAGENT_USE_SYSTEM_FASTCDR=ON \
        -DUAGENT_USE_SYSTEM_FASTDDS=ON \
        -DUAGENT_P2P_PROFILE=OFF \
    && cmake --build /tmp/agent/build --parallel "$(nproc)" \
    && cmake --install /tmp/agent/build \
    && ldconfig \
    && rm -rf /tmp/agent

# PX4 message definitions for ROS 2.
RUN source /opt/ros/jazzy/setup.bash \
    && git clone --depth 1 --branch v1.18.0 https://github.com/PX4/px4_msgs.git /tmp/px4_msgs/src/px4_msgs \
    && cd /tmp/px4_msgs \
    && colcon build --merge-install --install-base /opt/px4_msgs --cmake-args -DBUILD_TESTING=OFF \
    && rm -rf /tmp/px4_msgs

# Work as the image's normal user (uid 1000), so files created in the mounted repo are yours and
# not root's.
COPY env.sh /opt/env.sh
RUN echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && echo "source /opt/env.sh" >> /home/ubuntu/.bashrc
ENV HOME=/home/ubuntu
USER ubuntu
WORKDIR /workspace

ENTRYPOINT ["/bin/bash", "-c", "source /opt/env.sh && exec \"$@\"", "--"]
CMD ["bash"]
