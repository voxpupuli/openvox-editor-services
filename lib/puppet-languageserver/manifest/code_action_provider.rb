# frozen_string_literal: true

require 'puppet-languageserver/puppet_lint'
require 'lsp/lsp'

module PuppetLanguageServer
  module Manifest
    # Generates quick fixes for the `documentation` and `parameter_documentation`
    # puppet-lint checks by adding a puppet-strings documentation comment block,
    # or the missing `@param` tags, to a class or defined type.
    module CodeActionProvider
      DOCUMENTATION_CODE = 'documentation'
      PARAMETER_DOCUMENTATION_CODE = 'parameter_documentation'
      DIAGNOSTIC_CODES = [DOCUMENTATION_CODE, PARAMETER_DOCUMENTATION_CODE].freeze

      # The documentation styles the `parameter_documentation` check accepts. Each
      # expression captures the name of the parameter being documented.
      DOCUMENTED_PARAMETER_REGEXES = [
        /\A\s*\[\*([a-zA-Z0-9_]+)\*\]/,                   # puppet-doc
        /\A\s*\$([a-zA-Z0-9_]+):: +/,                     # kafo
        /\A\s*@param (?:\[.+\] )?([a-zA-Z0-9_]+)(?: +|$)/ # openvox-strings
      ].freeze

      # Definitions marked as private are not required to document their parameters
      API_PRIVATE_REGEX = /\A\s*@api +private\s*$/

      def self.code_actions(content, file_uri, range = nil, context = nil)
        return [] unless quick_fixes_requested?(context)

        start_line, end_line = range_lines(range)
        diagnostics = documentation_diagnostics(context)

        definitions(content).each_with_object([]) do |definition, actions|
          missing = definition[:missing_parameters]
          in_range = missing.select { |param| param[:line].between?(start_line, end_line) }
          definition_in_range = definition[:line].between?(start_line, end_line)

          # An undocumented definition gets a complete comment block instead of
          # an action which only documents every parameter
          if definition[:undocumented] && (definition_in_range || !in_range.empty?)
            actions << create_action(
              file_uri,
              "Document #{definition[:type_name]} '#{definition[:name]}'",
              documentation_edit(definition, missing, summary: true),
              diagnostics_for(diagnostics, missing.map { |param| param[:line] } + [definition[:line]]),
              preferred: true
            )
          end

          next if in_range.empty?

          in_range.each do |param|
            actions << create_action(
              file_uri,
              "Add documentation for parameter $#{param[:name]}",
              documentation_edit(definition, [param]),
              diagnostics_for(diagnostics, [param[:line]]),
              preferred: true
            )
          end

          next if definition[:undocumented] || missing.length < 2

          actions << create_action(
            file_uri,
            "Add documentation for all parameters of #{definition[:type_name]} '#{definition[:name]}'",
            documentation_edit(definition, missing),
            diagnostics_for(diagnostics, missing.map { |param| param[:line] })
          )
        end
      end

      # The client may ask for a subset of code action kinds. Everything this
      # provider generates is a quick fix.
      def self.quick_fixes_requested?(context)
        only = context.nil? ? nil : context['only']
        return true if only.nil? || only.empty?

        only.any? { |kind| LSP::CodeActionKind::QUICKFIX.start_with?(kind) }
      end
      private_class_method :quick_fixes_requested?

      def self.range_lines(range)
        return [0, Float::INFINITY] if range.nil?

        start_line = range.fetch('start', {})['line'] || 0
        end_line = range.fetch('end', {})['line'] || start_line
        [start_line, end_line]
      end
      private_class_method :range_lines

      def self.documentation_diagnostics(context)
        diagnostics = context.nil? ? nil : context['diagnostics']
        return [] if diagnostics.nil?

        diagnostics.select { |item| DIAGNOSTIC_CODES.include?(item['code']) }
      end
      private_class_method :documentation_diagnostics

      # Builds the TextEdit which inserts the documentation into the manifest
      def self.documentation_edit(definition, parameters, summary: false)
        lines = parameters.map { |param| "#{definition[:indent]}# @param #{param[:name]}" }
        lines.unshift("#{definition[:indent]}# @summary A short summary of the purpose of this #{definition[:type_name]}") if summary

        {
          'range' => LSP.create_range(definition[:insert_line], 0, definition[:insert_line], 0),
          'newText' => lines.join(definition[:eol]) + definition[:eol]
        }
      end
      private_class_method :documentation_edit

      def self.create_action(file_uri, title, edit, diagnostics, preferred: false)
        action = {
          'title' => title,
          'kind' => LSP::CodeActionKind::QUICKFIX,
          'diagnostics' => diagnostics,
          'edit' => { 'changes' => { file_uri => [edit] } }
        }
        action['isPreferred'] = true if preferred

        LSP::CodeAction.new(action)
      end
      private_class_method :create_action

      def self.diagnostics_for(diagnostics, lines)
        diagnostics.select { |item| lines.include?(item.dig('range', 'start', 'line')) }
      end
      private_class_method :diagnostics_for

      # Returns an Array of Hashes, one per class or defined type which is missing
      # documentation, each containing:
      #   :name                - The name of the class or defined type
      #   :type_name           - Either 'class' or 'defined type'
      #   :line                - The zero based line of the definition
      #   :undocumented        - True if the definition has no comment block at all
      #   :missing_parameters  - An Array of Hashes with the :name and zero based
      #                          :line of each undocumented parameter
      #   :insert_line         - The zero based line the documentation should be
      #                          inserted at
      #   :indent              - The indentation of the documentation comment block
      #   :eol                 - The line ending used by the manifest
      def self.definitions(content)
        tokens = tokenise(content)
        return [] if tokens.nil?

        eol = content.include?("\r\n") ? "\r\n" : "\n"

        depth = 0
        tokens.each_with_object([]) do |token, result|
          case token.type
          when :LBRACE
            depth += 1
          when :RBRACE
            # A stray closing brace, for example while typing, must not hide
            # every definition after it
            depth = [depth - 1, 0].max
          end
          # Only top level definitions are documented, not ones nested in a
          # block such as `if $condition { class example { } }`
          next unless depth.zero? && %i[CLASS DEFINE].include?(token.type)

          definition = definition_from_token(token, eol)
          result << definition unless definition.nil?
        end
      end
      private_class_method :definitions

      # A manifest which can not be tokenised, for example while it is still being
      # typed, simply has no code actions
      def self.tokenise(content)
        PuppetLint::Lexer.new.tokenise(content)
      rescue StandardError => e
        PuppetLanguageServer.log_message(:debug, "(textDocument/codeAction) Unable to tokenise the manifest: #{e}")
        nil
      end
      private_class_method :tokenise

      def self.definition_from_token(token, eol)
        name_token = token.next_code_token
        # A `class { 'name': }` resource style declaration is not a definition
        return nil if name_token.nil? || !%i[NAME CLASSREF FUNCTION_NAME].include?(name_token.type)

        comments = documentation_comments(token)
        return nil if comments.any? { |comment| API_PRIVATE_REGEX.match?(comment.value) }

        documented = documented_parameter_names(comments)
        missing = parameter_tokens(name_token)
                  .reject { |param| documented.include?(param.value) }
                  .map { |param| { name: param.value, line: param.line - 1 } }
        return nil if missing.empty? && !comments.empty?
        # Documentation can not be safely appended to a /* */ comment block
        return nil if comments.any? { |comment| comment.type == :MLCOMMENT }

        # Append to an existing comment block, otherwise start a new one directly
        # above the definition
        anchor = comments.empty? ? token : comments.last
        insert_line = comments.empty? ? anchor.line - 1 : anchor.line

        {
          name: name_token.value,
          type_name: token.type == :CLASS ? 'class' : 'defined type',
          line: token.line - 1,
          undocumented: comments.empty?,
          missing_parameters: missing,
          insert_line:,
          indent: ' ' * (anchor.column - 1),
          eol:
        }
      end
      private_class_method :definition_from_token

      # Returns the Token objects of the parameter names of a definition. Only
      # variables directly inside the parameter list are parameters, variables
      # used in a data type or a default value are not.
      def self.parameter_tokens(name_token)
        token = name_token.next_code_token
        return [] if token.nil? || token.type != :LPAREN

        parameters = []
        depth = 0
        expect_name = false

        until token.nil?
          case token.type
          when :LPAREN, :LBRACK, :LBRACE
            depth += 1
            expect_name = true if depth == 1
          when :RPAREN, :RBRACK, :RBRACE
            depth -= 1
            break if depth.zero?
          when :COMMA
            expect_name = true if depth == 1
          when :VARIABLE
            if depth == 1 && expect_name
              parameters << token
              expect_name = false
            end
          end
          token = token.next_token
        end

        parameters
      end
      private_class_method :parameter_tokens

      # Returns the Token objects of the comment block directly above a definition.
      # An empty line ends the block, just like it does for openvox-strings.
      def self.documentation_comments(token)
        comments = []
        newlines = 0
        current = token.prev_token

        until current.nil?
          case current.type
          when :COMMENT, :SLASH_COMMENT, :MLCOMMENT
            comments.unshift(current)
            newlines = 0
          when :NEWLINE
            newlines += 1
            break if newlines > 1
          when :WHITESPACE, :INDENT
            nil
          else
            break
          end
          current = current.prev_token
        end

        comments
      end
      private_class_method :documentation_comments

      def self.documented_parameter_names(comments)
        comments.each_with_object([]) do |comment, names|
          comment.value.each_line do |line|
            DOCUMENTED_PARAMETER_REGEXES.each do |regex|
              match = regex.match(line)
              names << match[1] unless match.nil?
            end
          end
        end
      end
      private_class_method :documented_parameter_names
    end
  end
end
