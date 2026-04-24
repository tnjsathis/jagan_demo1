from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("CSV to BigQuery").getOrCreate()

df = spark.read \
    .option("header", "true") \
    .csv("gs://jagan-terraform-csv-bucket-001/input/customer.csv")

df.write \
    .format("bigquery") \
    .option("table", "jagan_terraform_demo.customer") \
    .option("temporaryGcsBucket", "jagan-terraform-csv-bucket-001") \
    .mode("append") \
    .save()

spark.stop()
