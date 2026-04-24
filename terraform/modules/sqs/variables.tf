variable "queue_tuples" {
  # Parameters:
  # 0 - queue name,
  # 1 - delay_seconds parameter
  type = list(tuple([string, number]))
}
