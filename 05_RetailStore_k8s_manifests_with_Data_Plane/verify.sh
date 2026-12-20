#!/usr/bin/env bash
# Chỉ đọc. Không tạo Pod, gửi tin nhắn hay tạo đơn hàng.
set -euo pipefail
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/retail-dev-eksdemo1.yaml}"
context=retail-dev-eksdemo1
kube=(kubectl --context "$context" --namespace default --request-timeout=20s)
proxy=/api/v1/namespaces/default/services

date '+%d/%m/%Y %H:%M:%S %Z'
"${kube[@]}" get deployments ui catalog carts checkout orders
"${kube[@]}" get deployments ui catalog carts checkout orders -o json |
  jq -e '(.items | length) == 5 and all(.items[];
    .status.observedGeneration >= .metadata.generation and
    .spec.replicas > 0 and .status.updatedReplicas == .spec.replicas and
    .status.availableReplicas == .spec.replicas)' >/dev/null ||
  { echo 'Chưa đủ 5 Deployment sẵn sàng. Kiểm tra Pod trong namespace default.' >&2; exit 1; }

for pair in catalog=mysql carts=dynamodb checkout=redis orders=postgres; do
  service=${pair%=*}
  provider=${pair#*=}
  "${kube[@]}" get --raw "$proxy/http:$service:http/proxy/topology" |
    jq -er --arg svc "$service" --arg db "$provider" '
      select(.persistenceProvider == $db) |
      select($svc != "orders" or .messagingProvider == "sqs") |
      select($svc != "carts" or .dynamodbTable == "Items") |
      [$svc, .persistenceProvider, (.messagingProvider // .dynamodbTable // empty)] | join(" → ")'
done

"${kube[@]}" get --raw "$proxy/http:catalog:http/proxy/catalog/size" |
  jq -er 'select(.size > 0) | "Catalog có \(.size) sản phẩm."'

alb=$("${kube[@]}" get ingress retail-store-http-ip-mode -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
[[ "$alb" =~ ^retail-store-http-ip-mode-[0-9]+\.us-east-1\.elb\.amazonaws\.com$ ]] ||
  { echo 'Ingress chưa có địa chỉ ALB mong đợi.' >&2; exit 1; }
http=(curl --fail --silent --show-error --connect-timeout 5 --max-time 20 --retry 2)
printf 'http://%s/\n' "$alb"
status=$("${http[@]}" -o /dev/null -w '%{http_code}' "http://$alb/")
echo "Trang chủ trả về HTTP $status"
[[ "$status" == 200 ]]
"${http[@]}" "http://$alb/topology" | python3 -c '
from html.parser import HTMLParser
import sys
class Health(HTMLParser):
    healthy = 0
    def handle_data(self, data):
        if data.strip() == "HEALTHY":
            self.healthy += 1
page = Health()
page.feed(sys.stdin.read())
print(f"UI kết nối được {page.healthy}/4 backend.")
sys.exit(page.healthy != 4)'
printf 'http://%s/topology\n' "$alb"
