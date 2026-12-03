class Admin::MessagesController < Admin::BaseController
  before_action :set_conference, only: [ :new, :create ]

  def index
    @messages = Message.recent.includes(:contact_group)
    @contact_groups = ContactGroup.order(:name)
  end

  def new
    @message = Message.new(conference: @conference)
    @message.channel = :email if @conference
    load_composer
  end

  def create
    @message = Message.new(message_params.merge(conference: @conference, status: :scheduled))
    @message.channel = :email if @conference

    if params[:commit] == "Send Now"
      @message.scheduled_at = nil
    end

    if @message.save
      if @message.send_now?
        SendMessageJob.perform_later(@message.id)
      else
        SendMessageJob.set(wait_until: @message.scheduled_at).perform_later(@message.id)
      end

      redirect_to admin_message_path(@message), notice: @message.send_now? ? "Message is being sent." : "Message has been scheduled."
    else
      load_composer
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @message = Message.find(params[:id])
    @deliveries = @message.message_deliveries.includes(:member).order(:created_at)
  end

  def cancel
    @message = Message.find(params[:id])

    if Message.where(id: @message.id, status: :scheduled).update_all(status: :cancelled, updated_at: Time.current) == 1
      redirect_to admin_message_path(@message), notice: "Message has been cancelled."
    else
      redirect_to admin_message_path(@message), alert: "This message can no longer be cancelled."
    end
  end

  private

  def set_conference
    @conference = Conference.find_by!(slug: params.expect(:conference)) if params.key?(:conference)
  end

  def load_composer
    if @conference
      @recipient_count = ConferenceEmailAudience.new(@conference).eligible_count
    else
      @contact_groups = ContactGroup.order(:name)
    end
  end

  def message_params
    params.require(:message).permit(:body, :subject, :contact_group_id, :scheduled_at, :channel)
  end
end
