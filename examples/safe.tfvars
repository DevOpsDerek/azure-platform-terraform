# A low-cost setup for a personal or test subscription. Replace the first two values.
subscription_id      = "00000000-0000-0000-0000-000000000000"
authorized_ip_ranges = ["198.51.100.10/32"]

environment                = "dev"
system_nodes               = { min = 1, max = 2 }
app_nodes                  = { min = 0, max = 2 }
key_vault_purge_protection = false

tags = {
  owner      = "platform-team"
  costcenter = "shared-platform"
}
