# gems/lwo_mesh/lib/lwo_mesh.rb
# frozen_string_literal: true

require "stringio"

module LwoMesh
  Model = Data.define(:layer, :surface, :points, :faces, :chunks, :unknown)
  class Invalid < ArgumentError; end

  # Strict single-layer, single-surface triangular LWO2 subset. No external assets.
  class Reader
    KNOWN = %w[LAYR TAGS PNTS POLS PTAG SURF].freeze

    def read(bytes)
      raise Invalid unless bytes.bytesize.between?(12, 65_536)

      @io = StringIO.new(bytes.b)
      raise Invalid unless take(4) == "FORM" && take(4).unpack1("N") == bytes.bytesize - 8 && take(4) == "LWO2"

      chunks = {}
      until @io.eof?
        id = take(4)
        raise Invalid unless id.match?(/\A[A-Z0-9 ]{4}\z/) && !chunks.key?(id) && chunks.size < 32

        length = take(4).unpack1("N")
        chunks[id] = take(length)
        take(1) if length.odd?
      end
      raise Invalid unless (KNOWN - chunks.keys).empty?

      build(chunks)
    end

    private

    def take(size)
      bytes = @io.read(size)
      raise Invalid unless bytes && bytes.bytesize == size

      bytes
    end

    def label(value)
      raise Invalid unless value && value.bytesize.even? && value.match?(/\A[ -~]{1,48}\x00{1,2}\z/)

      value.delete("\0")
    end

    def build(chunks)
      layer = chunks.fetch("LAYR")
      raise Invalid unless layer.start_with?("\0" * 16)
      surface = label(chunks.fetch("TAGS"))
      raise Invalid unless chunks.fetch("SURF") == chunks.fetch("TAGS") + "\0\0"

      coordinates = chunks.fetch("PNTS")
      raise Invalid unless coordinates.bytesize.between?(36, 12_288) && (coordinates.bytesize % 12).zero?
      vertices = coordinates.unpack("g*")
      raise Invalid unless vertices.all? { |value| value.finite? && value.abs <= 100 }

      points = vertices.each_slice(3).to_a
      polygons = chunks.fetch("POLS")
      raise Invalid unless polygons.start_with?("FACE") && polygons.size.between?(12, 8196) && (polygons.size - 4) % 8 == 0

      faces = polygons.byteslice(4..).unpack("n*").each_slice(4).map do |count, *indices|
        raise Invalid unless count == 3 && indices.uniq.size == 3 && indices.max < points.size

        indices
      end
      expected = faces.each_index.flat_map { |index| [ index, 0 ] }.pack("n*")
      raise Invalid unless chunks.fetch("PTAG") == "SURF" + expected

      Model.new(label(layer.byteslice(16..)), surface, points, faces, chunks.transform_values(&:bytesize), chunks.keys - KNOWN)
    end
  end
end
