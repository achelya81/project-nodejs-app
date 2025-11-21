# Jenkins Pipeline Tests

## Node.js Code Validation Tests
- **Package.json Existence** - Verifies that package.json file exists in the repository root
- **Installing Production Dependencies** - Installs all production dependencies using npm to ensure the application can run
- **Validating JavaScript Syntax** - Checks JavaScript syntax of the main application file for errors
- **Running NPM Test Suite** - Executes npm test if a test script is defined in package.json


## Docker Image Validation Tests
- **Authenticating to ECR** - Verifies that the pipeline can successfully authenticate to AWS Elastic Container Registry
- **Pulling Docker Image from ECR** - Confirms that the built Docker image can be pulled from ECR without errors
- **Inspecting Docker Image** - Validates the Docker image metadata and checks the image size
- **Starting Container from Image** - Tests that a container can be started from the image and runs without crashing


