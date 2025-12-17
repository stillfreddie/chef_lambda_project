# Install CloudWatch Agent dependencies first
apt_update 'update' do
  action :periodic
  frequency 86400
end

# Download and install CloudWatch Agent .deb package
remote_file '/tmp/amazon-cloudwatch-agent.deb' do
  source 'https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb'
  not_if { ::File.exist?('/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl') }
end

dpkg_package 'amazon-cloudwatch-agent' do
  source '/tmp/amazon-cloudwatch-agent.deb'
  action :install
  not_if { ::File.exist?('/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl') }
end

# ✅ FIXED: JSON template with METRICS + LOGS!
template '/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json' do
  source 'amazon-cloudwatch-agent.json.erb'
  owner 'root'
  group 'root'
  mode '0644'
  variables(
    hostname: node['hostname']
  )
  notifies :run, 'execute[start_cloudwatch]', :immediately
end

# ✅ FIXED: Use JSON config path
execute 'start_cloudwatch' do
  command '/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json'
  action :nothing
  notifies :enable, 'service[amazon-cloudwatch-agent]', :delayed
end

service 'amazon-cloudwatch-agent' do
  action [:enable, :start]
  supports :status => true, :restart => true
end

# Cleanup temp deb file
file '/tmp/amazon-cloudwatch-agent.deb' do
  action :delete
end