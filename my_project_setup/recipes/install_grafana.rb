# Add Grafana APT repo (MODERN METHOD)
bash 'add_grafana_repo' do
  code <<-EOH
    sudo apt-get update
    sudo apt-get install -y apt-transport-https software-properties-common wget gnupg
    sudo mkdir -p /etc/apt/keyrings/
    wget -q -O - https://packages.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
    echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://packages.grafana.com/oss/deb stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
    sudo apt-get update
  EOH
  not_if { ::File.exist?('/etc/apt/keyrings/grafana.gpg') }
end

# Install Grafana
package 'grafana' do
  action :install
end

# Apply grafana.ini template
template '/etc/grafana/grafana.ini' do
  source 'grafana.ini.erb'
  variables(
    grafana_bind: '0.0.0.0',
    grafana_port: 3000
  )
  owner 'grafana'
  group 'grafana'
  mode '0644'
  notifies :restart, 'service[grafana-server]', :delayed  # Changed to :delayed
end

# Enable + start service
service 'grafana-server' do
  action [:enable, :start]
end