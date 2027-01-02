# app/services/contact_archives/crm_snapshot.rb
# frozen_string_literal: true

module ContactArchives
  # Re-read only the exact Northstar rows from the last successful import.
  class CrmSnapshot
    SOURCE_ONLY = %i[nickname prefix suffix company department phones addresses urls related_names
                     social_profiles notes].freeze

    def initialize(receipt)
      review = Review.new
      @people = review.selection(name_source: receipt["profile"], job_source: receipt["position"],
                                 jordan: receipt.fetch("jordan"))
      @rows = Contact.where(account_id: receipt.fetch("account")).find(receipt.fetch("ids"))
      @people.zip(@rows).each do |person, row|
        raise ActiveRecord::RecordNotFound unless row && row.attributes.symbolize_keys >= review.attributes(person)
      end
    end

    def comparison
      @people.zip(@rows).map do |person, row|
        omitted = SOURCE_ONLY.select { |field| person.public_send(field).present? }.map { |field| field == :urls ? "URLs" : field.to_s.humanize }
        omitted << "Additional emails" if person.emails.size > 1
        omitted << "Email label" if person.emails.first[:label].present?
        { name: row.full_name, email: row.email, title: row.job_title,
          defaulted: person.job_title.blank?, omitted: omitted }
      end
    end

    def export(kind)
      contacts = @rows.map do |row|
        Abbu::Contact.new.tap do |contact|
          contact.first_name = row.first_name
          contact.last_name = row.last_name
          contact.job_title = row.job_title
          contact.emails = [ { address: row.email } ]
          contact.source = { kind: "showcase_crm" }
        end
      end
      SyntheticInspector.new.export(kind, contacts).merge(filename: "northstar-crm.#{kind}")
    end
  end
end
