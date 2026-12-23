module RedmineRubycas
  module AccountControllerPatch
    def login
      return super if params[:username].present? || params[:password].present? || !RedmineRubycas.enabled?
      return unless CASClient::Frameworks::Rails::Filter.filter(FilterController.new(self))

      login = session[RedmineRubycas.setting(:username_session_key)]
      user = User.find_by(login: login)

      if user&.active?
        if RedmineRubycas.flag?(:auto_update_users)
          user.update(RedmineRubycas.user_extra_attributes_from_session(session))
        end
        user.update_column :passwd_changed_on, Time.current
        user.update_last_login_on!
        successful_authentication(user)
      elsif user.nil? && RedmineRubycas.flag?(:auto_create_users)
        user = User.new
        user.login = login
        user.attributes = RedmineRubycas.user_extra_attributes_from_session(session)
        user.status = User::STATUS_REGISTERED
        register_automatically(user) { onthefly_creation_failed(user) }
      else
        render_error(message: l(:cas_user_not_found, user: login), status: 401)
      end
    end

    def logout
      return super unless RedmineRubycas.enabled? && RedmineRubycas.flag?(:logout_of_cas_on_logout)

      # Redmine needs the session token before RubyCAS resets the session.
      logout_user
      CASClient::Frameworks::Rails::Filter.logout(FilterController.new(self), home_url)
    end
  end
end
