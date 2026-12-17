# Health signal published by every navigation block.
# Read by the fallback monitor and the harness.

# 0 is unassigned on purpose, so an unset status is never read as OK.
uint8 OK=1
uint8 DEGRADED=2
uint8 FAILED=3

std_msgs/Header header
uint8 status
float32 latency_ms  # time taken to produce the block's latest output
