# ROS 2 Jazzy on Arduino UNO Q with YDLIDAR

A Docker-based ROS 2 Jazzy environment for Arduino UNO Q, with YDLIDAR integration.

## Project overview

This project sets up ROS 2 Jazzy on an Arduino UNO Q using Docker and the YDLIDAR SDK with the YDLIDAR ROS 2 driver.

The end-to-end configuration tested in this project uses a YDLIDAR X2 connected to the UNO Q. The driver publishes `sensor_msgs/msg/LaserScan` messages on `/scan`. The scan was received from an Ubuntu 24.04 WSL environment and visualized in RViz2 over ROS 2 DDS.

## Tested platform

- **Board:** Arduino UNO Q, 4 GB
- **Board operating system:** Debian 13, ARM64
- **ROS 2:** Jazzy
- **Container:** Docker
- **LiDAR tested end to end:** YDLIDAR X2
- **Visualization computer:** Ubuntu 24.04 on WSL, with ROS 2 Jazzy and RViz2

## Repository structure

```text
arduino-uno-q-ros2-jazzy/
├── configs/
│   ├── x2/
│   │   └── X2.yaml
│   └── g2b/
│       └── G2.yaml
├── docs/
├── .gitignore
├── Dockerfile
├── docker-compose.yml
└── ros_entrypoint.sh
```

## Configuration files

- `configs/x2/X2.yaml` contains the configuration used for the tested YDLIDAR X2 setup.
- `configs/g2b/G2.yaml` is included for a YDLIDAR G2B setup. It has not been validated in the same end-to-end test described here.

The supplied configurations use `/dev/ttyUSB0` as the LiDAR serial device. If your device appears under a different name, update the configuration and the device mapping in `docker-compose.yml` accordingly.

## Build and start the container

Run these commands on the Arduino UNO Q host, from the directory containing `docker-compose.yml`.

Build the image:

```bash
docker compose build
```

Start the service:

```bash
docker compose up -d
```

Open a shell in the running container:

```bash
docker compose exec ros2 bash
```

## Check ROS 2 topics

Inside the container, list the available topics:

```bash
ros2 topic list
```

Check the scan publishing rate:

```bash
ros2 topic hz /scan
```

In the tested X2 setup, `/scan` was received at approximately **11.7 Hz**. Actual rates can vary with the LiDAR, configuration, connection, and system load.

## View the scan in RViz2

On the Ubuntu 24.04 WSL computer, with ROS 2 Jazzy installed and the ROS 2 network configured:

```bash
rviz2
```

In RViz2:

1. Set **Fixed Frame** to `laser_frame`.
2. Add a **LaserScan** display.
3. Set its topic to `/scan`.
4. Set the LaserScan reliability policy to **Best Effort** if required.

ROS 2 communication between the UNO Q and WSL depends on compatible ROS 2 settings and network discovery. The two systems must be able to communicate over the network, and firewall rules must allow the required DDS traffic. IP addresses and network settings are specific to each network and are not hard-coded in this repository.

## What has been tested

- Building the ROS 2 Jazzy Docker image for the UNO Q.
- Integrating the YDLIDAR SDK and ROS 2 driver.
- Running the YDLIDAR X2 configuration.
- Publishing LaserScan messages on `/scan`.
- Receiving `/scan` from Ubuntu 24.04 WSL over ROS 2 DDS.
- Visualizing the live scan in RViz2.

## Not yet validated

The G2B configuration is included but has not been validated in the same end-to-end test. SLAM, mapping, Nav2, and autonomous navigation are future work; they are not claimed as completed features of this repository.

## Third-party software and licensing

This project builds on software maintained by YDLIDAR, including the YDLIDAR SDK and the YDLIDAR ROS 2 driver. Their source code and applicable license terms belong to their respective authors.

The SDK distribution includes MIT and other third-party license notices. The ROS 2 driver's `package.xml` declares MIT, but the `LICENSE.txt` file at the driver commit used for this build is empty. Review the upstream projects and their license files before redistributing third-party source code or binaries.

- YDLIDAR SDK: https://github.com/YDLIDAR/YDLidar-SDK
- YDLIDAR ROS 2 driver: https://github.com/YDLIDAR/ydlidar_ros2_driver

This repository does not claim ownership of the upstream YDLIDAR software.

## Future work

- Validate the G2B configuration end to end.
- Integrate SLAM and mapping.
- Explore Nav2-based navigation.
- Develop autonomous mobile robot applications.
