#!/bin/bash

# --- 1. Select cloud ---
CLOUDS=("azure" "aws" "gcp")

if [ -z "$1" ]; then
  echo "Select cloud:"
  select CLOUD in "${CLOUDS[@]}"; do
    if [[ " ${CLOUDS[*]} " == *" $CLOUD "* ]]; then
      break
    else
      echo "Invalid selection"
    fi
  done
else
  CLOUD=$1
fi

# --- 2. Select stack dynamically from stacks folder ---
STACKS=( $(ls ../stacks/$CLOUD) )

echo ""
echo "Available stacks in $CLOUD:"
select STACK in "${STACKS[@]}"; do
  if [[ " ${STACKS[*]} " == *" $STACK "* ]]; then
    break
  else
    echo "Invalid selection"
  fi
done

# --- 3. Select environment ---
ENVS=("dev" "preprod" "prod")
echo ""
echo "Select environment:"
select ENV in "${ENVS[@]}"; do
  if [[ " ${ENVS[*]} " == *" $ENV "* ]]; then
    break
  else
    echo "Invalid selection"
  fi
done

echo ""
echo "🚀 Deploying $CLOUD/$STACK for environment: $ENV"
echo ""

# --- 4. Navigate to stack folder ---
cd ../stacks/$CLOUD/$STACK || exit

# --- 5. Init backend ---
terraform init -backend-config="key=${STACK}-${ENV}.tfstate"

# --- 6. Plan ---
terraform plan \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/$ENV.tfvars

# --- 7. Confirm ---
echo ""
read -p "Apply changes to $CLOUD/$STACK/$ENV? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
  echo "❌ Aborted"
  exit 1
fi

# --- 8. Apply ---
terraform apply \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/$ENV.tfvars