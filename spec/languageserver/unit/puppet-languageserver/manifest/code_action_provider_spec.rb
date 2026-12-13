require 'spec_helper'

describe 'PuppetLanguageServer::Manifest::CodeActionProvider' do
  let(:subject) { PuppetLanguageServer::Manifest::CodeActionProvider }
  let(:file_uri) { 'file:///something.pp' }

  # Applies the edit of a code action to the manifest and returns the new content
  def apply(content, action)
    edit = action.to_h['edit']['changes'][file_uri].first
    new_lines = edit['newText'].split("\n", -1)[0..-2]
    lines = content.split("\n", -1)
    lines.insert(edit['range']['start']['line'], *new_lines)
    lines.join("\n")
  end

  def action_titled(actions, title)
    actions.find { |item| item.title == title }
  end

  describe '#code_actions' do
    context 'for a class with an existing documentation comment block' do
      let(:manifest) do
        <<~PUPPET
          # @summary Example class
          #
          # @param documented
          #   Something
          class example (
            String $documented = 'value',
            String $undocumented = 'value',
          ) {
          }
        PUPPET
      end
      let(:actions) { subject.code_actions(manifest, file_uri) }

      it 'only offers an action for the undocumented parameter' do
        expect(actions.map(&:title)).to eq(['Add documentation for parameter $undocumented'])
      end

      it 'marks the action as a preferred quick fix' do
        expect(actions.first.kind).to eq(LSP::CodeActionKind::QUICKFIX)
        expect(actions.first.isPreferred).to be true
      end

      it 'appends the tag to the end of the comment block' do
        expect(apply(manifest, actions.first)).to eq(<<~PUPPET)
          # @summary Example class
          #
          # @param documented
          #   Something
          # @param undocumented
          class example (
            String $documented = 'value',
            String $undocumented = 'value',
          ) {
          }
        PUPPET
      end

      it 'offers an action for all parameters when more than one is undocumented' do
        manifest = <<~PUPPET
          # @summary Example class
          class example (
            String $alpha,
            String $beta,
          ) {
          }
        PUPPET

        action = action_titled(
          subject.code_actions(manifest, file_uri),
          "Add documentation for all parameters of class 'example'"
        )

        expect(apply(manifest, action)).to eq(<<~PUPPET)
          # @summary Example class
          # @param alpha
          # @param beta
          class example (
            String $alpha,
            String $beta,
          ) {
          }
        PUPPET
      end
    end

    context 'for a class without a documentation comment block' do
      let(:manifest) do
        <<~PUPPET
          class example (
            String $alpha,
            String $beta = 'value',
          ) {
          }
        PUPPET
      end
      let(:actions) { subject.code_actions(manifest, file_uri) }

      it 'offers an action for the whole class and one per parameter' do
        expect(actions.map(&:title)).to eq(
          [
            "Document class 'example'",
            'Add documentation for parameter $alpha',
            'Add documentation for parameter $beta'
          ]
        )
      end

      it 'creates a comment block with a summary and every parameter' do
        expect(apply(manifest, actions.first)).to eq(<<~PUPPET)
          # @summary A short summary of the purpose of this class
          # @param alpha
          # @param beta
          class example (
            String $alpha,
            String $beta = 'value',
          ) {
          }
        PUPPET
      end

      it 'marks the action for the whole class as a preferred quick fix' do
        expect(actions.first.kind).to eq(LSP::CodeActionKind::QUICKFIX)
        expect(actions.first.isPreferred).to be true
      end

      it 'indents the comment block like the class' do
        indented = manifest.split("\n").map { |line| "  #{line}" }.join("\n") + "\n"
        action = subject.code_actions(indented, file_uri).first

        expect(apply(indented, action).split("\n").first).to eq('  # @summary A short summary of the purpose of this class')
      end
    end

    context 'for a class without parameters' do
      let(:manifest) { "class example {\n}\n" }

      it 'offers an action for the whole class' do
        actions = subject.code_actions(manifest, file_uri)

        expect(actions.map(&:title)).to eq(["Document class 'example'"])
        expect(apply(manifest, actions.first)).to eq(<<~PUPPET)
          # @summary A short summary of the purpose of this class
          class example {
          }
        PUPPET
      end

      it 'returns no actions when the class is already documented' do
        expect(subject.code_actions("# @summary Example class\nclass example {\n}\n", file_uri)).to eq([])
      end
    end

    context 'for a defined type' do
      let(:manifest) do
        <<~PUPPET
          # @summary Example defined type
          define example::thing (
            String $alpha,
          ) {
          }
        PUPPET
      end
      let(:actions) { subject.code_actions(manifest, file_uri) }

      it 'offers an action for the undocumented parameter' do
        expect(actions.map(&:title)).to eq(['Add documentation for parameter $alpha'])
      end

      it 'names the defined type in the title and the summary' do
        manifest = <<~PUPPET
          define example::thing (
            String $alpha,
          ) {
          }
        PUPPET
        action = subject.code_actions(manifest, file_uri).first

        expect(action.title).to eq("Document defined type 'example::thing'")
        expect(apply(manifest, action).split("\n").first).to eq('# @summary A short summary of the purpose of this defined type')
      end
    end

    context 'for parameters documented in another style' do
      let(:manifest) do
        <<~PUPPET
          # [*alpha*] The alpha parameter
          # $beta:: The beta parameter
          class example (
            String $alpha,
            String $beta,
            String $gamma,
          ) {
          }
        PUPPET
      end

      it 'only offers an action for the undocumented parameter' do
        expect(subject.code_actions(manifest, file_uri).map(&:title)).to eq(['Add documentation for parameter $gamma'])
      end
    end

    context 'for parameters documented in a slash comment block' do
      let(:manifest) do
        <<~PUPPET
          // @param alpha
          class example (
            String $alpha,
            String $beta,
          ) {
          }
        PUPPET
      end

      it 'only offers an action for the undocumented parameter' do
        expect(subject.code_actions(manifest, file_uri).map(&:title)).to eq(['Add documentation for parameter $beta'])
      end
    end

    context 'for parameters documented in a multi line comment block' do
      let(:manifest) do
        <<~PUPPET
          /**
           * @param alpha
           * @param beta
           */
          class example (
            String $alpha,
            String $beta,
          ) {
          }
        PUPPET
      end

      it 'returns no actions' do
        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end

      it 'does not append tags to a multi line comment block' do
        partial = manifest.sub("String $beta,\n", "String $beta,\n  String $gamma,\n")

        expect(subject.code_actions(partial, file_uri)).to eq([])
      end
    end

    context 'for a class nested in another block' do
      let(:manifest) do
        <<~PUPPET
          if (true) { class example(String $alpha) {} }
        PUPPET
      end

      it 'returns no actions' do
        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end
    end

    context 'for a class after a block' do
      let(:manifest) do
        <<~PUPPET
          if (true) { notify { 'a': } }
          class example(String $alpha) {}
        PUPPET
      end

      it 'still offers actions' do
        expect(subject.code_actions(manifest, file_uri)).not_to be_empty
      end
    end

    context 'for a class without a space before the parameter list' do
      let(:manifest) do
        <<~PUPPET
          class test(String $alpha) {}
        PUPPET
      end

      it 'offers an action for the class' do
        expect(subject.code_actions(manifest, file_uri).map(&:title)).to include("Document class 'test'")
      end
    end

    context 'for a manifest with a stray closing brace' do
      let(:manifest) do
        <<~PUPPET
          }
          class example(String $alpha) {}
        PUPPET
      end

      it 'still offers actions for the class' do
        expect(subject.code_actions(manifest, file_uri).map(&:title)).to include("Document class 'example'")
      end
    end

    context 'for a comment block which is not attached to the class' do
      let(:manifest) do
        <<~PUPPET
          # @param alpha

          class example (
            String $alpha,
          ) {
          }
        PUPPET
      end

      it 'ignores the documentation and starts a new comment block' do
        action = subject.code_actions(manifest, file_uri).first

        expect(action.title).to eq("Document class 'example'")
        expect(apply(manifest, action)).to eq(<<~PUPPET)
          # @param alpha

          # @summary A short summary of the purpose of this class
          # @param alpha
          class example (
            String $alpha,
          ) {
          }
        PUPPET
      end
    end

    context 'for a private class' do
      let(:manifest) do
        <<~PUPPET
          # @api private
          class example (
            String $alpha,
          ) {
          }
        PUPPET
      end

      it 'returns no actions' do
        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end
    end

    context 'for variables which are not parameters' do
      let(:manifest) do
        <<~PUPPET
          # @summary Example class
          class example (
            Optional[String[1]] $alpha = $example::params::alpha,
            Hash $beta = { 'key' => $other },
          ) {
            $local = 'value'
          }
        PUPPET
      end

      it 'only offers actions for the parameters' do
        expect(subject.code_actions(manifest, file_uri).map(&:title)).to eq(
          [
            'Add documentation for parameter $alpha',
            'Add documentation for parameter $beta',
            "Add documentation for all parameters of class 'example'"
          ]
        )
      end
    end

    context 'for a resource style class declaration' do
      let(:manifest) do
        <<~PUPPET
          class { 'example':
            alpha => 'value',
          }
        PUPPET
      end

      it 'returns no actions' do
        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end
    end

    context 'for a manifest which can not be tokenised' do
      let(:manifest) { "class example (\n  String $alpha = 'unterminated\n" }

      it 'returns no actions' do
        allow(PuppetLanguageServer).to receive(:log_message)

        expect(subject.code_actions(manifest, file_uri)).to eq([])
      end
    end

    context 'for a manifest with windows line endings' do
      let(:manifest) { "# @summary Example class\r\nclass example (\r\n  String $alpha,\r\n) {\r\n}\r\n" }

      it 'generates the documentation with windows line endings' do
        action = subject.code_actions(manifest, file_uri).first
        edit = action.to_h['edit']['changes'][file_uri].first

        expect(edit['newText']).to eq("# @param alpha\r\n")
      end
    end

    context 'with a range' do
      let(:manifest) do
        <<~PUPPET
          # @summary Example class
          class example (
            String $alpha,
            String $beta,
          ) {
          }
        PUPPET
      end

      it 'only offers actions for parameters inside the range' do
        range = LSP.create_range(2, 0, 2, 15)

        expect(subject.code_actions(manifest, file_uri, range).map(&:title)).to eq(
          [
            'Add documentation for parameter $alpha',
            "Add documentation for all parameters of class 'example'"
          ]
        )
      end

      it 'returns no actions when no parameter is inside the range' do
        range = LSP.create_range(4, 0, 5, 1)

        expect(subject.code_actions(manifest, file_uri, range)).to eq([])
      end

      it 'offers the action for the whole class when the definition is inside the range' do
        undocumented = manifest.split("\n")[1..].join("\n") + "\n"
        range = LSP.create_range(0, 0, 0, 15)

        expect(subject.code_actions(undocumented, file_uri, range).map(&:title)).to eq(["Document class 'example'"])
      end
    end

    context 'with a context' do
      let(:manifest) do
        <<~PUPPET
          class example (
            String $alpha,
          ) {
          }
        PUPPET
      end
      let(:documentation_diagnostic) do
        {
          'code' => 'documentation',
          'message' => 'class not documented',
          'range' => LSP.create_range(0, 0, 0, 5)
        }
      end
      let(:parameter_diagnostic) do
        {
          'code' => 'parameter_documentation',
          'message' => 'missing documentation for class parameter example::alpha',
          'range' => LSP.create_range(1, 9, 1, 15)
        }
      end
      let(:context) { { 'diagnostics' => [documentation_diagnostic, parameter_diagnostic] } }
      let(:actions) { subject.code_actions(manifest, file_uri, nil, context) }

      it 'attaches both diagnostics to the action for the whole class' do
        expect(action_titled(actions, "Document class 'example'").diagnostics.map(&:message)).to eq(
          [
            'class not documented',
            'missing documentation for class parameter example::alpha'
          ]
        )
      end

      it 'only attaches the parameter diagnostic to the action for the parameter' do
        expect(action_titled(actions, 'Add documentation for parameter $alpha').diagnostics.map(&:message)).to eq(
          ['missing documentation for class parameter example::alpha']
        )
      end

      it 'ignores diagnostics of other checks' do
        context = { 'diagnostics' => [parameter_diagnostic.merge('code' => 'autoloader_layout')] }

        expect(subject.code_actions(manifest, file_uri, nil, context).first.diagnostics).to eq([])
      end

      it 'returns actions when quick fixes are requested' do
        context = { 'only' => [LSP::CodeActionKind::QUICKFIX] }

        expect(subject.code_actions(manifest, file_uri, nil, context)).to_not be_empty
      end

      it 'returns no actions when quick fixes are not requested' do
        context = { 'only' => [LSP::CodeActionKind::REFACTOR] }

        expect(subject.code_actions(manifest, file_uri, nil, context)).to eq([])
      end
    end
  end
end
