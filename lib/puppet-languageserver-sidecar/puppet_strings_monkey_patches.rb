# frozen_string_literal: true

require 'yard/logging'
module YARD
  class Logger
    # Suppress ANY output
    def self.instance(_pipe = $stdout)
      @logger ||= new(File.open(File::NULL, 'w'))
    end

    # Suppress ANY progress indicators
    def show_progress
      false
    end
  end
end
