#!/bin/bash

# Build and push all microservices images to DockerHub
# Usage: ./build-and-push-images.sh

set -e

# Configuration
DOCKERHUB_REPO="mharis3008/k8s-kubeadm-vagrant"
TAG="latest"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Building and pushing microservices images to DockerHub${NC}"
echo -e "${BLUE}Repository: ${DOCKERHUB_REPO}${NC}"
echo -e "${BLUE}Tag: ${TAG}${NC}"
echo ""

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo -e "${RED}❌ Error: Docker is not running${NC}"
    exit 1
fi

# Check if logged into DockerHub
if ! docker info | grep -q "Username"; then
    echo -e "${YELLOW}⚠️  Warning: You may not be logged into DockerHub${NC}"
    echo -e "${YELLOW}   Run 'docker login' if push fails${NC}"
    echo ""
fi

# Function to build, tag and push a service
build_and_push_service() {
    local service_name=$1
    local build_context=$2
    local image_name="${DOCKERHUB_REPO}:${service_name}-${TAG}"
    
    echo -e "${YELLOW}📦 Building ${service_name}...${NC}"
    
    # Check if Dockerfile exists
    if [ ! -f "${build_context}/Dockerfile" ]; then
        echo -e "${RED}❌ Error: Dockerfile not found in ${build_context}${NC}"
        return 1
    fi
    
    # Build the image
    if docker build -t "${image_name}" "${build_context}"; then
        echo -e "${GREEN}✅ Built ${service_name} successfully${NC}"
    else
        echo -e "${RED}❌ Failed to build ${service_name}${NC}"
        return 1
    fi
    
    # Push the image
    echo -e "${YELLOW}📤 Pushing ${service_name} to DockerHub...${NC}"
    if docker push "${image_name}"; then
        echo -e "${GREEN}✅ Pushed ${service_name} successfully${NC}"
    else
        echo -e "${RED}❌ Failed to push ${service_name}${NC}"
        return 1
    fi
    
    echo ""
    return 0
}

# Build and push each service
echo -e "${BLUE}📋 Processing Services${NC}"
echo "======================"

FAILED_SERVICES=""
SUCCESSFUL_SERVICES=""

# Process adservice
if build_and_push_service "adservice" "src/adservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES adservice"
else
    FAILED_SERVICES="$FAILED_SERVICES adservice"
fi

# Process cartservice
if build_and_push_service "cartservice" "src/cartservice/src"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES cartservice"
else
    FAILED_SERVICES="$FAILED_SERVICES cartservice"
fi

# Process checkoutservice
if build_and_push_service "checkoutservice" "src/checkoutservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES checkoutservice"
else
    FAILED_SERVICES="$FAILED_SERVICES checkoutservice"
fi

# Process currencyservice
if build_and_push_service "currencyservice" "src/currencyservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES currencyservice"
else
    FAILED_SERVICES="$FAILED_SERVICES currencyservice"
fi

# Process emailservice
if build_and_push_service "emailservice" "src/emailservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES emailservice"
else
    FAILED_SERVICES="$FAILED_SERVICES emailservice"
fi

# Process frontend
if build_and_push_service "frontend" "src/frontend"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES frontend"
else
    FAILED_SERVICES="$FAILED_SERVICES frontend"
fi

# Process loadgenerator
if build_and_push_service "loadgenerator" "src/loadgenerator"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES loadgenerator"
else
    FAILED_SERVICES="$FAILED_SERVICES loadgenerator"
fi

# Process paymentservice
if build_and_push_service "paymentservice" "src/paymentservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES paymentservice"
else
    FAILED_SERVICES="$FAILED_SERVICES paymentservice"
fi

# Process productcatalogservice
if build_and_push_service "productcatalogservice" "src/productcatalogservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES productcatalogservice"
else
    FAILED_SERVICES="$FAILED_SERVICES productcatalogservice"
fi

# Process recommendationservice
if build_and_push_service "recommendationservice" "src/recommendationservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES recommendationservice"
else
    FAILED_SERVICES="$FAILED_SERVICES recommendationservice"
fi

# Process shippingservice
if build_and_push_service "shippingservice" "src/shippingservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES shippingservice"
else
    FAILED_SERVICES="$FAILED_SERVICES shippingservice"
fi

# Process shoppingassistantservice
if build_and_push_service "shoppingassistantservice" "src/shoppingassistantservice"; then
    SUCCESSFUL_SERVICES="$SUCCESSFUL_SERVICES shoppingassistantservice"
else
    FAILED_SERVICES="$FAILED_SERVICES shoppingassistantservice"
fi

# Summary
echo -e "${BLUE}📋 Build and Push Summary${NC}"
echo "=========================="

if [ -n "$SUCCESSFUL_SERVICES" ]; then
    echo -e "${GREEN}✅ Successfully built and pushed:${NC}"
    for service in $SUCCESSFUL_SERVICES; do
        echo -e "   - ${DOCKERHUB_REPO}:${service}-${TAG}"
    done
    echo ""
fi

if [ -n "$FAILED_SERVICES" ]; then
    echo -e "${RED}❌ Failed to build/push:${NC}"
    for service in $FAILED_SERVICES; do
        echo -e "   - $service"
    done
    echo ""
    echo -e "${RED}❌ Some services failed. Please check the errors above.${NC}"
    exit 1
fi

echo -e "${GREEN}🎉 All services built and pushed successfully!${NC}"
echo ""
echo -e "${BLUE}📝 Next steps:${NC}"
echo "1. Deploy to your kubeadm cluster with:"
echo "   ./deploy-dockerhub-to-k8s.sh"
echo ""
echo -e "${BLUE}💡 All images are now available at:${NC}"
for service in $SUCCESSFUL_SERVICES; do
    echo "   - ${DOCKERHUB_REPO}:${service}-${TAG}"
done
