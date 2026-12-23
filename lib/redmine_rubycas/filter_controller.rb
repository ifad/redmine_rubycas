require 'delegate'

module RedmineRubycas
  # RubyCAS redirects to the configured CAS endpoints without Rails 7's
  # allow_other_host option. Limit that permission to the filter's redirects.
  class FilterController < SimpleDelegator
    def redirect_to(url)
      __getobj__.redirect_to(url, allow_other_host: true)
    end
  end
end
