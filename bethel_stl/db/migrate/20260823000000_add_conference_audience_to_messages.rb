class AddConferenceAudienceToMessages < ActiveRecord::Migration[8.1]
  def change
    add_reference :messages, :conference, foreign_key: { on_delete: :nullify }
    add_column :messages, :conference_name, :string
    add_column :message_deliveries, :recipient_name, :string
  end
end
