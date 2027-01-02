# app/services/contact_archives/beacon_sample.rb
# frozen_string_literal: true

require "base64"
require "digest"

module ContactArchives
  class BeaconSample
    ROOT = Rails.root.join("data/contact_archives/Beacon.abbu")
    IMAGE = ROOT.join("Images/blue.png")
    IMAGE_DIGEST = "1fdd880c78e3ca3259490d9609373b20a37e08c8b58d798136197b5fb6343b4e"

    def archive
      @archive ||= Abbu.open(ROOT, strict: true)
    end

    # Only the tiny committed color swatch may reach an image tag.
    def preview(contact)
      return unless contact.image_path.to_s == IMAGE.to_s
      return if IMAGE.symlink?

      bytes = IMAGE.binread(1025)
      return unless bytes && bytes.bytesize <= 1024 && Digest::SHA256.hexdigest(bytes) == IMAGE_DIGEST

      "data:image/png;base64,#{Base64.strict_encode64(bytes)}"
    end
  end
end
