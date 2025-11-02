locals {
  # Auto-calculate min/max sizes based on desired size if not provided
  # This ensures sensible defaults for node group scaling
  node_min_size = var.node_min_size != null ? var.node_min_size : max(1, var.node_desired_size - 1)
  node_max_size = var.node_max_size != null ? var.node_max_size : var.node_desired_size + 2
}
