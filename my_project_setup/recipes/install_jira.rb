# NOTE: Simplified placeholder. Adjust to real Jira install steps later.
package 'jira' do
  action :install
end

template '/opt/atlassian/jira/conf/server.xml' do
  source 'jira_server.xml.erb'
  variables(
    jira_bind: '0.0.0.0',
    jira_port: 8081
  )
  action :create
  notifies :restart, 'service[jira]', :immediately
end

service 'jira' do
  action [:enable, :start]
end
