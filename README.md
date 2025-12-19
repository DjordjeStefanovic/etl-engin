# ETLEnGin

This application was generated using JHipster 9.0.0-beta.0, you can find documentation and help at [https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0](https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0).

## Project Structure

Node is required for generation and recommended for development. `package.json` is always generated for a better development experience with prettier, commit hooks, scripts and so on.

In the project root, JHipster generates configuration files for tools like git, prettier, eslint, husky, and others that are well known and you can find references in the web.

`/src/*` structure follows default Java structure.

- `.yo-rc.json` - Yeoman configuration file
  JHipster configuration is stored in this file at `generator-jhipster` key. You may find `generator-jhipster-*` for specific blueprints configuration.
- `.yo-resolve` (optional) - Yeoman conflict resolver
  Allows to use a specific action when conflicts are found skipping prompts for files that matches a pattern. Each line should match `[pattern] [action]` with pattern been a [Minimatch](https://github.com/isaacs/minimatch#minimatch) pattern and action been one of skip (default if omitted) or force. Lines starting with `#` are considered comments and are ignored.
- `.jhipster/*.json` - JHipster entity configuration files

- `npmw` - wrapper to use locally installed npm.
  JHipster installs Node and npm locally using the build tool by default. This wrapper makes sure npm is installed locally and uses it avoiding some differences different versions can cause. By using `./npmw` instead of the traditional `npm` you can configure a Node-less environment to develop or test your application.
- `/src/main/docker` - Docker configurations for the application and services that the application depends on

## Development

### Doing API-First development using openapi-generator-cli

[OpenAPI-Generator]() is configured for this application. You can generate API code from the `src/main/resources/swagger/api.yml` definition file by running:

```bash
./mvnw generate-sources
```

Then implements the generated delegate classes with `@Service` classes.

To edit the `api.yml` definition file, you can use a tool such as [Swagger-Editor](). Start a local instance of the swagger-editor using docker by running: `docker compose -f src/main/docker/swagger-editor.yml up -d`. The editor will then be reachable at [http://localhost:7742](http://localhost:7742).

Refer to [Doing API-First development][] for more details.
The build system will install automatically the recommended version of Node and npm.

We provide a wrapper to launch npm.
You will only need to run this command when dependencies change in [package.json](package.json).

```
./npmw install
```

We use npm scripts and [Webpack][] as our build system.

If you are using redis as a cache, you will have to launch a cache server.
To start your cache server, run:

```
docker compose -f src/main/docker/redis.yml up -d
```

The cache can also be turned off by adding to the application yaml:

```yaml
spring:
  cache:
    type: none
```

See [here](https://docs.spring.io/spring-boot/reference/io/caching.html#io.caching.provider.none) for details.

**WARNING**: If you're using the second level Hibernate cache and disabling the Spring cache, you have to disable the second level Hibernate cache as well since they are using
the same CacheManager.

Run the following commands in two separate terminals to create a blissful development experience where your browser
auto-refreshes when files change on your hard drive.

```
./npmw backend:start
./npmw start
```

Npm is also used to manage CSS and JavaScript dependencies used in this application. You can upgrade dependencies by
specifying a newer version in [package.json](package.json). You can also run `./npmw update` and `./npmw install` to manage dependencies.
Add the `help` flag on any command to see how you can use it. For example, `./npmw help update`.

The `./npmw run` command will list all the scripts available to run for this project.

### PWA Support

JHipster ships with PWA (Progressive Web App) support, and it's turned off by default. One of the main components of a PWA is a service worker.

The service worker initialization code is commented out by default. To enable it, uncomment the following code in `src/main/webapp/index.html`:

```html
<script>
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('./service-worker.js').then(function () {
      console.log('Service Worker Registered');
    });
  }
</script>
```

Note: [Workbox](https://developer.chrome.com/docs/workbox) powers JHipster's service worker. It dynamically generates the `service-worker.js` file.

### Managing dependencies

For example, to add [Leaflet][] library as a runtime dependency of your application, you would run the following command:

```
./npmw install --save --save-exact leaflet
```

To benefit from TypeScript type definitions from [DefinitelyTyped][] repository in development, you would run the following command:

```
./npmw install --save-dev --save-exact @types/leaflet
```

Then you would import the JS and CSS files specified in library's installation instructions so that [Webpack][] knows about them:
Note: There are still a few other things remaining to do for Leaflet that we won't detail here.

For further instructions on how to develop with JHipster, have a look at [Using JHipster in development][].

## Building for production

### Packaging as jar

To build the final jar and optimize the ETLEnGin application for production, run:

```
./mvnw -Pprod clean verify
```

This will concatenate and minify the client CSS and JavaScript files. It will also modify `index.html` so it references these new files.
To ensure everything worked, run:

```
java -jar target/*.jar
```

Then navigate to [http://localhost:8077](http://localhost:8077) in your browser.

Refer to [Using JHipster in production][] for more details.

### Packaging as war

To package your application as a war in order to deploy it to an application server, run:

```
./mvnw -Pprod,war clean verify
```

### JHipster Control Center

JHipster Control Center can help you manage and control your application(s). You can start a local control center server (accessible on http://localhost:7419) with:

```
docker compose -f src/main/docker/jhipster-control-center.yml up
```

## Testing

### Spring Boot tests

To launch your application's tests, run:

```
./mvnw verify
```

### Client tests

Unit tests are run by [Jest][]. They're located near components and can be run with:

```
./npmw test
```

## Others

### Code quality using Sonar

Sonar is used to analyse code quality. You can start a local Sonar server (accessible on http://localhost:9001) with:

```
docker compose -f src/main/docker/sonar.yml up -d
```

Note: we have turned off forced authentication redirect for UI in [src/main/docker/sonar.yml](src/main/docker/sonar.yml) for out of the box experience while trying out SonarQube, for real use cases turn it back on.

You can run a Sonar analysis with using the [sonar-scanner](https://docs.sonarqube.org/display/SCAN/Analyzing+with+SonarQube+Scanner) or by using the maven plugin.

Then, run a Sonar analysis:

```
./mvnw -Pprod clean verify sonar:sonar -Dsonar.login=admin -Dsonar.password=admin
```

If you need to re-run the Sonar phase, please be sure to specify at least the `initialize` phase since Sonar properties are loaded from the sonar-project.properties file.

```
./mvnw initialize sonar:sonar -Dsonar.login=admin -Dsonar.password=admin
```

Additionally, Instead of passing `sonar.password` and `sonar.login` as CLI arguments, these parameters can be configured from [sonar-project.properties](sonar-project.properties) as shown below:

```
sonar.login=admin
sonar.password=admin
```

For more information, refer to the [Code quality page][].

### Docker Compose support

JHipster generates a number of Docker Compose configuration files in the [src/main/docker/](src/main/docker/) folder to launch required third party services.

For example, to start required services in Docker containers, run:

```
docker compose -f src/main/docker/services.yml up -d
```

To stop and remove the containers, run:

```
docker compose -f src/main/docker/services.yml down
```

[Spring Docker Compose Integration](https://docs.spring.io/spring-boot/reference/features/dev-services.html) is enabled by default. It's possible to disable it in application.yml:

```yaml
spring:
  ...
  docker:
    compose:
      enabled: false
```

You can also fully dockerize your application and all the services that it depends on.
To achieve this, first build a Docker image of your app by running:

```sh
npm run java:docker
```

Or build an arm64 Docker image when using an arm64 processor os like MacOS with M1 processor family running:

```sh
npm run java:docker:arm64
```

Then run:

```sh
docker compose -f src/main/docker/app.yml up -d
```

For more information refer to [Using Docker and Docker-Compose][], this page also contains information on the Docker Compose sub-generator (`jhipster docker-compose`), which is able to generate Docker configurations for one or several JHipster applications.

## AWS Deployment

### Prerequisites

Before deploying to AWS, ensure you have:

1. **AWS CLI** configured with appropriate credentials (`aws configure`)
2. **Terraform** (>= 1.6) and **Terragrunt** (>= 0.54) installed
3. An **existing VPC** with public and private subnets
4. An **EC2 key pair** for SSH access
5. A **PostgreSQL RDS instance** (or plan to create one)
6. An **S3 bucket** for storing application JARs and Terraform state

### Infrastructure Setup

The infrastructure is defined using Terraform modules and managed with Terragrunt. Configuration files are in `terraform/` and `terragrunt/` directories.

#### 1. Configure Environment Variables

Update `terragrunt/prod/env.hcl` with your AWS infrastructure details:

```hcl
vpc_id             = "vpc-xxxxxxxxxxxxx"
private_subnet_ids = ["subnet-xxxxxxxxxxxxx", "subnet-yyyyyyyyyyyyy"]
public_subnet_ids  = ["subnet-zzzzzzzzzzzzz", "subnet-aaaaaaaaaaaaaa"]
ami_id             = "ami-xxxxxxxxxxxxx"  # Amazon Linux 2023 with Java
key_name           = "etl-en-gin-prod"
alarm_email        = "your-email@example.com"
```

#### 2. Create Required AWS Resources

First, create the S3 bucket and DynamoDB table for Terraform state:

```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://etl-en-gin-terraform-state-$(aws sts get-caller-identity --query Account --output text)

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket etl-en-gin-terraform-state-$(aws sts get-caller-identity --query Account --output text) \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name etl-en-gin-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

#### 3. Deploy Infrastructure

Deploy all components (Redis, EC2/ASG, Monitoring):

```bash
cd terragrunt/prod

# Initialize and preview changes
terragrunt run-all init
terragrunt run-all plan

# Deploy everything
export DB_ENDPOINT="your-rds-endpoint:5432"
export DB_USERNAME="etlengin"
export DB_PASSWORD="your-secure-password"
export JWT_SECRET="your-base64-encoded-jwt-secret"

terragrunt run-all apply
```

Or deploy individual components:

```bash
# Deploy Redis first
cd terragrunt/prod/redis
terragrunt apply

# Deploy EC2/ASG (depends on Redis)
cd ../ec2
terragrunt apply

# Deploy monitoring
cd ../monitoring
terragrunt apply
```

#### 4. Note the Outputs

After deployment, note important outputs:

```bash
cd terragrunt/prod/ec2
terragrunt output
```

You'll see:

- **ALB DNS name** - Your application URL
- **ASG name** - For deployments
- **Security group IDs** - For troubleshooting

### Application Deployment

#### Option 1: Automated Deployment Script

Use the provided deployment script:

```bash
# Create S3 bucket for application JARs
aws s3 mb s3://etl-en-gin-deployments

# Run deployment
export AWS_REGION="us-east-1"
export ENVIRONMENT="prod"
bash scripts/deploy-aws.sh
```

The script will:

1. Build the production JAR
2. Upload to S3
3. Deploy to all EC2 instances via AWS Systems Manager
4. Verify health checks

#### Option 2: Manual Deployment

```bash
# Build production JAR
./mvnw -Pprod clean verify

# Upload to S3
aws s3 cp target/etl-en-gin-0.0.1-SNAPSHOT.jar \
  s3://etl-en-gin-deployments/etl-en-gin/prod/etl-en-gin.jar

# SSH to an instance and download
ssh -i ~/.ssh/etl-en-gin-prod.pem ec2-user@<instance-ip>
aws s3 cp s3://etl-en-gin-deployments/etl-en-gin/prod/etl-en-gin.jar /opt/etl-en-gin/
sudo systemctl restart etl-en-gin
```

### Environment Configuration

The application uses environment variables in production:

- **SPRING_DATASOURCE_URL** - PostgreSQL connection string
- **SPRING_DATASOURCE_USERNAME** - Database username
- **SPRING_DATASOURCE_PASSWORD** - Database password
- **REDIS_SERVER** - Redis connection string (format: `redis://hostname:port`)
- **JWT_SECRET** - Base64-encoded JWT secret
- **SERVER_PORT** - Application port (default: 8077)

These are configured in the EC2 user data script (`terraform/modules/ec2/user_data.sh`).

### Monitoring and Alarms

CloudWatch alarms are configured for:

- **CPU Utilization** (threshold: 80%)
- **Memory Usage** (threshold: 85%)
- **Disk Usage** (threshold: 90%)
- **5XX Error Rate** (threshold: 10 errors/minute)
- **Response Time** (threshold: 2 seconds)
- **Unhealthy Hosts**

View metrics in the CloudWatch Dashboard: `etl-en-gin-prod`

Alarms send notifications to the email configured in `env.hcl`.

### Accessing the Application

```bash
# Get ALB DNS name
ALB_DNS=$(aws elbv2 describe-load-balancers \
  --names "etl-en-gin-prod-alb" \
  --query "LoadBalancers[0].DNSName" \
  --output text)

echo "Application URL: http://${ALB_DNS}"

# Check health
curl http://${ALB_DNS}/management/health
```

### Scaling

Auto Scaling is configured with:

- **Min instances**: 2
- **Max instances**: 4
- **Scaling triggers**: CPU > 70% or Request Count > 1000/target

To manually adjust:

```bash
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name etl-en-gin-prod-asg \
  --desired-capacity 3
```

### Logs

Application logs are sent to CloudWatch Logs:

```bash
# View application logs
aws logs tail /aws/ec2/etl-en-gin/prod/application --follow

# View error logs
aws logs tail /aws/ec2/etl-en-gin/prod/error --follow
```

### Troubleshooting

**Application won't start:**

```bash
# SSH to instance
ssh -i ~/.ssh/etl-en-gin-prod.pem ec2-user@<instance-ip>

# Check service status
sudo systemctl status etl-en-gin

# View logs
sudo journalctl -u etl-en-gin -f
```

**Health check failing:**

- Verify security groups allow traffic from ALB
- Check database connectivity
- Verify Redis endpoint is accessible
- Review CloudWatch logs

**Update Infrastructure:**

```bash
cd terragrunt/prod
terragrunt run-all plan
terragrunt run-all apply
```

**Destroy Infrastructure:**

```bash
cd terragrunt/prod
terragrunt run-all destroy
```

## Continuous Integration (optional)

To configure CI for your project, run the ci-cd sub-generator (`jhipster ci-cd`), this will let you generate configuration files for a number of Continuous Integration systems. Consult the [Setting up Continuous Integration][] page for more information.

[JHipster Homepage and latest documentation]: https://www.jhipster.tech/
[JHipster 9.0.0-beta.0 archive]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0
[Using JHipster in development]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/development/
[Using Docker and Docker-Compose]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/docker-compose
[Using JHipster in production]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/production/
[Running tests page]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/running-tests/
[Code quality page]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/code-quality/
[Setting up Continuous Integration]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/setting-up-ci/
[Node.js]: https://nodejs.org/
[NPM]: https://www.npmjs.com/
[OpenAPI-Generator]: https://openapi-generator.tech
[Swagger-Editor]: https://editor.swagger.io
[Doing API-First development]: https://www.jhipster.tech/documentation-archive/v9.0.0-beta.0/doing-api-first-development/
[Webpack]: https://webpack.js.org/
[BrowserSync]: https://www.browsersync.io/
[Jest]: https://jestjs.io
[Leaflet]: https://leafletjs.com/
[DefinitelyTyped]: https://definitelytyped.org/
