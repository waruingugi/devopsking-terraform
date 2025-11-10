# A tutorial from:
# https://dev.to/devopsking/the-ultimate-terraform-tutorial-from-beginner-to-advanced-2024-guide-3n1o

provider "aws" {
    region = "us-west-2"
}


resource "aws_instance" "example" {
    ami = "ami-0c55b159cbfafe1f0"
    instance_type = "t2.micro"

    tags = {
        Name = "terraform-example"
    }
}

# RESOURCES
# - Represent infrastructure you want to create, update or manage
resource "aws_instance" "web" {
    ami = "ai-a1b2c3d4"
    instance_type = "t2.micro"

    tags = {
        Name = "HelloWorld"
    }
}

# DATA SOURCES
# - Enable Terraform to fetch and utilize information defined outside of Terraform
# - Useful for referencing existing infrastructure components
data "aws_amin" "ubuntu" {
    most_recent = true

    filter {
        name = "name"
        values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
    }

    filter {
        name = "virtualization-type"
        values = ["hvm"]
    }

    owners = ["0999720109477"]
}


# INPUT VARIABLES
# - Allow parameterization of Terraform configurations
# - Enable reusability and flexibility across without altering the codebase
variable "instance_type" {
    description = "The type of EC2 instance to launch"
    type = string
    default = "t2.micro"
}


# OUTPUT VARIABLES
# - They act as return values, allowing you to access resource attributes after deployment
output "instance_ip_addr" {
    value = aws_instance.server.private_ip
    description = "The private IP address of the main server instance."
}


# MODULES
# - They are reusable, self-contained packages of Terraform configurations that
# manage a specific aspect of your infrastructure
# - They promote code organization, reusability, and maintainability
# - Facilitates collaboration across teams
# - Simplifies complex infrastructure setups
module "vpc" {
    source = "terraform-aws-modules/vpc/aws"
    version ="2.77.0"

    name = "my-vpc"
    cidr = "10.0.0.0/16"

    azs = ["us-west-2a", "us-west-2b", "us_west-2c"]
    private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.103.0/24"]
    public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

    enable_nat_gateway = true
    enable_vpn_gateway = true

    tags {
        Terraform = "true"
        Environment = "dev"

    }
}

# Remote State Configuration utilizing S3
# - Enhanced security and reliability
# - Facilitates team collaboration
# - Prevents state file corruption and conflicts
terraform {
    backend "s3" {
        bucket = "mybucket"
        key = "path/to/my/key"
        region = "us-east-1"
    }
}


# FUNCTIONS AND EXPRESSIONS
# - `formatdate`: formats the current timestamp into a humamn-readable string
# - `timestamp`: retrieves the current timestamp in UTC format
locals {
    current_time = formatdate("SS MMM YYYY hh:mm ZZZ", timestamp())
}

output "current_time" {
    value = local.current_time
    description = "The formatted current timestamp"
}

# BASIC COMMANDS
/*
terraform init - Initializes a Terraform working directory

terraform plan - Creates an execution plan, showing what actions Terraform will take to reach the desired state

terraform apply - Applies the changes required to reach the desired state of the configuration

terraform destroy - Destroys the infrastructure managed by Terraform

*/

# STATE MANAGEMENT COMMANDS
/*
terraform show - Displays the current state or a saved plan

terraform state list - Lists all resources in the current state file

terraform state mv - Moves an item in the state file

terraform state rm - Removes items from the state file
*/


# WORKSPACE COMMANDS
# - Workspaces allow you to manage multiple states for a single configuration, enabling
# environment separation like dev, staging, and production
/*
terraform workspace new <workspace_name> - Creates a new workspace

terraform workspace select <workspace_name> - Switches to the specified workspace

terraform workspace list - Lists all existing workspaces

terraform workspace delete <workspace_name> - Deletes the specified workspace
*/


# CONSOLE AND FORMAT COMMANDS
/*
terraform console - Opens an interactive console for evaluating expressions and inspecting state

terraform fmt - Formats Terraform configuration files to a canonical format ensuring consistency

*/

# DEBUGGING AND TROUBLESHOOTING
/*
terraform validate - Validates the configuration files for syntax and internal consistency

terraform graph - Generates a visual representation of the configuration's resource dependencies

export TF_LOG=<LOG_LEVEL> - Sets the logging level for debugging (e.g., TRACE, DEBUG, INFO, WARN, ERROR)

*/


# SETTING UP HCP Terraform
# - Workspaces in HCP Terraform provide isolated environments for managing infrastructure
# - Each workspace has its own state file, allowing for separation of environments like dev, staging, and production
terraform {
    cloud {
        organization = "my-organization"

        workspaces {
            name = "my-workspace-name"
        }
    }
}


# Access state data in other workspaces
data "terraform_remote_state" "vpc" {
    backed = "remote"
    config = {
        organization = "your-org-name"
        workspaces = {
            name = "vpc-production"
        }
    }
}


