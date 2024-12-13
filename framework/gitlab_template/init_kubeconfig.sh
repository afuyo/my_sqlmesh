echo $k8sconf
if [ -z "$k8sconf" ];
then
    echo "Could not find kubeconfig, trying to load from keyvault"
    az login --service-principal -u $CLIENT_ID -p $CLIENT_SECRET --tenant $KV_TENANT_ID
    az keyvault secret show --vault-name $KEYVAULT_NAME --name aks-kubeconfig | jq '.value' --raw-output > kubeconfig
    export k8sconf=kubeconfig
else
    echo "using kubeconfig from \$k8sconf"
fi