{ pkgs, ... }:

{
  # ============================================================================
  # Google Cloud SDK Configuration
  # ============================================================================

  home.packages = with pkgs; [
    # Google Cloud SDK with additional components
    # Note: Standard gcloud components install won't work with Nix-managed SDK
    # Use withExtraComponents to declaratively specify required components
    (google-cloud-sdk.withExtraComponents [
      google-cloud-sdk.components.gke-gcloud-auth-plugin # GKE authentication
      google-cloud-sdk.components.bq # BigQuery CLI
      google-cloud-sdk.components.gsutil # Cloud Storage utilities
      google-cloud-sdk.components.gcloud-crc32c # CRC32C checksums
    ])

    google-cloud-sql-proxy # Cloud SQL Proxy v2
  ];

  # ============================================================================
  # GKE Authentication Configuration
  # ============================================================================

  # Environment variable for GKE authentication plugin
  # This is set in shell.nix as USE_GKE_GCLOUD_AUTH_PLUGIN
}
