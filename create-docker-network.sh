#!/bin/bash

# Thông số cấu hình
MESX_SUBNET="192.168.18.0/24"
MESX_GATEWAY="192.168.18.1"
MESX_NET_NAME="mesx-net"

# Kiểm tra network đã tồn tại chưa
if docker network ls --format '{{.Name}}' | grep -q "^${MESX_NET_NAME}$"; then
  echo "⚠️  Network '${MESX_NET_NAME}' đã tồn tại. Không tạo lại."
else
  echo "🚧 Đang tạo network '${MESX_NET_NAME}'..."
  docker network create \
    --driver=bridge \
    --subnet=${MESX_SUBNET} \
    --gateway=${MESX_GATEWAY} \
    ${MESX_NET_NAME}

  echo "✅ Network '${MESX_NET_NAME}' đã được tạo."
fi
