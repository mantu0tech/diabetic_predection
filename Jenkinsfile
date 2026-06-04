pipeline {
    agent any

    environment {
        APP_VERSION     = "${BUILD_NUMBER}"
        DEV_ACCOUNT_ID  = "324352301517"
        PROD_ACCOUNT_ID = "051826716700"
        AWS_REGION      = "us-east-1"
        ECR_BASE        = "${DEV_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        ML_API_REPO     = "${ECR_BASE}/ml"
        IMAGE_TAG       = "v1.0.${BUILD_NUMBER}"
        ECS_CLUSTER     = "diabetes-production"
        ML_API_SERVICE  = "diabetes-ml-api"
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
        disableConcurrentBuilds()
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/mantu0tech/diabetic_predection.git'
            }
        }

        stage('Build Docker images') {
            steps {
                sh "docker build -t diabetes-ml-api:${IMAGE_TAG} ."
            }
        }

        stage('Push to Account 1 ECR') {
            steps {
                sh """
                    aws ecr get-login-password --region ${AWS_REGION} \
                      | docker login --username AWS --password-stdin ${ECR_BASE}

                    docker tag diabetes-ml-api:${IMAGE_TAG} ${ML_API_REPO}:latest

                    docker push ${ML_API_REPO}:latest

                    echo "Pushed images with tag: ${IMAGE_TAG}"
                """
            }
        }

        stage('Deploy to Account 2 Production ECS') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-prod-credentials'
                ]]) {
                    sh """
                        # Authenticate prod account with Account 1 ECR
                        # (possible because of the cross-account ECR resource policy)
                        aws ecr get-login-password --region ${AWS_REGION} \
                          | docker login --username AWS --password-stdin ${ECR_BASE}

                        # Update ML API service with new image
                        aws ecs update-service \
                          --cluster ${ECS_CLUSTER} \
                          --service ${ML_API_SERVICE} \
                          --force-new-deployment \
                          --region ${AWS_REGION}

                        # Wait for services to stabilize (max 5 min)
                        aws ecs wait services-stable \
                          --cluster ${ECS_CLUSTER} \
                          --services ${ML_API_SERVICE}  \
                          --region ${AWS_REGION}

                        echo "Deployment to production COMPLETE — version ${IMAGE_TAG}"
                    """
                }
            }
        }
    }

    post {
        success {
            echo "Diabetes ML app version ${IMAGE_TAG} deployed to production"
        }
        failure {
            echo "Deployment FAILED — ECS circuit breaker will auto-rollback"
        }
        always {
            sh "docker rmi diabetes-ml-api:${IMAGE_TAG}  || true"
            cleanWs()
        }
    }
}