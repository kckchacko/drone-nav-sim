# Block contracts

**Version:** v1 draft. It becomes v1 once Edward and Kevin have both approved it.

A contract fixes the topics, message types, frames and rates of a block, so its classical, learned and ground-truth versions are interchangeable. Any change needs approval from both Edward and Kevin.

## Sensors

`bringup` publishes these from Gazebo under fixed names, so no block depends on the simulator's own topic names.

| Topic | Type | Frame | Rate |
| --- | --- | --- | --- |
| `/camera/depth/image` | `sensor_msgs/Image`, 640x480, `32FC1`, metres | `camera_link` | 30 Hz |
| `/camera/depth/camera_info` | `sensor_msgs/CameraInfo` | `camera_link` | 30 Hz |
| `/camera/color/image` | `sensor_msgs/Image`, 1920x1080, `rgb8` | `camera_link` | 30 Hz |
| `/camera/color/camera_info` | `sensor_msgs/CameraInfo` | `camera_link` | 30 Hz |
| `/imu` | `sensor_msgs/Imu` | `base_link` | 250 Hz |

The drone has one depth camera and one color camera in the same place, and no stereo pair. Depth is valid from 0.2 m to 19.1 m.

## Blocks

| Block | Subscribes to | Publishes | Type | Rate |
| --- | --- | --- | --- | --- |
| Localization | Depth, color, `/imu` | `/localization/odometry` | `nav_msgs/Odometry` | 30 Hz |
| Mapping | Depth, `/localization/odometry` | `/mapping/grid` | `nav_interfaces/VoxelGrid` | 10 Hz |
| Planning | `/mapping/grid`, `/localization/odometry`, `/goal` | `/planning/trajectory` | `nav_msgs/Path` | 2 to 10 Hz |
| Tracking | `/planning/trajectory`, `/localization/odometry` | `/tracking/setpoint` | `nav_interfaces/Setpoint` | 50 Hz |

Around the blocks:

- **Goal:** `/goal` is a `geometry_msgs/PoseStamped` in the `map` frame, sent by the harness or by hand.
- **Safety filter:** reads `/tracking/setpoint` and publishes `/safety/setpoint`, with the same message type. `flight_bridge` only listens to `/safety/setpoint`.
- **PX4:** `flight_bridge` also passes `/localization/odometry` to PX4's EKF2 as external vision.

Details:

- **Learned planner:** it may also subscribe to the depth image. Its output is the same as the classical planner's.
- **Trajectory:** each pose in the `Path` carries the time the drone should be there. The first is no later than the time of publishing, and times always increase.
- **Map size:** start with 0.2 m cells covering 20 x 20 x 6 m around the drone. The message carries both, so changing them isn't a contract change.

## Health signal

Each block publishes `nav_interfaces/BlockStatus` on its own topic: `/localization/status`, `/mapping/status`, `/planning/status` and `/tracking/status`. It is sent with every output, and at least once a second when there is no output. The fallback monitor and the harness both read it.

## Frames

ROS conventions: x east, y north, z up for the world, and x forward, y left, z up for the drone. Only `flight_bridge` deals with PX4's NED.

| Frame | Meaning | Published by |
| --- | --- | --- |
| `map` | Fixed world frame. Goals are given in it | |
| `odom` | Smooth, but may drift. The map, trajectory and setpoints use it | `bringup`, as `map` to `odom` |
| `base_link` | The drone's body | The localization block, as `odom` to `base_link` |
| `camera_link` | Both cameras, 0.13 m ahead of and 0.26 m above `base_link` | `bringup`, as `base_link` to `camera_link` |

- `map` and `odom` are identical until something corrects drift.
- `camera_link` points x forward, as Gazebo publishes it. Most ROS vision libraries expect z forward, so convert before using them.

## Time

- Every node runs with `use_sim_time`, and every message is stamped in simulation time.
- An output carries the timestamp of the sensor data it was computed from, not the time it was published. The exception is the setpoint, which is stamped when it is sent.
- PX4 stamps its own messages with a different clock. `flight_bridge` converts them.
- Rates are in simulation time, so a slow computer isn't penalized.

## QoS

A mismatch here makes messages disappear without an error.

| Topics | Setting |
| --- | --- |
| Sensors | Best effort |
| `/goal` | Reliable, transient local, so a node that starts late still gets it |
| Everything else | Reliable |

## Sign-off

- [ ] Edward
- [ ] Kevin
