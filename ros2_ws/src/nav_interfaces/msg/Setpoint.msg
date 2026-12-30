# Where the drone should be and how fast it should move, published by the tracking block.
# In the ROS world frame (x east, y north, z up). flight_bridge converts it for PX4.

# Each value counts only if its flag is true. The flags start as false, so a value nobody filled in
# is never read as "go to zero".
std_msgs/Header header
bool use_position
bool use_velocity
bool use_yaw
geometry_msgs/Point position    # metres
geometry_msgs/Vector3 velocity  # metres per second
float32 yaw                     # radians, counter-clockwise from east
