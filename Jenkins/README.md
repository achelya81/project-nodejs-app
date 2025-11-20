## Get Jenkins password:
kubectl get secret -n jenkins jenkins -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode
echo

## Open port-forward:
kubectl port-forward -n jenkins svc/jenkins 8080:8080

## Access Jenkins in browser:
http://localhost:8080
