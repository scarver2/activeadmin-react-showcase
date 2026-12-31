# gems/lwo_mesh/lib/lwo_mesh.rb
# frozen_string_literal: true

require "stringio"

module LwoMesh
  Model = Data.define(:layers, :surfaces, :chunks, :unknown)
  Layer = Data.define(:id, :name, :points, :faces, :surface_ids)
  Surface = Data.define(:name, :color)
  class Invalid < ArgumentError; end

  class Reader
    KNOWN = %w[LAYR TAGS PNTS POLS PTAG SURF].freeze

    def read(bytes)
      raise Invalid unless bytes.is_a?(String) && bytes.bytesize.between?(12, 65_536)

      io = StringIO.new(bytes.b)
      raise Invalid unless take(io, 4) == "FORM" && take(io, 4).unpack1("N") == bytes.bytesize - 8 && take(io, 4) == "LWO2"

      chunks = []
      until io.eof?
        id = take(io, 4)
        raise Invalid unless id.match?(/\A[A-Z0-9 ]{4}\z/) && chunks.size < 32

        length = take(io, 4).unpack1("N")
        chunks << [ id, take(io, length) ]
        take(io, 1) if length.odd?
      end
      build(chunks)
    end

    private

    def take(io, size)
      raise Invalid if size > io.size - io.pos

      io.read(size)
    end

    def label(io)
      value = io.gets("\0", 49)
      raise Invalid unless value && value.match?(/\A[ -~]{1,48}\x00\z/)
      raise Invalid if value.size.odd? && take(io, 1) != "\0"

      value.chop
    end

    def build(chunks)
      tags = nil
      materials = {}
      groups = []
      chunks.each do |id, payload|
        case id
        when "TAGS"
          raise Invalid if tags

          tags = read_tags(payload)
        when "SURF"
          surface = read_surface(payload)
          raise Invalid if materials.key?(surface.name)

          materials[surface.name] = surface
        when "LAYR"
          groups << { id => payload }
        when "PNTS", "POLS", "PTAG"
          raise Invalid if groups.empty? || groups.last.key?(id)

          groups.last[id] = payload
        end
      end
      raise Invalid unless tags && tags.sort == materials.keys.sort && groups.any?

      layers = groups.map { |group| read_layer(group, tags.size) }
      raise Invalid unless layers.map(&:id).uniq.size == layers.size
      raise Invalid if layers.sum { |layer| layer.points.size } > 1024 || layers.sum { |layer| layer.faces.size } > 1024

      Model.new(layers, materials.values_at(*tags), chunks.map { |id, data| [ id, data.size ] }, chunks.map(&:first) - KNOWN)
    end

    def read_tags(payload)
      io = StringIO.new(payload)
      names = []
      until io.eof?
        raise Invalid if names.size >= 16

        names << label(io)
      end
      names
    end

    def read_surface(payload)
      io = StringIO.new(payload)
      name = label(io)
      raise Invalid unless take(io, 2) == "\0\0"
      return Surface.new(name, [ 0.78 ] * 3) if io.eof?

      raise Invalid unless take(io, 6) == "COLR\0\x0e"

      color = take(io, 12).unpack("g3")
      raise Invalid unless color.all? { |v| v.finite? && v.between?(0, 1) }
      raise Invalid unless take(io, 2) == "\0\0" && io.eof?

      Surface.new(name, color)
    end

    def read_layer(group, count)
      raise Invalid unless group.size == 4

      io = StringIO.new(group.fetch("LAYR"))
      id = take(io, 2).unpack1("n")
      raise Invalid unless take(io, 14) == "\0" * 14

      name = label(io)
      raise Invalid unless io.eof?

      coordinates = group.fetch("PNTS")
      raise Invalid unless coordinates.size.between?(36, 12_288) && (coordinates.size % 12).zero?

      points = coordinates.unpack("g*").each_slice(3).to_a
      raise Invalid unless points.flatten.all? { |value| value.finite? && value.abs <= 100 }

      faces = read_faces(group.fetch("POLS"), points.size)
      tags = group.fetch("PTAG")
      raise Invalid unless tags.start_with?("SURF") && tags.size == 4 + 4 * faces.size

      ids = Array.new(faces.size)
      tags.byteslice(4..).unpack("n*").each_slice(2) do |face, material|
        raise Invalid if face >= faces.size || ids[face] || material >= count

        ids[face] = material
      end
      Layer.new(id, name, points, faces, ids)
    end

    def read_faces(polygons, size)
      raise Invalid unless polygons.start_with?("FACE") && polygons.size.between?(12, 8196) && (polygons.size - 4) % 8 == 0

      polygons.byteslice(4..).unpack("n*").each_slice(4).map do |count, *indices|
        raise Invalid unless count == 3 && indices.uniq.size == 3 && indices.max < size

        indices
      end
    end
  end
end
