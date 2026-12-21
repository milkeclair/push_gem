# frozen_string_literal: true

require "rake"
require_relative "../lib/push_gem"

RSpec.describe PushGem do
  it "著者名が空白なら外部コマンドを実行しない" do
    pusher = described_class.new(author: " ", gem: "example")
    expect(pusher).not_to receive(:system)
    expect { pusher.push }.to raise_error(SystemExit).and output("Gem author is required\n").to_stderr
  end

  it "gem名が未指定なら外部コマンドを実行しない" do
    pusher = described_class.new(author: "example", gem: nil)
    expect(pusher).not_to receive(:system)
    expect { pusher.push }.to raise_error(SystemExit).and output("Gem name is required\n").to_stderr
  end

  it "gemのビルドに失敗したらどちらにも公開しない" do
    pusher = described_class.new(author: "example", gem: "example")
    expect(pusher).to receive(:system).with("bundle install").ordered.and_return(true)
    expect(pusher).to receive(:system).with("rake build").ordered.and_return(false)
    expect { pusher.push }.to raise_error(SystemExit).and output("Failed to build gem\n").to_stderr
  end

  it "ビルドした版をGitHub Packages、RubyGems.orgの順に公開する" do
    stub_const("ExampleGem::VERSION", "1.2.3")
    pusher = described_class.new(author: "example", gem: "example_gem")
    expect(pusher).to receive(:system).with("bundle install").ordered.and_return(true)
    expect(pusher).to receive(:system).with("rake build").ordered.and_return(true)
    expect(pusher).to receive(:system)
      .with("gem push --key github --host https://rubygems.pkg.github.com/example pkg/example_gem-1.2.3.gem")
      .ordered.and_return(true)
    expect(pusher).to receive(:system)
      .with("gem push --host https://rubygems.org pkg/example_gem-1.2.3.gem")
      .ordered.and_return(true)

    expect { pusher.push }.to output(/Successfully pushed example_gem/).to_stdout
  end
end
