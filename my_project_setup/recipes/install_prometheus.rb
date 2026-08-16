prom_version   = '3.7.3'
tarball_path   = "/tmp/prometheus-#{prom_version}.linux-amd64.tar.gz"
extract_folder = "/tmp/prometheus-#{prom_version}.linux-amd64"

remote_file tarball_path do
  source "https://github.com/prometheus/prometheus/releases/download/v#{prom_version}/prometheus-#{prom_version}.linux-amd64.tar.gz"
  action :create
end

group 'prometheus' do
  action :create
end

user 'prometheus' do
  system true
  shell '/bin/false'
  home '/var/lib/prometheus'
  group 'prometheus'
end

directory '/etc/prometheus' do
  owner 'prometheus'
  group 'prometheus'
  mode '0755'
end

directory '/var/lib/prometheus' do
  owner 'prometheus'
  group 'prometheus'
  mode '0755'
end

execute 'extract_prometheus' do
  command "tar -xzf #{tarball_path} -C /tmp"
  not_if { ::File.exist?('/usr/local/bin/prometheus') }
end

%w(prometheus promtool).each do |bin|
  execute "install_#{bin}" do
    command "cp #{extract_folder}/#{bin} /usr/local/bin/"
    not_if { ::File.exist?("/usr/local/bin/#{bin}") }
  end
end

directory '/etc/prometheus/consoles' do
  owner 'prometheus'
  group 'prometheus'
  mode '0755'
  action :create
end

directory '/etc/prometheus/console_libraries' do
  owner 'prometheus'
  group 'prometheus'
  mode '0755'
  action :create
end

execute 'copy_prometheus_consoles' do
  command "cp -r #{extract_folder}/consoles #{extract_folder}/console_libraries /etc/prometheus/"
  not_if { ::File.exist?('/etc/prometheus/consoles/index.html.example') }
end

template '/etc/prometheus/prometheus.yml' do
  source 'prometheus.yml.erb'
  owner 'prometheus'
  group 'prometheus'
  mode '0644'
  variables(
    prometheus_bind: '0.0.0.0',
    prometheus_port: 9090
  )
  notifies :restart, 'service[prometheus]', :immediately
end

file '/etc/systemd/system/prometheus.service' do
  content <<-EOF
[Unit]
Description=Prometheus Service
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
  --config.file=/etc/prometheus/prometheus.yml \\
  --storage.tsdb.path=/var/lib/prometheus \\
  --web.console.templates=/etc/prometheus/consoles \\
  --web.console.libraries=/etc/prometheus/console_libraries \\
  --web.listen-address=0.0.0.0:9090
Restart=on-failure

[Install]
WantedBy=multi-user.target
  EOF
  mode '0644'
  notifies :run, 'execute[reload_systemd_prometheus]', :immediately
end

execute 'reload_systemd_prometheus' do
  command 'systemctl daemon-reload'
  action :nothing
end

service 'prometheus' do
  action [:enable, :start]
end