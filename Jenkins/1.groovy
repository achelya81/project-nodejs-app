node {
    stage("Checkout SCM") {
        git branch: 'main', url: 'https://github.com/K8-Team/api.git'
    }
    stage("Docker build") {
      sh "docker build -t liken01else/api:1.0.0 ."
    }

}