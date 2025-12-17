package 'nginx' do
  action :install
  not_if 'which nginx'  # Keep this since nginx already exists on EC2
end

cookbook_file '/var/www/html/index.html' do
  source 'sample_index.html'
  owner 'www-data'
  group 'www-data'
  mode '0644'
  action :create
end

service 'nginx' do
  action [:enable, :start]
end