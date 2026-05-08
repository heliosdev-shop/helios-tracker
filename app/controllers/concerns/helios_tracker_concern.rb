module HeliosTrackerConcern
  extend ActiveSupport::Concern

  included do
    before_action :track_hmid
  end

  private

  def track_hmid
    return unless params['hmid'].present?
    return unless session['visit_id'].present?

    visit = UniversalTrackManager::Visit.find_by(id: session['visit_id'])
    visit&.update(hmid: params['hmid'])
  end
end
