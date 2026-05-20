class ApplicationController < ActionController::API
  include ExceptionHandler
  include Authenticatable
end
