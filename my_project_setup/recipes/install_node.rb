bash 'add_nodesource_repo' do
  code <<-EOH
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo bash -
  EOH
  not_if { ::File.exist?('/etc/apt/sources.list.d/nodesource.list') }
end

package 'nodejs' do
  action :install
end