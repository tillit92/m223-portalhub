# One-click login for the public demo (see render.yaml). Off unless DEMO_LOGIN is
# "true", because it signs people in without a password.
class DemoSessionsController < ApplicationController
  PERSONAS = { "morty" => "morty@portalhub.test", "rick" => "rick@portalhub.test" }.freeze

  allow_unauthenticated_access
  before_action :require_demo_mode
  rate_limit to: 20, within: 3.minutes, with: -> { redirect_to new_session_path, alert: "Zu viele Versuche. Warte ein paar Minuten und versuch es nochmal." }

  def create
    user = User.find_by(email_address: PERSONAS[params[:persona]])
    return redirect_to(new_session_path, alert: "Dieser Demo-Zugang ist gerade in einer anderen Dimension.") unless user

    start_new_session_for user
    Activity.record("login", "hat sich über den Demo-Zugang angemeldet", user: user)
    redirect_to after_authentication_url
  end

  private
    def require_demo_mode
      head :not_found unless Rails.configuration.x.demo_login
    end
end
