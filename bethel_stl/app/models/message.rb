class Message < ApplicationRecord
  belongs_to :contact_group, optional: true
  belongs_to :conference, optional: true
  has_many :message_deliveries, dependent: :destroy

  enum :channel, { sms: "sms", email: "email" }
  enum :status, { scheduled: "scheduled", sending: "sending", sent: "sent", captured: "captured", failed: "failed", cancelled: "cancelled" }

  # Keep the audience label if the conference is renamed or deleted.
  before_validation on: :create do
    self.conference_name = conference&.name
  end

  validate :validate_recipient_audience, on: :create
  validate :validate_conference_recipients, on: :create, if: :conference
  validates :body, presence: true
  validates :channel, presence: true
  validates :channel, inclusion: { in: %w[email], message: "must be Email for conference registrants" }, if: :conference_message?
  validates :subject, presence: true, length: { maximum: 200 }, if: :email?
  validates :subject, format: { without: /[\r\n]/, message: "must be a single line" }, if: :email?

  scope :recent, -> { order(created_at: :desc) }

  def send_now?
    scheduled_at.nil? || scheduled_at <= Time.current
  end

  def conference_message?
    conference_id.present? || conference_name.present?
  end

  def recipient_label
    return "Active registrants for #{conference_name || conference.name}" if conference_message?

    contact_group&.name || "No group"
  end

  private

  def validate_recipient_audience
    if conference_message?
      errors.add(:conference, "must exist") unless conference
      errors.add(:contact_group, "cannot also be selected for a conference email") if contact_group_id.present?
    elsif !contact_group
      errors.add(:contact_group, "must exist")
    end
  end

  def validate_conference_recipients
    if ConferenceEmailAudience.new(conference).eligible_count.zero?
      errors.add(:base, "This conference has no email recipients right now")
    end
  end
end
