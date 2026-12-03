import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["scheduledAt", "sendNowBtn", "scheduleBtn", "channel", "subjectContainer", "subject", "smsHint"]
  static values = { noRecipients: Boolean }

  connect() {
    this.toggle()
    this.channelChanged()
  }

  channelChanged() {
    const email = !this.hasChannelTarget || this.channelTarget.value === "email"
    this.subjectContainerTarget.hidden = !email
    this.subjectTarget.required = email
    this.smsHintTarget.hidden = email
  }

  toggle() {
    const hasDate = this.scheduledAtTarget.value !== ""

    const disableSendNow = hasDate || this.noRecipientsValue
    const disableSchedule = !hasDate || this.noRecipientsValue

    this.sendNowBtnTarget.disabled = disableSendNow
    this.sendNowBtnTarget.classList.toggle("opacity-50", disableSendNow)

    this.scheduleBtnTarget.disabled = disableSchedule
    this.scheduleBtnTarget.classList.toggle("opacity-50", disableSchedule)
  }
}
