class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  # Use custom layout for Devise controllers
  layout :layout_by_resource
  
  protected
  
  # Redirect after sign in
  def after_sign_in_path_for(resource)
    dashboard_path
  end
  
  # Redirect after sign out
  def after_sign_out_path_for(resource_or_scope)
    root_path
  end
  
  private
  
  def layout_by_resource
    if devise_controller?
      "devise"
    else
      "application"
    end
  end
end
