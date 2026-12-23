module RedmineRubycas
  module SettingModelPatch
    extend ActiveSupport::Concern

    included do
      after_save :reconfigure_plugin_redmine_rubycas, if: -> { name == 'plugin_redmine_rubycas' }
    end

    private

    def reconfigure_plugin_redmine_rubycas
      RedmineRubycas.configure!
    end
  end
end
