template = '''
apiVersion: v1
kind: Pod
metadata:
  labels:
    run: docker
  name: docker
spec:
  containers:
  - name: docker
    image: docker:latest
    command:
    - cat
    tty: true
    volumeMounts:
    - mountPath: /var/run/docker.sock
      name: docker-sock
    securityContext:
      privileged: true
  volumes:
  - name: docker-sock
    hostPath:
      path: /var/run/docker.sock
      type: Socket
'''


podTemplate(cloud: 'kubernetes', label: 'docker', yaml: template) {

    node("docker") {
        container("docker"){
            
            stage("Checkout SCM") {
                git branch: 'main', url: 'https://github.com/K8-Team/api.git'
            }
  
            withCredentials([usernamePassword(credentialsId: 'docker-creds', passwordVariable: 'DOCKER_PASSWORD', usernameVariable: 'DOCKER_USER')]) {
                
                stage("Docker Login"){
                sh "docker login -u ${DOCKER_USER} -p ${DOCKER_PASSWORD}"
                }

                stage("Docker build") {
                sh "docker build -t ${DOCKER_USER}/test:1.0.0 ."
                }

                stage("Docker Push") {
                sh "docker push -t ${DOCKER_USER}/test:1.0.0 ."    
                }
            }
        }
    }
}