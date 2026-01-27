# Enable Hirb in Rails console for better ActiveRecord output
if defined?(Rails::Console)
  require 'hirb'
  Hirb.enable
end
