if [ -n "$gitlab_read_token" ];
then
  TOKEN=$gitlab_read_token
  URL=${CI_PROJECT_URL#"https://"}
  kubectl create secret generic gitlab-read-token --from-literal=token=$TOKEN --from-literal=repository_url=$URL --dry-run=client -o yaml | kubectl apply -f -
else
  echo "Missing variable gitlab_read_token, skipping creation of gitlab-read-token secret"
fi
