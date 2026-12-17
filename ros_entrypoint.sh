#!/bin/bash
set -e

source /opt/ros/jazzy/setup.bash

if [ -f "${ROS_WS}/install/setup.bash" ]; then
    source "${ROS_WS}/install/setup.bash"
fi

exec "$@"
