pipeline {
  agent any

  parameters {
    string(name: 'BOARD_IP', defaultValue: '10.138.219.131', description: 'Target board IP address')
    string(name: 'HARDWARE_SERVICE', defaultValue: 'http://hardware-service:8000', description: 'Hardware service URL')
    string(name: 'OUTPUT_DIR', defaultValue: 'robot-results', description: 'Robot output directory')
  }

  environment {
    PY_IMAGE = 'python:3.11-slim'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Run Robot Tests (Docker)') {
      steps {
        script {
          docker.image(env.PY_IMAGE).inside('--network host') {
            sh '''
            set -euo pipefail
            pip install --no-cache-dir robotframework robotframework-sshlibrary robotframework-requests
            mkdir -p "${OUTPUT_DIR}"
            # Run tests; keep exit code so pipeline continues to post actions
            robot --outputdir "${OUTPUT_DIR}" --variable BOARD_IP:${params.BOARD_IP} --variable HARDWARE_SERVICE:${params.HARDWARE_SERVICE} test-suites/ || true
            # Convert Robot output to xUnit for Jenkins JUnit publishing
            rebot --outputdir "${OUTPUT_DIR}" --report NONE --log NONE --xunit "${OUTPUT_DIR}/output-xunit.xml" "${OUTPUT_DIR}/output.xml" || true
            '''
          }
        }
      }
    }

    stage('Publish Results') {
      steps {
        archiveArtifacts artifacts: "${params.OUTPUT_DIR}/**", allowEmptyArchive: true
        junit allowEmptyResults: true, testResults: "${params.OUTPUT_DIR}/*-xunit.xml"
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: "${params.OUTPUT_DIR}/**", allowEmptyArchive: true
    }
    success {
      echo 'Robot tests completed successfully.'
    }
    failure {
      echo 'One or more Robot tests failed; check the archived results.'
    }
  }
}
