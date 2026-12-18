pipeline {
  agent any

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  environment {
    AWS_REGION      = 'ap-south-1'
    AWS_ACCOUNT_ID  = '433344340360'
    ECR_REPO        = 'tanay-gaikwad-app'
    ECS_CLUSTER     = 'tanay-gaikwad-cluster'
    ECS_SERVICE     = 'tanay-gaikwad-service'
    TASK_DEFINITION = 'tanay-gaikwad-task'
    IMAGE_TAG       = "${BUILD_NUMBER}"
    REGISTRY        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
  }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Install') {
      steps { dir('app') { sh 'npm ci' } }
    }

    stage('Unit Test') {
      steps { dir('app') { sh 'npm test' } }
    }

    stage('Docker Build') {
      steps { sh 'docker build -t $ECR_REPO:$IMAGE_TAG ./app' }
    }

    stage('ECR Login') {
      steps {
        sh '''
          aws ecr get-login-password --region "$AWS_REGION" | \
            docker login --username AWS --password-stdin "$REGISTRY"
        '''
      }
    }

    stage('Push Image') {
      steps {
        sh '''
          docker tag "$ECR_REPO:$IMAGE_TAG" "$REGISTRY/$ECR_REPO:$IMAGE_TAG"
          docker push "$REGISTRY/$ECR_REPO:$IMAGE_TAG"
        '''
      }
    }

    stage('Deploy to ECS with Ansible') {
      steps { sh 'ansible-playbook ansible/deploy.yml' }
    }

    stage('Verify') {
      steps {
        sh 'aws ecs wait services-stable --cluster "$ECS_CLUSTER" --services "$ECS_SERVICE" --region "$AWS_REGION"'
      }
    }
  }

  post {
    success { echo "✅ Deployment successful: ${REGISTRY}/${ECR_REPO}:${IMAGE_TAG}" }
    failure { echo '❌ Pipeline failed. Open Console Output and check the first failed stage.' }
    always { sh 'docker image prune -f || true' }
  }
}
