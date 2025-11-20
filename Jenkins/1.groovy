template = '''
apiVersion: v1
kind: Pod
metadata:
  labels:
    run: docker
  name: docker
spec:
  containers:
  - command:
    - sleep
    - "3600"
    image: docker
    name: docker
    volumeMounts:
    - mountPath: /var/run/docker.sock
      name: docker
  volumes:
  - name: docker
    hostPath:
      path: /var/run/docker.sock
'''


podTemplate(cloud: 'kubernetes', label: 'docker', yaml: template) {

    node("docker") {
        container("docker"){
            
            stage("Checkout SCM") {
                git branch: 'main', url: 'https://github.com/K8-Team/api.git'
            }
  
            stage("Docker Login"){
                
            }

            stage("Docker build") {
            sh "docker build -t liken01else/api:1.0.0 ."
            }

            stage("Docker Push") {
            sh "docker push -t liken01else/api:1.0.0 ."    
            }
        }
    }
}