resource "google_storage_bucket" "csv_bucket" {
  name     = "jagan-terraform-csv-bucket-001"
  location = "us-central1"

  uniform_bucket_level_access = true
}
resource "google_storage_bucket_object" "csv_file" {
  name   = "input/customer.csv"
  bucket = google_storage_bucket.csv_bucket.name
  source = "data/customer.csv"
}
resource "google_bigquery_dataset" "demo_dataset" {
  dataset_id = "jagan_terraform_demo"
  location   = "us-central1"
}

resource "google_bigquery_table" "customer_table" {
  dataset_id = google_bigquery_dataset.demo_dataset.dataset_id
  table_id   = "customer"

  schema = jsonencode([
    { name = "customer_id",   type = "STRING", mode = "NULLABLE" },
    { name = "customer_name", type = "STRING", mode = "NULLABLE" },
    { name = "city",          type = "STRING", mode = "NULLABLE" },
    { name = "phone",         type = "STRING", mode = "NULLABLE" },
    { name = "email",         type = "STRING", mode = "NULLABLE" }
  ])
}
resource "google_dataproc_cluster" "csv_to_bq_cluster1" {
  name   = "csv-to-bq-cluster1"
  region = "us-central1"

  cluster_config {

    gce_cluster_config {
      subnetwork        = "regions/us-central1/subnetworks/project-dbs-data-ai-ai-core-spoke-vpc-subnet"
      internal_ip_only  = true
    }

    master_config {
      num_instances = 1
      machine_type  = "e2-standard-2"
    }

    worker_config {
      num_instances = 2
      machine_type  = "e2-standard-2"
    }

    software_config {
      image_version = "2.1-debian11"
    }
  }
}
