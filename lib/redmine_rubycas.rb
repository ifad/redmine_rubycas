require 'casclient'
require 'casclient/frameworks/rails/filter'

module RedmineRubycas
  extend self

  def plugin
    Redmine::Plugin.find(:redmine_rubycas)
  end

  def settings
    saved = Setting.plugin_redmine_rubycas if Setting.table_exists?
    plugin.settings[:default].with_indifferent_access.merge(saved || {})
  end

  def setting(name)
    settings[name]
  end

  def flag?(name)
    setting(name).to_s == 'true'
  end

  def enabled?
    flag?(:enabled)
  end

  def configure!
    return unless enabled?

    config = settings
    CASClient::Frameworks::Rails::Filter.configure(
      cas_base_url: config[:base_url],
      login_url: config[:login_url].presence,
      logout_url: config[:logout_url].presence,
      validate_url: config[:validate_url].presence,
      username_session_key: config[:username_session_key],
      extra_attributes_session_key: config[:extra_attributes_session_key],
      logger: Rails.logger
    )
  end

  def extra_attributes_map
    setting(:auto_user_attributes_map).to_s.scan(/(\w+)=(\w+)/).to_h { |attr, key| [key, attr] }
  end

  def user_extra_attributes_from_session(session)
    extra_attributes = session[setting(:extra_attributes_session_key)] || {}
    map = extra_attributes_map
    extra_attributes.each_with_object({}) do |(key, value), attrs|
      attr = map[key.to_s]
      # Redmine stores mail in an associated EmailAddress.
      next unless attr && (attr == 'mail' || User.attribute_method?(attr))

      attrs[attr] = value.is_a?(Array) ? value.first : value
    end
  end
end
