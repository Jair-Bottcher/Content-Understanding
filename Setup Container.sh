
RG="rg_content"; LOCATION="centralus"; SA="jairstorage001"; CONTAINER="docs"; EXPIRY="2025-10-10T23:59Z"

az group create -n "$RG" -l "$LOCATION"
az storage account create -n "$SA" -g "$RG" -l "$LOCATION" --sku Standard_LRS --kind StorageV2 --allow-blob-public-access false
az storage container create --name "$CONTAINER" --account-name "$SA" --auth-mode login
az storage blob upload-batch -d "$CONTAINER" -s /Users/jairbottcher/Downloads/Data  --account-name "$SA" --auth-mode login

KEY=$(az storage account keys list -n "$SA" -g "$RG" --query "[0].value" -o tsv); SAS=$(az storage container generate-sas --account-name "$SA" --name "$CONTAINER" --permissions rl --expiry "$EXPIRY" --account-key "$KEY" -o tsv) 
echo "https://$SA.blob.core.windows.net/$CONTAINER?restype=container&comp=list&$SAS"

curl -s "https://$SA.blob.core.windows.net/$CONTAINER?restype=container&comp=list&$SAS" | head
az storage blob list --account-name "$SA" -c "$CONTAINER" --sas-token "$SAS" -o table 