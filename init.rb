Redmine::Plugin.register :redmine_rubycas do
  name 'Redmine RubyCAS plugin'
  author 'Brandon Aaron'
  description 'Integrates Redmine with the RubyCAS client.'
  version '0.1.0'
  url 'https://github.com/brandonaaron/redmine_rubycas'
  author_url 'http://brandonaaron.net/'

  requires_redmine :version_or_higher => '5.0.0'

  menu(:account_menu, :login_without_cas, { :controller => "account", :action => "login_without_cas" },
    :caption => :login_without_cas, :after => :login,
    :if => Proc.new { RedmineRubycas.enabled? && RedmineRubycas.flag?(:maintain_standard_login) && !User.current.logged? })

  settings(:partial => 'settings/redmine_rubycas_settings', :default => {
    # plugin settings
    :enabled => false,
    :maintain_standard_login => true,
    :auto_create_users => false,
    :auto_update_users => false,
    :auto_user_attributes_map => 'firstname=firstName&lastname=lastName&mail=mail',
    :logout_of_cas_on_logout => true,
    # cas client config settings
    :base_url => "https://cas.example.org",
    :login_url => nil,
    :logout_url => nil,
    :validate_url => nil,
    :username_session_key => 'cas_user',
    :extra_attributes_session_key => 'cas_extra_attributes'
  })
end

# Redmine runs plugin initializers in its Rails prepare callback.
AccountController.prepend(RedmineRubycas::AccountControllerPatch)
Setting.include(RedmineRubycas::SettingModelPatch)
RedmineRubycas.configure!
