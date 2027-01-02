# app/services/contact_archives/review.rb
# frozen_string_literal: true

module ContactArchives
  class Review
    ROOT = Rails.root.join("data/contact_archives/Northstar.abbu")
    FILES = %w[avery.abcdp avery-alternate.abcdp jordan.abcdp].freeze
    attr_reader :sources

    def self.verified?(files)
      return false unless files.is_a?(Array) && files.size == FILES.size
      return false unless files.all? { |file| file.is_a?(ActionDispatch::Http::UploadedFile) && file.size <= 4096 }
      return false unless files.map(&:original_filename).sort == FILES.sort

      FILES.all? do |name|
        files.find { |file| file.original_filename == name }.read(4097) == ROOT.join(name).binread
      end
    end

    def initialize
      @sources = SyntheticInspector.new.contacts.sort_by(&:full_name)
    end

    def selection(name_source:, job_source:, jordan:)
      pair = sources.select { |source| source.first_name == "Avery" }
      names = pair.index_by(&:last_name)
      jobs = pair.index_by(&:job_title)
      result = []
      if name_source.present?
        person = names.fetch(name_source).dup
        person.job_title = jobs.fetch(job_source).job_title
        result << person
      end
      result << sources.find { |source| source.first_name == "Jordan" } if jordan
      raise KeyError if result.empty?

      result
    end

    def attributes(person)
      { first_name: person.first_name, last_name: person.last_name,
        email: person.emails.first.fetch(:address), job_title: person.job_title.presence || "Unspecified",
        relationship_role: "Operations lead" }
    end

    def import!(people, account)
      Contact.transaction do
        people.map do |person|
          fields = attributes(person)
          contact = Contact.find_or_initialize_by(email: fields.fetch(:email))
          if contact.persisted?
            raise ActiveRecord::RecordInvalid, contact unless contact.account == account && contact.attributes.symbolize_keys >= fields
          else
            contact.update!(fields.merge(account:))
          end
          contact.id
        end
      end
    end
  end
end
