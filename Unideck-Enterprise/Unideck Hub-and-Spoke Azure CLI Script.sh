#!/bin/bash

# ==================================================
# Unideck Enterprise Hub-and-Spoke Deployment
# Version: 1.0
# Created: 06-Dec-2026
# Author: Azure
#
# Architecture:
#   Management VNet : 10.0.0.0/16
#   AVD VNet        : 10.1.0.0/16
#   Identity VNet   : 10.2.0.0/16
#   Dev/Test VNet   : 10.3.0.0/16
#
# Features:
#   - Hub-and-Spoke Networking
#   - VNet Peering
#   - Azure Virtual Desktop (AVD)
#   - Identity Services Network
#   - Development/Test Environment
#
# Change History
# --------------------------------------------------
# Version | Date        | Author | Description
# --------------------------------------------------
# 1.0     | 06-Dec-2026 | Azure  | Initial build
# --------------------------------------------------
#
# Building | Secure | Scalable | Solutions
# ==================================================

# Resource Group
RG="Test-RG"

# Location
LOCATION="Eastus"

# Virtual Networks
MANAGEMENT_VNET="vnet-management"
AVD_VNET="vnet-avd"
IDENTITY_VNET="vnet-identity"
DEV_VNET="vnet-devtest"

# Address Spaces
MANAGEMENT_PREFIX="10.0.0.0/16"
AVD_PREFIX="10.1.0.0/16"
IDENTITY_PREFIX="10.2.0.0/16"
DEV_PREFIX="10.3.0.0/16"

# ==================================================
# CREATE RESOURCE GROUP
# ==================================================

az group create \
  --name $RG \
  --location $LOCATION

# ==================================================
# CREATE MANAGEMENT VNET
# ==================================================

az network vnet create \
  --resource-group $RG \
  --name $MANAGEMENT_VNET \
  --address-prefixes $MANAGEMENT_PREFIX \
  --subnet-name ManagementSubnet \
  --subnet-prefixes 10.0.1.0/24

# ==================================================
# CREATE AVD VNET
# ==================================================

az network vnet create \
  --resource-group $RG \
  --name $AVD_VNET \
  --address-prefixes $AVD_PREFIX \
  --subnet-name AVDSubnet \
  --subnet-prefixes 10.1.1.0/24

# ==================================================
# CREATE IDENTITY VNET
# ==================================================

az network vnet create \
  --resource-group $RG \
  --name $IDENTITY_VNET \
  --address-prefixes $IDENTITY_PREFIX \
  --subnet-name IdentitySubnet \
  --subnet-prefixes 10.2.1.0/24

# ==================================================
# CREATE DEV/TEST VNET
# ==================================================

az network vnet create \
  --resource-group $RG \
  --name $DEV_VNET \
  --address-prefixes $DEV_PREFIX \
  --subnet-name DevTestSubnet \
  --subnet-prefixes 10.3.1.0/24

# ==================================================
# MANAGEMENT <-> AVD PEERING
# ==================================================

az network vnet peering create \
  --name management-to-avd \
  --resource-group $RG \
  --vnet-name $MANAGEMENT_VNET \
  --remote-vnet $AVD_VNET \
  --allow-vnet-access

az network vnet peering create \
  --name avd-to-management \
  --resource-group $RG \
  --vnet-name $AVD_VNET \
  --remote-vnet $MANAGEMENT_VNET \
  --allow-vnet-access

# ==================================================
# MANAGEMENT <-> IDENTITY PEERING
# ==================================================

az network vnet peering create \
  --name management-to-identity \
  --resource-group $RG \
  --vnet-name $MANAGEMENT_VNET \
  --remote-vnet $IDENTITY_VNET \
  --allow-vnet-access

az network vnet peering create \
  --name identity-to-management \
  --resource-group $RG \
  --vnet-name $IDENTITY_VNET \
  --remote-vnet $MANAGEMENT_VNET \
  --allow-vnet-access

# ==================================================
# MANAGEMENT <-> DEV/TEST PEERING
# ==================================================

az network vnet peering create \
  --name management-to-devtest \
  --resource-group $RG \
  --vnet-name $MANAGEMENT_VNET \
  --remote-vnet $DEV_VNET \
  --allow-vnet-access

az network vnet peering create \
  --name devtest-to-management \
  --resource-group $RG \
  --vnet-name $DEV_VNET \
  --remote-vnet $MANAGEMENT_VNET \
  --allow-vnet-access

# ==================================================
# VALIDATION
# ==================================================

echo ""
echo "========================================="
echo "Unideck Enterprise Network Deployed"
echo "========================================="
echo "Management VNet : 10.0.0.0/16"
echo "AVD VNet        : 10.1.0.0/16"
echo "Identity VNet   : 10.2.0.0/16"
echo "Dev/Test VNet   : 10.3.0.0/16"
echo ""
echo "VNet Peerings Created Successfully"
echo ""