#!/bin/bash
set -e # 스크립트 실행 중 오류 발생 시 즉시 중단

echo "🚀 NKS 배포를 시작합니다..."

# 1. K8S 설정 적용 (DB, ConfigMap, Secret, Service)
#    (순서가 중요할 수 있으므로 분리해서 적용)
kubectl apply -f k8s/01-database.yml
kubectl apply -f k8s/02-config.yml
kubectl apply -f k8s/03-backend.yml

echo "✅ K8S 매니페스트 적용 완료."

# 2. SourcePipeline 'Build' 단계에서 생성한 새 이미지로 'Deployment'를 업데이트
#    (Ncloud Pipeline이 환경변수를 자동으로 주입해 줍니다)
echo "🚀 새 이미지로 롤링 업데이트 시작: $NCR_REGISTRY/$IMAGE_NAME:$TAG_NAME"
kubectl set image deployment/hospital-backend-deployment \
  hospital-backend-container=$NCR_REGISTRY/$IMAGE_NAME:$TAG_NAME

# 3. 배포가 완료될 때까지 대기
echo "⏳ 배포 완료 대기 중..."
kubectl rollout status deployment/hospital-backend-deployment

echo "🎉 NKS 배포가 성공적으로 완료되었습니다!"