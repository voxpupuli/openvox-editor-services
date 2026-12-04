require 'spec_helper'

describe 'PuppetLanguageServer::Manifest::CodeActionProvider' do
  let(:session_state) { PuppetLanguageServer::ClientSessionState.new(nil, :connection_id => 'mock') }
  let(:subject) { PuppetLanguageServer::Manifest::CodeActionProvider }
  let(:file_uri) { 'file:///something.pp' }

  def documentation_diagnostics(manifest)
    PuppetLanguageServer::Manifest::ValidationProvider.validate(session_state, manifest).select do |item|
      ['documentation', 'parameter_documentation'].include?(item.code)
    end
  end

  # The action which documents the whole definition rather than a single parameter
  def complete_action(actions)
    actions.find { |item| item.title.start_with?('Document ') } ||
      actions.find { |item| item.title.start_with?('Add documentation for all') } ||
      actions.first
  end

  # Applies the edit of a code action to the manifest and returns the new content
  def apply(content, action)
    edit = action.to_h['edit']['changes'][file_uri].first
    new_lines = edit['newText'].split("\n", -1)[0..-2]
    lines = content.split("\n", -1)
    lines.insert(edit['range']['start']['line'], *new_lines)
    lines.join("\n")
  end

  describe '#code_actions' do
    {
      'a documented class with undocumented parameters' => <<~PUPPET,
        # @summary Example class
        class example (
          String $documented = 'value',
          String $undocumented = 'value',
        ) {
        }
      PUPPET
      'an undocumented class with parameters' => <<~PUPPET,
        class example (
          String $alpha,
          Optional[String[1]] $beta = undef,
        ) {
        }
      PUPPET
      'an undocumented class without parameters' => <<~PUPPET,
        class example {
          notify { 'example': }
        }
      PUPPET
      'an undocumented defined type' => <<~PUPPET
        define example::thing (
          String $alpha,
          Array[String] $beta = [],
        ) {
        }
      PUPPET
    }.each do |description, manifest|
      describe "Given #{description}" do
        it 'offers a code action for every documentation diagnostic the validation provider reports' do
          diagnostics = documentation_diagnostics(manifest)
          context = { 'diagnostics' => diagnostics.map { |item| JSON.parse(item.to_json) } }
          actions = subject.code_actions(manifest, file_uri, nil, context)

          reported_lines = diagnostics.map { |item| item.range.start.line }
          fixed_lines = actions.flat_map { |action| action.diagnostics.map { |item| item.range.start.line } }

          expect(diagnostics).to_not be_empty
          expect(fixed_lines.uniq.sort).to eq(reported_lines.uniq.sort)
        end

        it 'resolves every documentation diagnostic once applied' do
          action = complete_action(subject.code_actions(manifest, file_uri))
          new_content = apply(manifest, action)

          expect(documentation_diagnostics(manifest)).to_not be_empty
          expect(documentation_diagnostics(new_content)).to eq([])
        end
      end
    end

    describe 'Given a manifest without documentation lint errors' do
      let(:manifest) do
        <<~PUPPET
          # @summary Example class
          #
          # @param alpha
          #   The alpha parameter
          class example (
            String $alpha = 'value',
          ) {
          }
        PUPPET
      end

      it 'returns no code actions' do
        expect(documentation_diagnostics(manifest)).to eq([])
        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end
    end
  end
end
