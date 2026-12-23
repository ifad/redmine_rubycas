require File.expand_path('test/test_helper')

class RedmineRubycasTest < Redmine::ControllerTest
  tests AccountController

  def setup
    User.current = nil
    @controller.stubs(:raise_on_open_redirects).returns(true)
    @settings = {'enabled' => 'true', 'base_url' => 'https://cas.example.org'}
    Setting.plugin_redmine_rubycas = @settings
  end

  def test_redirect_uses_updated_settings
    Setting.plugin_redmine_rubycas = @settings.merge('login_url' => 'https://login.example.org/signin')
    get :login
    assert_redirected_to "https://login.example.org/signin?service=#{CGI.escape(signin_url)}"
  end

  def test_standard_sign_in
    get :login_without_cas
    assert_response :success
    assert_select 'form[action=?] input[name=username]', signin_path
  end

  def test_disabled_plugin_uses_redmine_login
    Setting.plugin_redmine_rubycas = {'enabled' => 'false'}
    get :login
    assert_response :success
    assert_select 'form[action=?] input[name=username]', signin_path
  end

  def test_password_login_uses_redmine
    CASClient::Frameworks::Rails::Filter.expects(:filter).never
    post :login, params: {username: 'jsmith', password: 'jsmith'}
    assert_equal users(:users_002).id, session[:user_id]
  end

  def test_login_updates_existing_user
    Setting.plugin_redmine_rubycas = @settings.merge('auto_update_users' => 'true')
    user = users(:users_002)
    sign_in_with_ticket(user.login)
    assert_equal user.id, session[:user_id]
    user.reload
    assert_equal 'Alex', user.firstname
    assert_equal Time.current, user.last_login_on
    assert_equal Time.current, user.passwd_changed_on
  end

  def test_login_creates_user_with_mapped_attributes
    Setting.plugin_redmine_rubycas = @settings.merge('auto_create_users' => 'true')
    sign_in_with_ticket('newuser')
    user = User.find_by!(login: 'newuser')
    assert_equal user.id, session[:user_id]
    assert_equal 'alex@example.org', user.mail
  end

  def test_unknown_user_is_denied_by_default
    sign_in_with_ticket('newuser')
    assert_response :unauthorized
    assert_nil session[:user_id]
  end

  def test_locked_user_cannot_sign_in_with_auto_creation_enabled
    Setting.plugin_redmine_rubycas = @settings.merge('auto_create_users' => 'true')
    sign_in_with_ticket(users(:users_005).login)
    assert_response :unauthorized
    assert_nil session[:user_id]
  end

  def test_cas_logout
    user = users(:users_002)
    token = user.generate_session_token
    @request.session[:user_id] = user.id
    @request.session[:tk] = token
    post :logout
    assert_nil session[:user_id]
    assert_not User.verify_session_token(user.id, token)
    assert_redirected_to "https://cas.example.org/logout?destination=#{CGI.escape(home_url)}&gateway=true"
  end

  private

  def sign_in_with_ticket(login)
    response = CASClient::ValidationResponse.new(<<~XML)
      <cas:serviceResponse xmlns:cas="http://www.yale.edu/tp/cas">
        <cas:authenticationSuccess>
          <cas:user>#{login}</cas:user>
          <cas:attributes>
            <cas:firstName>Alex</cas:firstName>
            <cas:lastName>Smith</cas:lastName>
            <cas:mail>alex@example.org</cas:mail>
          </cas:attributes>
        </cas:authenticationSuccess>
      </cas:serviceResponse>
    XML
    CASClient::Frameworks::Rails::Filter.client.expects(:request_cas_response).returns(response)
    get :login, params: {ticket: 'ST-example'}
  end
end
