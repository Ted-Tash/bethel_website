class Event < ApplicationRecord
  belongs_to :calendar_source

  validates :title, presence: true
  validates :starts_at, presence: true
  validates :google_event_id, uniqueness: { scope: :calendar_source_id }, allow_nil: true

  scope :upcoming, -> {
    now = Time.current
    # All-day events store a calendar date as midnight UTC, not a local time.
    today = now.to_date.in_time_zone("UTC")
    where(all_day: false).where("starts_at >= ?", now)
      .or(where(all_day: true).where("starts_at >= ?", today))
      .order(starts_at: :asc)
  }
  scope :visible, -> { where(public: true) }
  scope :upcoming_public, -> { visible.upcoming }

  def starts_on
    all_day? ? starts_at.getutc.to_date : starts_at.to_date
  end
end
