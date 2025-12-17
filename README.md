# Serverless S3 → Lambda → Jira Automation  
## with Chef-Managed EC2 (Nginx, Prometheus, Grafana, CloudWatch, Node Exporter)

This project demonstrates a real-world DevOps automation pipeline that blends configuration management, observability, serverless computing, and ticketing system integration. It replicates workflows used inside modern engineering and SRE teams.



Overview

This pipeline shows how to:

- Use Chef to configure an EC2 instance with:
  - Nginx (port 80)
  - Prometheus (port 9090)
  - Grafana (port 3000)
  - Node Exporter (port 9100)
  - CloudWatch Agent
- Install **Jira manually on EC2 (port 8081)
- Use AWS Lambda (Node.js)** to react to S3 uploads
- Automatically create **Jira issues** when files are uploaded to S3
- Log Lambda activity to **CloudWatch**
- Allow Prometheus to scrape Node Exporter metrics
- Allow Grafana to visualize system metrics
- Tie everything together into an enterprise-style architecture

This project is designed to be **portfolio-ready, interview-ready, and industry-aligned.



Project Folder Structure

chef_lambda_full_project/
├── my_project_setup/               # Chef cookbook
│   ├── metadata.rb
│   ├── files/
│   │   └── sample_index.html       # Landing page for nginx
│   ├── recipes/
│   │   ├── default.rb              # Main recipe
│   │   ├── install_nginx.rb
│   │   ├── install_node.rb
│   │   ├── install_prometheus.rb   # Tarball installer (latest version)
│   │   ├── install_grafana.rb
│   │   ├── install_node_exporter.rb
│   │   └── configure_cloudwatch.rb
│   └── templates/
│       ├── grafana.ini.erb
│       ├── prometheus.yml.erb
└── lambda-jira/
    ├── index.js                   # Lambda handler
    └── package.json               # axios dependency


Please Note:

 Jira installation files exist but are not used because Jira was configured manually during the prerequisite setup.



# High-Level Architecture

 1. Chef prepares the EC2 instance
Chef provisions:
- Nginx → serves a custom landing page  
- Prometheus → scrapes metrics  
- Node Exporter → exposes system metrics  
- Grafana → dashboards  
- CloudWatch Agent → sends logs/metrics to AWS  
- Prometheus config automatically scrapes Node Exporter on localhost:9100  

2. S3 triggers Lambda
When a user uploads a file to S3, Lambda is invoked automatically.

3. Lambda creates Jira issues
Lambda sends a POST request to Jira REST API:

/rest/api/2/issue


The issue includes:
- Summary  
- Description  
- The file uploaded  
- The S3 bucket name  
- Issue type: Task  

4. CloudWatch logs everything
Every Lambda execution is logged.


5. Prometheus + Grafana monitor EC2
- Node Exporter exports Linux metrics  
- Prometheus scrapes them  
- Grafana visualizes the metrics  



 Quick Lambda Packaging

bash
cd lambda-jira
npm install     # installs axios
zip -r lambda-jira.zip *


Upload the zip file to Lambda.

Lambda Handler

index.handler


 Runtime

Node.js 18.x or later


Environment Variables

JIRA_URL          # Example: http://EC2_PUBLIC_IP:8081
JIRA_USER         # Admin username
JIRA_API_TOKEN    # Admin API token or password for demo
JIRA_PROJECT_KEY  # : DEV


 Components Explained

Nginx

- Installed and managed via Chef
- Serves `/var/www/html/index.html` from cookbook files

Prometheus
- Installed via tarball (latest stable release)
- Configured via ERB template
- Scrapes:
  - Node Exporter on port 9100


Grafana
- Installed via apt repo
- Configured via grafana.ini.erb template
- Exposed on port 3000

Node Exporter
- Latest version installed from GitHub Releases
- Exposes Linux metrics on port 9100

CloudWatch Agent
- Installed through apt/yum depending on Ubuntu version
- Sends EC2 logs + metrics to AWS

Lambda + Jira
- Lambda listens for S3 events
- Lambda uses axios to call Jira REST API
- Creates issue automatically with file details


End-to-End Workflow

1. User uploads a file to S3  
2. S3 triggers Lambda automatically  
3. Lambda:
   - Reads event
   - Extracts bucket + key
   - Builds Jira issue payload
   - Sends request to Jira
4. Jira creates issue inside the chosen project  
5. Logs appear in CloudWatch  
6. EC2 is monitored by:
   - Node Exporter
   - Prometheus
   - Grafana



Deployment Summary (Short Form)

1. Deploy Chef Cookbook

scp -i key.pem -r my_project_setup ubuntu@EC2_IP:/home/ubuntu/
ssh -i key.pem ubuntu@EC2_IP
sudo chef-client --local-mode my_project_setup


2. Deploy Lambda
- Zip  
- Upload  
- Set environment vars  
- Add S3 trigger  


3. Validate
- Nginx → http://EC2:80  
- Prometheus → http://EC2:9090  
- Grafana → http://EC2:3000  
- Jira → http://EC2:8081  
- Upload to S3 → Check Jira ticket  
- Check CloudWatch logs  


Notes

- Jira installation was done manually because it requires custom tuning  
- Prometheus and Node Exporter use latest stable versions (tarball method)  
- `.gitignore` ensures sensitive files (*.pem, node_modules, .DS_Store etc) remain private  
- This project demonstrates:
  ✔ Chef configuration management  
  ✔ Observability stack  
  ✔ Serverless automation  
  ✔ Jira integration  
  ✔ CloudWatch logging  
  ✔ Infrastructure as Code patterns  


Final Result

At the end of this project, you now have:

✔ A Chef-provisioned EC2 instance running a complete monitoring stack  
✔ A Lambda automation that creates Jira issues intelligently  
✔ Prometheus scraping metrics and Grafana visualizing them  
✔ CloudWatch capturing serverless logs  
✔ A production-style, enterprise-grade DevOps project  
✔ A powerful portfolio asset  

This is a project worthy of LinkedIn, GitHub portfolio, and DevOps interviews.
