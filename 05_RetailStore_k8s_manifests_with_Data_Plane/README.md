# Bài 05 · Retail Store trên Amazon EKS

[Minh chứng PDF](minh-chung/Bai-05-Retail-Store.pdf) · [Trang chủ](http://retail-store-http-ip-mode-1259408925.us-east-1.elb.amazonaws.com/) · [Topology](http://retail-store-http-ip-mode-1259408925.us-east-1.elb.amazonaws.com/topology)

Ngày 20/12/2026, cả 5 Deployment có 1/1 Pod sẵn sàng tại `retail-dev-eksdemo1`, namespace `default`, vùng `us-east-1`. URL có thể đổi sau khi tạo lại Ingress. Trang mở HTTP công khai, chỉ nhập dữ liệu giả. Không dùng thẻ thật hoặc dữ liệu khách hàng.

## Kiểm tra trước buổi demo

Chạy từ thư mục bài 05 trên Fedora. Script cần AWS CLI đã đăng nhập, kubectl, jq, curl và Python 3. Script chỉ đọc và tự tìm lại địa chỉ ALB.

```bash
export KUBECONFIG="$HOME/.kube/retail-dev-eksdemo1.yaml"
kubectl config current-context
./verify.sh
k9s -n default
```

1. Mở `:deploy` hoặc `:pods` trong K9s để xem 5 dịch vụ. Mở `:ing` để đối chiếu địa chỉ website.
2. Mở trang chủ và chọn **Explore**. Chọn một sản phẩm và thêm vào giỏ. Trên AWS Console, mở DynamoDB → Tables → Items → Explore table items trước khi đặt hàng.
3. Mở Checkout, dùng thông tin mẫu, chọn cách giao hàng và xác nhận. Ghi lại mã đơn. Trong SQS → `retail-dev-orders-queue`, xem số tin nhắn khả dụng sau vài giây. Chỉ số này là ước tính. Không cần nhận hoặc xóa tin.
4. Mở `/topology` và giải thích bốn nhãn HEALTHY. [Kết quả kiểm tra](minh-chung/kiem-tra.txt) và [nhật ký đơn mẫu](minh-chung/don-hang.txt) có thể dùng khi đã tắt lab.

## Từ website đến dữ liệu

ALB nhận HTTP trên cổng 80. Ingress dùng target type `ip`, Service `ui` chọn Pod và ALB chuyển yêu cầu đến IP Pod trên cổng 8080. UI dùng DNS nội bộ Kubernetes để gọi các Service. Các image đều lấy từ Amazon ECR Public, phiên bản `1.3.0`.

| Thư mục trong `02_RetailStore_Microservices` | Kết nối | Chi tiết |
| --- | --- | --- |
| `01_catalog` | Catalog → MySQL | Service ExternalName `catalog-mysql` trỏ đến RDS, CSDL `catalogdb`. |
| `02_cart` | Carts → DynamoDB | Bảng `Items` do Terraform quản lý. Giữ `CREATE_TABLE=false` và endpoint rỗng để SDK dùng `us-east-1`. |
| `03_checkout` | Checkout → Redis và Orders | ElastiCache lưu phiên thanh toán. Checkout gửi đơn tới `http://orders`. |
| `04_orders` | Orders → PostgreSQL và SQS | Ghi vào `ordersdb` và gửi sự kiện đến `retail-dev-orders-queue`. Khi dùng SQS, UI phiên bản này hiện Messaging Endpoint là N/A. |
| `05_ui` | UI → bốn backend | ConfigMap trỏ đến `http://catalog`, `http://carts`, `http://checkout`, `http://orders`. |

Hai SecretProviderClass dùng Pod Identity, ASCP và Secrets Store CSI để cấp thông tin đăng nhập cho Catalog và Orders. Các Pod phải mount volume CSI để đồng bộ Secret. Không chép mật khẩu vào YAML, ảnh báo cáo hay log.

## Khi dựng lại lab

Chỉ dùng phần này khi cần triển khai lại. Bài 02, 03, 04 phải đang hoạt động. Nếu đã tạo lại EKS, cập nhật kubeconfig và đối chiếu các Pod Identity Association của bài 04 cho `catalog`, `carts`, `orders`. Kiểm tra đầu ra bài 04 và cập nhật các tệp dưới đây nếu endpoint thay đổi.

| Terraform output | Tệp cần đối chiếu |
| --- | --- |
| `catalog_rds_endpoint` | `01_catalog/05_catalog_mysql_externalname_service.yaml` |
| `cart_configmap_yaml` | `02_cart/02_cart_configmap.yaml` |
| `checkout_redis_endpoint` | `03_checkout/02_checkout_configmap.yaml` với `redis://` và cổng 6379 |
| `orders_rds_postgresql_endpoint`, `orders_rds_postgresql_db_name`, `orders_sqs_queue_name` | `04_orders/02_orders_configmap.yaml` với endpoint đã gồm cổng 5432 |

```bash
export KUBECONFIG="$HOME/.kube/retail-dev-eksdemo1.yaml"
aws eks update-kubeconfig --name retail-dev-eksdemo1 --region us-east-1 \
  --alias retail-dev-eksdemo1 --kubeconfig "$KUBECONFIG"
kubectl config current-context
kubectl get nodes
kubectl -n default apply --dry-run=server -R \
  -f 01_secretproviderclass/ -f 02_RetailStore_Microservices/ -f 03_ingress/
```

Sau khi xác nhận đúng cluster, chạy từng nhóm lệnh. Dừng để kiểm tra nếu có lỗi. Deploy Ingress có thể tạo ALB tính phí.

```bash
m=02_RetailStore_Microservices
kubectl -n default apply -f 01_secretproviderclass/
kubectl -n default apply -f "$m/01_catalog/05_catalog_mysql_externalname_service.yaml"
kubectl -n default apply -f "$m/01_catalog/" -f "$m/02_cart/" -f "$m/04_orders/" -f "$m/03_checkout/"
kubectl -n default rollout status deployment/catalog deployment/carts deployment/orders deployment/checkout --timeout=240s
kubectl -n default apply -f "$m/05_ui/"
kubectl -n default rollout status deployment/ui --timeout=180s
kubectl -n default apply -f 03_ingress/
kubectl -n default get ingress
```

Nếu chỉ sửa ConfigMap, sau khi apply hãy chạy `kubectl -n default rollout restart deployment/ui` với đúng tên dịch vụ vừa đổi rồi đợi sẵn sàng. Mỗi dịch vụ chỉ có một Pod nên có thể gián đoạn ngắn. Đợi ALB báo healthy rồi chạy lại `./verify.sh`.

## Năm Pod kiểm tra tùy chọn

Lúc kiểm tra, 4 node dùng đủ 35/35 chỗ Pod, trong đó có 30 Pod hệ thống. Cả năm manifest trong `04_Verification_Pods` đã qua server dry-run. Phép thử đơn hàng sử dụng ứng dụng đang chạy và AWS CLI. **Không apply đệ quy cả thư mục bài 05.**

Chỉ chạy từng Pod kiểm tra khi còn chỗ trống. Ví dụ kiểm tra Redis bằng PING, đợi Pod kết thúc và xóa riêng Pod vừa tạo.

```bash
file=04_Verification_Pods/03_checkout_elasticache_redis_client_pod.yaml
kubectl -n default create -f "$file"
kubectl -n default logs -f checkout-redis-client --pod-running-timeout=120s
kubectl -n default delete -f "$file"
```

Các Pod SQL chỉ đếm bản ghi. Pod DynamoDB truy vấn một mã khách giả, kết quả 0 vẫn cho thấy truy vấn được phép. Pod SQS chỉ đọc thuộc tính hàng đợi.

## Khi kết thúc demo

Cụm dùng **1 On-Demand và 3 Spot**. Bài 03 đặt `spot_desired_size = 3` trong `lab.tfvars` để đủ chỗ chạy 5 dịch vụ. So với cấu hình ban đầu có thêm 1 EC2 Spot và ổ gốc EBS 20 GiB. Mỗi dịch vụ có một bản sao, nên khi Spot bị thu hồi, một số Pod có thể phải chờ máy thay thế.

- Giữ nguyên số máy nếu vẫn cần website. Không chạy `terraform apply` trống ở các bài có cờ bật tài nguyên.
- Khi đã kết thúc demo và chấp nhận gỡ website, xóa Ingress trước, chờ ALB biến mất trong EC2 → Load Balancers rồi mới gỡ ứng dụng. Giữ AWS Load Balancer Controller hoạt động đến khi AWS dọn xong ALB.
- Muốn quay về 2 máy Spot, sau khi gỡ ứng dụng hãy đặt `spot_desired_size = 2` trong `../03_EKS_terraform-manifests_with_addons/lab.tfvars`. Tại bài 03 chạy `terraform plan -var-file=lab.tfvars`, chỉ khi đúng thay đổi mong muốn mới chạy `terraform apply -var-file=lab.tfvars`.
- Gỡ website hoặc giảm số node vẫn để lại các tài nguyên tính phí của bài 02–04. Nếu dọn toàn bộ, kiểm tra dữ liệu, snapshot và kế hoạch từng bài theo thứ tự 04 → 03 → 02 trước khi xác nhận xóa.
