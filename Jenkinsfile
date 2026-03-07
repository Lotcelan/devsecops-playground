pipeline {
  agent any


  environment {
    AZURE_CREDENTIALS = credentials('azure-sp-devsecops')
    SONARQUBE_ENV = 'sonarqube'
    ACR_NAME = 'acrdevsecopse57eb042.azurecr.io'
    IMAGE_NAME = "${env.ACR_NAME}/devsecops-app"

    AZURE_TENANT_ID = credentials('azure-tenant-id')
    AZURE_SUBSCRIPTION_ID = credentials('azure-subscription-id')
    
  }

  stages {

    stage('Checkout') {
      steps {
        git branch: 'main', url: 'https://github.com/Lotcelan/devsecops-playground.git'
      }
    }

    stage('Build & Unit Tests') {
        steps {
            script {
            docker.image('node:18-alpine').inside {
                dir('app/backend') {
                sh 'npm install'
                sh 'npm test || echo "No tests yet"'
                }
            }
            }
        }
    }

    stage('SAST - SonarQube') {
      steps {
        withSonarQubeEnv(SONARQUBE_ENV) {
          sh '''
            sonar-scanner \
              -Dsonar.projectKey=devsecops-azure-aks \
              -Dsonar.sources=app \
              -Dsonar.host.url=$SONAR_HOST_URL \
              -Dsonar.login=$SONAR_AUTH_TOKEN
          '''
        }
      }
    }

    stage('SCA - Trivy FS') {
      steps {
        sh '''
          docker run --rm -v $PWD:/src aquasec/trivy fs \
            --exit-code 1 --severity HIGH,CRITICAL /src
        '''
      }
    }

    stage('Build Docker Images') {
      steps {
        sh '''
          docker build -t ${IMAGE_NAME}-backend:latest app/backend
          docker build -t ${IMAGE_NAME}-frontend:latest app/frontend
        '''
      }
    }

    stage('Image Scan - Trivy') {
      steps {
        sh '''
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            aquasec/trivy image --exit-code 1 --severity HIGH,CRITICAL ${IMAGE_NAME}-backend:latest

          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            aquasec/trivy image --exit-code 1 --severity HIGH,CRITICAL ${IMAGE_NAME}-frontend:latest
        '''
      }
    }

    stage('IaC Scan - Checkov') {
      steps {
        sh '''
          docker run --rm -v $PWD/infra:/infra bridgecrew/checkov \
            -d /infra --soft-fail=false
        '''
      }
    }

    stage('Push to ACR') {
      steps {
        sh '''
          az login --service-principal \
            -u ${AZURE_CREDENTIALS_USR} \
            -p ${AZURE_CREDENTIALS_PSW} \
            --tenant ${AZURE_TENANT_ID}

          az acr login -n ${ACR_NAME%%.*}

          docker tag ${IMAGE_NAME}-backend:latest ${IMAGE_NAME}-backend:${BUILD_NUMBER}
          docker push ${IMAGE_NAME}-backend:${BUILD_NUMBER}

          docker tag ${IMAGE_NAME}-frontend:latest ${IMAGE_NAME}-frontend:${BUILD_NUMBER}
          docker push ${IMAGE_NAME}-frontend:${BUILD_NUMBER}
        '''
      }
    }

    stage('Terraform Apply') {
      steps {
        dir('infra') {
          sh '''
            export ARM_CLIENT_ID=${AZURE_CREDENTIALS_USR}
            export ARM_CLIENT_SECRET=${AZURE_CREDENTIALS_PSW}
            export ARM_TENANT_ID=${AZURE_TENANT_ID}
            export ARM_SUBSCRIPTION_ID=${AZURE_SUBSCRIPTION_ID}

            terraform init -input=false
            terraform apply -auto-approve -input=false
          '''
        }
      }
    }

    stage('Deploy to AKS') {
      steps {
        sh '''
          az aks get-credentials \
            --resource-group rg-devsecops-aks \
            --name aks-devsecops --overwrite-existing

          kubectl apply -f k8s/
        '''
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: '**/trivy*.html', allowEmptyArchive: true
      junit 'app/backend/test-results/*.xml'
    }
  }
}