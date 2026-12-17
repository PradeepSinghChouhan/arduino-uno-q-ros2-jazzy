FROM ros:jazzy-ros-base

ENV ROS_WS=/ros2_ws
WORKDIR ${ROS_WS}

# Install build tools and ROS dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    cmake \
    build-essential \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-pip \
    ros-jazzy-demo-nodes-py \
    && rm -rf /var/lib/apt/lists/*

# Build and install YDLIDAR SDK at the tested revision
ARG YDLIDAR_SDK_COMMIT=e008f32ed7477c6351b49e2215f8fc5a797b8959

RUN git clone https://github.com/YDLIDAR/YDLidar-SDK.git /tmp/YDLidar-SDK \
    && cd /tmp/YDLidar-SDK \
    && git checkout ${YDLIDAR_SDK_COMMIT} \
    && mkdir build \
    && cd build \
    && cmake .. \
    && make -j2 \
    && cmake --install . \
    && rm -rf /tmp/YDLidar-SDK

# Clone the tested ROS 2 driver revision
ARG YDLIDAR_DRIVER_COMMIT=fea86b66ab0ecc67c20901eec7f6071528109b18

RUN mkdir -p ${ROS_WS}/src \
    && git clone https://github.com/YDLIDAR/ydlidar_ros2_driver.git \
       ${ROS_WS}/src/ydlidar_ros2_driver \
    && cd ${ROS_WS}/src/ydlidar_ros2_driver \
    && git checkout ${YDLIDAR_DRIVER_COMMIT}

# Include the tested LiDAR configurations
COPY configs/g2b/G2.yaml ${ROS_WS}/src/ydlidar_ros2_driver/params/G2B.yaml
COPY configs/x2/X2.yaml ${ROS_WS}/src/ydlidar_ros2_driver/params/X2.yaml

# Install ROS package dependencies
RUN apt-get update \
    && rosdep update \
    && . /opt/ros/jazzy/setup.sh \
    && rosdep install --from-paths src --ignore-src -r -y \
    && rm -rf /var/lib/apt/lists/*

# Build ROS 2 workspace
RUN . /opt/ros/jazzy/setup.sh \
    && colcon build --symlink-install

# Source ROS and workspace in interactive shells
RUN echo "source /opt/ros/jazzy/setup.bash" >> /root/.bashrc \
    && echo "[ -f ${ROS_WS}/install/setup.bash ] && source ${ROS_WS}/install/setup.bash" >> /root/.bashrc

COPY ros_entrypoint.sh /ros_entrypoint.sh
RUN chmod +x /ros_entrypoint.sh

ENTRYPOINT ["/ros_entrypoint.sh"]
CMD ["bash"]
