# frozen_string_literal: true

DASHBOARD_PATH = '/online_users'
# Run only through test/run.sh in a disposable official Redmine image.
unless ActiveRecord::Base.connection_db_config.database == 'sqlite/dashboard-test.db' && Project.none?
  abort 'Expected a fresh dashboard test database'
end

def check(condition, message)
  raise message unless condition
end

def visit(session, path, status = 200)
  session.get(path)
  check(session.response.status == status, "#{path} returned #{session.response.status}, expected #{status}")
  Nokogiri::HTML(session.response.body)
end

def login(user, password)
  session = ActionDispatch::Integration::Session.new(Rails.application)
  token = visit(session, '/login').at_css('#login-form input[name=authenticity_token]')['value']
  session.post('/login', params: { username: user.login, password: password, authenticity_token: token })
  check(session.response.redirect?, "Login failed for #{user.login}")
  session
end

def check_menu(session, expected)
  item = visit(session, '/').at_css("#top-menu a[href='#{DASHBOARD_PATH}']")
  check(item&.text&.strip == expected, "Expected menu #{expected.inspect}, got #{item&.text.inspect}")
end

Rails.logger.level = Logger::WARN
Setting.login_required = '0'
Setting.default_language = 'en'
password = SecureRandom.hex(16)
admin = User.find_by_login('admin')
admin.must_change_passwd = false
admin.password = admin.password_confirmation = password
admin.save!
User.current = admin
viewer = User.new(firstname: 'Test', lastname: 'Viewer', mail: 'viewer@example.org', language: 'en')
viewer.login = 'viewer'
viewer.password = viewer.password_confirmation = password
viewer.save!
role = Role.create!(name: 'Dashboard viewer', permissions: [:view_issues], users_visibility: 'members_of_visible_projects')
project = Project.create!(name: 'Visible', identifier: 'visible', is_public: false, trackers: [Tracker.first])
project.enabled_module_names = ['issue_tracking']
Member.create!(project: project, user: viewer, role_ids: [role.id])

other = Project.create!(name: 'Second', identifier: 'second', is_public: false)
other_role = Role.create!(name: 'Other role', permissions: [:view_issues], users_visibility: 'members_of_visible_projects')
Member.create!(project: other, user: viewer, role_ids: [other_role.id])

guest = ActionDispatch::Integration::Session.new(Rails.application)
check_menu(guest, nil)
visit(guest, DASHBOARD_PATH, 302)
session = login(viewer, password)
check_menu(session, nil)
visit(session, DASHBOARD_PATH, 403)
stats = '/online_users/statistics'
visit(session, stats, 403)
token = visit(session, '/').at_css('meta[name=csrf-token]')['content']
session.post('/online_users/heartbeat', params: { current_url: '/issues/456?private=test#section' },
             headers: { 'X-CSRF-Token' => token })
check(session.response.status == 200, 'A signed-in user must be able to send a heartbeat')
check(UserActivity.find_by!(user_id: viewer.id).current_url == '/issues/456', 'Heartbeat saved a query or fragment')
UserActivity.create!(user_id: admin.id, last_seen: Time.current, current_url: '/admin?private=old')

role.add_permission!(:view_users_dashboard)
check_menu(session, 'Online Users')
page = visit(session, DASHBOARD_PATH)
check(page.at_css('#online-users-total-value').text.strip == '1', 'Hidden users were counted')
check(page.at_css('table') && !page.at_css('.online-users-server-card'), 'Viewer dashboard is incorrect')
tables = page.css('.online-users-table-card').text
check(!tables.include?('/issues/456') && !tables.include?('IP address'), 'Viewer received admin fields')
visit(session, stats)
data = JSON.parse(session.response.body)
check(data['online_users'] == 1 && !data.key?('cpu'), 'Statistics exposed private data')

manager = login(admin, password)
check_menu(manager, 'Online Users')
page = visit(manager, DASHBOARD_PATH)
check(page.at_css('.online-users-server-card') && page.css('.online-users-table-card').text.include?('/issues/456'), 'Missing admin fields')
check(!page.css('.online-users-table-card').text.include?('private=old'), 'Legacy URL was not sanitized')
visit(manager, stats)
check(JSON.parse(manager.response.body).key?('cpu'), 'Missing admin statistics')
role.remove_permission!(:view_users_dashboard)
check_menu(session, nil)
visit(session, DASHBOARD_PATH, 403)
visit(session, stats, 403)
puts "Online Users passed on Redmine #{Redmine::VERSION}"
