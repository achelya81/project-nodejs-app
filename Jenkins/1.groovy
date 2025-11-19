node {
    stage("Checkout SCM") {
        git branch: 'main', url: 'https://github.com/K8-Team/api.git'
    }
    stage("Check") {
      sh "ls"
    }
}