# PROVIDERS
# - Providers are plugins that enable Terraform to interact with various cloud providers and services
# - They define the resources and data sources available for managing infrastructure
# - Examples include AWS, Azure, Google Cloud, and many others

provider "aws" {
    alias = "west"
    region = "us-west-2"
}

provider "aws" {
    alias = "east"
    region = "us-east-1"
}

resource "aws_instance" "west_instance" {
    provider = aws.west
 }


 resource "aws_instance" "east_instance" {
     provider = aws.east
 }


# PROVIDER VERSIONING
# - Specifying provider versions ensures compatibility and stability in your Terraform configurations
terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 4.0"
        }
    }
}

# REAL WORLD EXAMPLES
# EXAMPLE 1: MULTI-TIER WEB APPLICATION DEPLOYMENT
# This example demonstrates how to use Terraform to deploy a scalable, multi-tier web application on AWS.
# This example sets up a VPC with public and private subnets, preparing the groundwork for a
# scalable application with web servers in public subnets and a database in a private subnet

# ===========================================================================
# Define VPC
resource "aws_vpc" "main" {
    cidr_block = "10.0.0.0/16"

    tags = {
        Name = "Main VPC"
    }
}


# Create public and private subnets
resource "aws_subnet" "public" {
    count = 2
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.${count.index}.0/24"
    availability_zone = data.aws_availability_zones.available.names[count.index]

    tags = {
        Name = "Public Subnet ${count.index + 1}"
    }
}


resource "aws_subnet" "private" {
    count = 2
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.${count.index + 10}.0/24"
    availability_zone = data.aws_availability_zones.available.names[count.index]}

    tags = {
        Name = "Private Subnet ${count.index + 1}"
    }
}

# ======================================================================================

# Define security groups, load balancers, EC2 instances, and RDS database
# (Additional resources would be define here)

# EXAMPLE 2: MULTI-CLOUD KUBERNETES CLUSTER
# This example shows how to create a kubernetes cluster that spans across multiple cloud providers for high availability_zone
# THis example creates kubernetes clusters on both AWS and Gooogle Cloud, demonstrating Terraform's multi-cloud capabilities.

# ================================================================================
# AWS Provider
provider "aws" {
    region = "us-west-2"
}

# Google Cloud Provider
provider "google" {
    project = "my-project-id"
    region = "us-central1"
}


# Kubernetes Cluster on AWS
resource "aws_eks_cluster" "aws_cluster" {
    name = "aws-eks-cluster"
    role_arn = aws_iam_role.eks_cluster.role_arn

    vpc_config {
        subnet_ids = aws_subnet.eks_subnet[*].id
    }
}

# Kubernetes Cluster on Google Cloud
resource "google_container_cluster" "gke_cluster" {
    name = "gke-cluster"
    location = "us-central1"

    remove_default_node_pool = true
    initial_node_count = 1
}

# Output kubernetes config for both clusters
output "aws_kubeconfig" {
    value = aws_eks_cluster.aws_cluster.kubeconfig
}

output "gke_kubeconfig" {
    value = google_container_cluster.gke_cluster.master_auth[0].cluster_ca_certificate
}

# =================================================================================

# COMMON PITFALLS AND TROUBLESHOOTING
# STATE FILE CONLFICTS
# Issue: multiple team members modifying infrastructure simultaneously
# Solution: Use remote state with state locking (e.g., S3 with DynamoDB for AWS)

terrafrom {
    backend "s3" {
        bucket = "my-terraform-state"
        key = "prod/terraform.tfstate"
        region = "us-west-2"
        dynamodb_table = "terraform-locks"
        encrypt = true
    }
}

# =================================================================================

# RESOURCE DEPENDENCY ISSUES
# Issue: Resources are created in the wring order
# Solution: Use `depends_on` attribute or reference attributes of dependent resources.

resource "aws_instance" "app_server" {
    ami = "ami-0c55b159cbfafe1f0"
    instance_type = "t2.micro"}

    depends_on = [aws_db_instance.database]
}


# =================================================================================

# HARDCODED CREDENTIALS
# Issue: Sensitive data exposed in  version control
# SolutionL Use environment variables or secret management systems
provider "aws" {
    region = var.region
    access_key = var.aws_access_key
    secret_key = var.aws_secret_key

}

# Then set these variables using environment variables
export TF_VAR_aws_access_key=YOUR_ACCESS_KEY
export TF_VAR_aws_secret_key=YOUR_SECRET

# =================================================================================


# BEST PRACTICES FOR LARGE SCALE DEPLOYMENTS
# USE WORKSPACES
terraform workspace new prod
terraform workspace select prod
terraform apply

# IMPLEMENT MODULAR DESIGN
module "vpc" {
    source = "./modules/vpc"
    cidr = "10.0.0.1/16"
}

module "ec2_cluster" {
    source = "./modules/ec2_cluster"
    vpc_id = module.vps.vpc_id
    instance_count = 5
}




