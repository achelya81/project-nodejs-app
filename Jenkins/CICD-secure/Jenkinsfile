template = '''
apiVersion: v1
kind: Pod
metadata:
  labels:
    run: kaniko
  name: kaniko
spec:
  containers:
  - name: kaniko
    image: gcr.io/kaniko-project/executor:debug
    command:
    - /busybox/cat
    tty: true
'''


podTemplate(cloud: 'kubernetes', label: 'kaniko', yaml: template) {

    node("kaniko") {
        container("kaniko"){
            
            stage("Checkout SCM") {
                git branch: 'main', url: 'https://github.com/K8-Team/api.git'
            }

            withCredentials([usernamePassword(credentialsId: 'docker-creds', passwordVariable: 'DOCKER_PASSWORD', usernameVariable: 'DOCKER_USER')]) {
                
                stage("Build and Push with Kaniko") {
                    sh """
                    echo '{"auths":{"https://index.docker.io/v1/":{"username":"${DOCKER_USER}","password":"${DOCKER_PASSWORD}"}}}' > /kaniko/.docker/config.json
                    
                    /kaniko/executor \\
                      --context=\${WORKSPACE} \\
                      --dockerfile=Dockerfile \\
                      --destination=${DOCKER_USER}/test_kaniko:1.0.0 \\
                      --destination=${DOCKER_USER}/test_kaniko:latest \\
                      --cache=true \\
                      --cache-ttl=24h
                    """
                }
            }
        }
    }
}
