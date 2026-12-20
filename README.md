# DevOps on AWS – Retail Store

Workshop này hướng dẫn triển khai cửa hàng trực tuyến **Retail Store** trên Amazon EKS. Bạn dùng Terraform để tạo hạ tầng AWS, sau đó dùng Kubernetes để chạy ứng dụng và thử đặt hàng.

## Thứ tự thực hiện

| Bài | Nội dung |
| --- | --- |
| [01 · Amazon S3](01_remote_backend_s3bucket/terraform-manifests/) | Tạo bucket để lưu trạng thái của Terraform. |
| [02 · Amazon VPC](02_VPC_terraform_manifests/) | Tạo mạng riêng, các subnet và NAT Gateway. |
| [03 · Amazon EKS](03_EKS_terraform-manifests_with_addons/) | Tạo cụm Kubernetes và cài các tiện ích như AWS Load Balancer Controller. |
| [04 · Dữ liệu](04_AWS_Data_Plane_terraform-manifests/) | Lưu dữ liệu trong RDS, DynamoDB và ElastiCache for Redis. Gửi sự kiện đơn hàng qua SQS. |
| [05 · Retail Store](05_RetailStore_k8s_manifests_with_Data_Plane/) | Triển khai 5 dịch vụ và mở giao diện web qua Application Load Balancer. |

## Trước khi bắt đầu

- Cài Terraform 1.12 trở lên, AWS CLI và `kubectl`. Cấu hình AWS CLI cho tài khoản thực hành.
- Nếu chưa có bucket S3, dùng Terraform state cục bộ ở bài 01 để tạo bucket trước khi cấu hình backend S3.
- Điều chỉnh tên bucket ở bài 01–04, `imports.tf` ở bài 02 và địa chỉ kết nối ở bài 05 cho phù hợp với môi trường của bạn.
- Xóa tài nguyên sau khi thực hành để tránh phát sinh chi phí.
