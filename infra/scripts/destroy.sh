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

# --- 2. Select stack dynamically ---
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
echo "Select environment to DESTROY:"
select ENV in "${ENVS[@]}"; do
  if [[ " ${ENVS[*]} " == *" $ENV "* ]]; then
    break
  else
    echo "Invalid selection"
  fi
done

# --- 4. Warning ---
echo ""
echo "⚠️ WARNING: You are about to DESTROY $CLOUD/$STACK/$ENV"
echo "⚠️ This will delete ALL resources managed by Terraform"

# --- 5. Strong confirmation ---
read -p "Type the environment name ($ENV) to confirm: " CONFIRM

if [ "$CONFIRM" != "$ENV" ]; then
  echo "❌ Confirmation failed. Aborting."
  exit 1
fi

cd ../stacks/$CLOUD/$STACK || exit

# --- 6. Init backend ---
terraform init -backend-config="key=${STACK}-${ENV}.tfstate"

# --- 7. Destroy ---
terraform destroy \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/$ENV.tfvars