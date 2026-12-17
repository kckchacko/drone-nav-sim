# Block contracts

**Version:** v1 draft, not signed off.

A contract fixes the topics, message types, frames and rates of a block, so its classical, learned and ground-truth versions are interchangeable. Any change needs approval from both Edward and Kevin.

## Frames

ROS conventions (ENU) everywhere. `flight_bridge` converts to PX4's NED.

## Blocks

| Block | Inputs | Output | Message type | Rate (TBR) |
| --- | --- | --- | --- | --- |
| Localization | Stereo or depth images, IMU | Pose and velocity, also fed to PX4's EKF2 as external vision | `nav_msgs/Odometry` | 30 Hz |
| Mapping | Depth image, pose | 3D occupancy grid around the drone | TBR | 10 Hz |
| Planning | Map, pose, goal | Trajectory for the next few seconds | `nav_msgs/Path` with timestamps | 2 to 10 Hz |
| Trajectory tracking | Trajectory, pose | Setpoint to flight control | TBR | 50 Hz |

## Health signal

Every block publishes `nav_interfaces/BlockStatus`: a status (ok, degraded, failed) and a latency figure. The fallback monitor and the harness both read it.

## Open before sign-off

- [ ] Topic names for every input and output.
- [ ] Localization input: stereo images or depth images.
- [ ] Map message type. `nav_msgs/OccupancyGrid` is 2D only, so a 3D grid needs another message.
- [ ] Setpoint message type, and whether it carries position, velocity or both.
- [ ] Goal message type.
- [ ] Frame names, such as map, odom and body.
- [ ] Health signal: one topic per block, or one shared topic with a block name field.
- [ ] `BlockStatus` fields and constant values.
- [ ] Final rates.
