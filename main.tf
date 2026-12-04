provider "spotinst" {
  //  version = "~> 0.11"
  # Credentials should be fetched from ENV VARS injected by Jenkins
  token = var.spotinst_token
  account = var.spotinst_account
}
resource "spotinst_ocean_aks_np" "v2" {
  name                                   = var.ocean_cluster_name
  aks_region                             = var.aks_region
  controller_cluster_id                  = var.controller_cluster_id
  aks_cluster_name                       = var.aks_cluster_name
  aks_infrastructure_resource_group_name = var.aks_infrastructure_resource_group_name
  aks_resource_group_name                = var.aks_resource_group_name

  autoscaler {
    autoscale_is_enabled      = var.autoscaler_is_enabled
    enable_automatic_and_manual_headroom = var.autoscaler_enable_automatic_and_manual_headroom

    resource_limits {
      max_vcpu       = var.autoscaler_resource_limits_max_vcpu
      max_memory_gib = var.autoscaler_resource_limits_max_memory_gib
    }

    autoscale_down {
      max_scale_down_percentage = var.autoscaler_max_scale_down_percentage
    }

    autoscale_headroom {

      automatic {
        is_enabled = var.autoscaler_headroom_automatic_is_enabled
        percentage = var.autoscaler_headroom_automatic_percentage
      }

    }

  }
  # Scheduling ##
  scheduling {
    dynamic "shutdown_hours" {
      for_each = var.shutdown_hours != null ? [var.shutdown_hours] : []
      content {
        is_enabled   = shutdown_hours.value.is_enabled
        time_windows = shutdown_hours.value.time_windows
      }
    }
    dynamic "suspension_hours" {
      for_each = var.suspension_hours != null ? [var.suspension_hours] : []
      content {
        is_enabled   = suspension_hours.value.is_enabled
        time_windows = suspension_hours.value.time_windows
      }
    }
    dynamic "tasks" {
      for_each = var.tasks != null ? var.tasks : []
      content {
        cron_expression = tasks.value.cron_expression
        is_enabled      = tasks.value.is_enabled
        task_type       = tasks.value.task_type
        parameters {
          dynamic "parameters_cluster_roll" {
            for_each = tasks.value.parameters_cluster_roll
            content {
              batch_min_healthy_percentage = parameters_cluster_roll.value.batch_min_healthy_percentage
              batch_size_percentage        = parameters_cluster_roll.value.batch_size_percentage
              comment                      = parameters_cluster_roll.value.comment
              respect_pdb                  = parameters_cluster_roll.value.respect_pdb
              respect_restrict_scale_down  = parameters_cluster_roll.value.respect_restrict_scale_down
              vng_ids                      = parameters_cluster_roll.value.vng_ids
            }
          }
          dynamic "parameters_upgrade_config" {
            for_each = tasks.value.parameters_upgrade_config
            content {
              apply_roll = parameters_upgrade_config.value.apply_roll
              scope_version        = parameters_upgrade_config.value.scope_version
              dynamic "roll_parameters" {
                for_each = parameters_upgrade_config.value.roll_parameters
                content {
                  batch_min_healthy_percentage = roll_parameters.value.batch_min_healthy_percentage
                  batch_size_percentage        = roll_parameters.value.batch_size_percentage
                  comment                      = roll_parameters.value.comment
                  respect_pdb                  = roll_parameters.value.respect_pdb
                  respect_restrict_scale_down  = roll_parameters.value.respect_restrict_scale_down
                }
              }
            }
          }
        }
      }
    }
  }

  health {
    grace_period = var.health_grace_period
    should_replace_unhealthy_instances            = var.health_should_replace_unhealthy_instances
    health_check_unhealthy_duration_before_replacement = var.health_check_unhealthy_duration_before_replacement
  }
  availability_zones    = var.availability_zones
  max_pods_per_node     = var.max_pods_per_node
  enable_node_public_ip = var.enable_node_public_ip
  encryption_at_host    = var.encryption_at_host
  os_disk_size_gb       = var.os_disk_size_gb
  os_disk_type          = var.os_disk_type
  os_type               = var.os_type
  os_sku                = var.os_sku
  kubernetes_version    = var.kubernetes_version
  pod_subnet_ids        = var.pod_subnet_ids
  vnet_subnet_ids       = var.vnet_subnet_ids

  dynamic "dynamic_volume_size" {
    for_each = var.dynamic_volume_size != null ? [var.dynamic_volume_size] : []
    content {
      base_size              = dynamic_volume_size.value.base_size
      resource               = dynamic_volume_size.value.resource
      size_per_resource_unit = dynamic_volume_size.value.size_per_resource_unit
    }
  }

  dynamic "linux_os_config" {
    for_each = var.linux_os_config != null ? [var.linux_os_config] : []
    content {
      sysctls {
        vm_max_map_count = linux_os_config.value.vm_max_map_count
      }
    }
  }

  dynamic "local_dns_profile" {
    for_each = var.local_dns_profile != null ? [var.local_dns_profile] : []
    content {
      mode = local_dns_profile.value.mode

      dynamic "vnet_dns_overrides" {
        for_each = local_dns_profile.value.vnet_dns_overrides != null ? local_dns_profile.value.vnet_dns_overrides : {}
        content {
          zone                             = vnet_dns_overrides.key
          query_logging                    = vnet_dns_overrides.value.query_logging
          protocol                         = vnet_dns_overrides.value.protocol
          forward_destination              = vnet_dns_overrides.value.forward_destination
          forward_policy                   = vnet_dns_overrides.value.forward_policy
          max_concurrent                   = vnet_dns_overrides.value.max_concurrent
          cache_duration_in_seconds        = vnet_dns_overrides.value.cache_duration_in_seconds
          serve_stale_duration_in_seconds  = vnet_dns_overrides.value.serve_stale_duration_in_seconds
          serve_stale                      = vnet_dns_overrides.value.serve_stale
        }
      }

      dynamic "kube_dns_overrides" {
        for_each = local_dns_profile.value.kube_dns_overrides != null ? local_dns_profile.value.kube_dns_overrides : {}
        content {
          zone                             = kube_dns_overrides.key
          query_logging                    = kube_dns_overrides.value.query_logging
          protocol                         = kube_dns_overrides.value.protocol
          forward_destination              = kube_dns_overrides.value.forward_destination
          forward_policy                   = kube_dns_overrides.value.forward_policy
          max_concurrent                   = kube_dns_overrides.value.max_concurrent
          cache_duration_in_seconds        = kube_dns_overrides.value.cache_duration_in_seconds
          serve_stale_duration_in_seconds  = kube_dns_overrides.value.serve_stale_duration_in_seconds
          serve_stale                      = kube_dns_overrides.value.serve_stale
        }
      }
    }
  }

  min_count = var.node_min_count
  max_count = var.node_max_count

  spot_percentage      = var.spot_percentage
  fallback_to_ondemand = var.fallback_to_ondemand
  draining_timeout     = var.draining_timeout
  should_utilize_commitments = var.should_utilize_commitments
  orientation = var.orientation

  filters {
    min_vcpu                = var.vmsizes_filters_min_vcpu
    max_vcpu                = var.vmsizes_filters_max_vcpu
    min_memory_gib          = var.vmsizes_filters_min_memory_gib
    max_memory_gib          = var.vmsizes_filters_max_memory_gib
    architectures           = var.vmsizes_filters_architectures
    series                  = var.vmsizes_filters_series
    exclude_series          = var.vmsizes_filters_exclude_series
    accelerated_networking  = var.vmsizes_filters_accelerated_networking
    disk_performance        = var.vmsizes_filters_disk_performance
    min_gpu                 = var.vmsizes_filters_min_gpu
    max_gpu                 = var.vmsizes_filters_max_gpu
    min_nics                = var.vmsizes_filters_min_nics
    vm_types                = var.vmsizes_filters_vm_types
    min_disk                = var.vmsizes_filters_min_disk
    gpu_types               = var.vmsizes_filters_gpu_types
  }

  preferred_vm_sizes = var.vmsizes_preferred_vm_sizes

  auto_headroom_percentage = var.autoscale_auto_headroom_percentage

  headrooms {
    cpu_per_unit    = var.autoscale_headrooms_cpu_per_unit
    memory_per_unit = var.autoscale_headrooms_memory_per_unit
    gpu_per_unit    = var.autoscale_headrooms_gpu_per_unit
    num_of_units    = var.autoscale_headrooms_num_of_units
  }

  tags=var.tags
  labels=var.labels

  dynamic "taints" {
    for_each = var.taints == null ? [] : var.taints
    content {
      key    = taints.value["key"]
      value  = taints.value["value"]
      effect = taints.value["effect"]
    }
  }

  update_policy {
    should_roll                     = var.should_roll
    conditioned_roll                = var.conditioned_roll
    roll_config {
      respect_pdb                   = var.respect_pdb
      batch_size_percentage         = var.batch_size_percentage
      vng_ids                       = var.vng_ids
      batch_min_healthy_percentage  = var.batch_min_healthy_percentage
      comment                       = var.comment
      node_pool_names               = var.node_pool_names
      respect_restrict_scale_down   = var.respect_restrict_scale_down
      node_names                    = var.node_names

    }
  }

  dynamic logging {
    for_each = var.data_integration_id != null ? [var.data_integration_id] : []
    content {
      export {
       azure_blob {
        id = var.data_integration_id
       }
      }
    }
  }

  dynamic "vng_template_scheduling" {
    for_each = var.vng_template_scheduling != null ? var.vng_template_scheduling : []
    content {
      dynamic "vng_template_shutdown_hours" {
        for_each = vng_template_scheduling.value.vng_template_shutdown_hours
        content {
          is_enabled   = vng_template_shutdown_hours.value.is_enabled
          time_windows = vng_template_shutdown_hours.value.time_windows
        }
      }
    }
  }
}
