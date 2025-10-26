# frozen_string_literal: true

Rails.application.configure do
  config.filter_parameters += %i[password token secret]
end
