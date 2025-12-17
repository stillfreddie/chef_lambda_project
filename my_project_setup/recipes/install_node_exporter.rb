# Download Node Exporter
remote_file '/tmp/node_exporter.tar.gz' do
  source 'https://github.com/prometheus/node_exporter/releases/download/v1.10.2/node_exporter-1.10.2.linux-amd64.tar.gz'
  action :create
  not_if { ::File.exist?('/usr/local/bin/node_exporter') }
end

# Extract and install
bash 'extract_node_exporter' do
  code <<-EOH
    tar -xzf /tmp/node_exporter.tar.gz -C /tmp
    sudo install -m 755 /tmp/node_exporter-1.10.2.linux-amd64/node_exporter /usr/local/bin/
    sudo useradd --no-create-home --shell /bin/false node_exporter || true
    rm -rf /tmp/node_exporter-*
  EOH
  not_if { ::File.exist?('/usr/local/bin/node_exporter') }
end

# Systemd service file
file '/etc/systemd/system/node_exporter.service' do
  content <<-EOF
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
ExecStart=/usr/local/bin/node_exporter \\
  --web.listen-address=:9100

[Install]
WantedBy=default.target
  EOF
  owner 'root'
  group 'root'
  mode '0644'
  notifies :run, 'execute[systemctl daemon-reload]', :immediately
end

# Reload systemd
execute 'systemctl daemon-reload' do
  action :nothing
end

# Enable + start service
service 'node_exporter' do
  action [:enable, :start]
end