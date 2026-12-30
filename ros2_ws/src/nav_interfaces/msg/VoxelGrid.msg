# 3D occupancy grid around the drone, published by the mapping block.

# 0 is UNKNOWN on purpose, so a cell nobody filled in is never read as free space.
uint8 UNKNOWN=0
uint8 FREE=1
uint8 OCCUPIED=2

std_msgs/Header header
geometry_msgs/Point origin  # corner of cell (0, 0, 0) with the smallest x, y and z
float32 resolution          # edge length of one cell, in metres
uint32 size_x               # number of cells along each axis
uint32 size_y
uint32 size_z
uint8[] data                # cell (x, y, z) is data[x + size_x * (y + size_y * z)]
