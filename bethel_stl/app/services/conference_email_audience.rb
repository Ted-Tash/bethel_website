require "set"

class ConferenceEmailAudience
  def initialize(conference)
    @conference = conference
  end

  def each_recipient
    return enum_for(__method__) unless block_given?

    seen = Set.new
    @conference.registrations.active.select(:id, :first_name, :last_name, :email).find_each do |registration|
      email = registration.email.to_s.strip.downcase
      next unless email.match?(URI::MailTo::EMAIL_REGEXP) && seen.add?(email)

      yield registration, email
    end
  end

  def eligible_count
    each_recipient.each_slice(500).sum do |recipients|
      emails = recipients.map(&:last)
      emails.size - EmailSuppression.where(email: emails).count
    end
  end
end
