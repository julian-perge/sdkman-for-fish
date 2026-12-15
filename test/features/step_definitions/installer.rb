# frozen_string_literal: true

require 'fileutils'
require 'pty'

Given(/^SDKMAN! is not installed$/) do
  FileUtils.rm_rf("#{ENV['HOME']}/.sdkman")
end

When('sdk is called and user answers {string}') do |answer|
  run_fish_command("echo '#{answer}' | sdk version")
end

When('sdk is called in a terminal and user answers {string}') do |answer|
  @terminal = +''
  PTY.spawn('fish', '-c', 'sdk version') do |output, input, _pid|
    input.puts answer
    output.each_line { |line| @terminal << line }
  rescue Errno::EIO
    # Linux raises EIO when the process closes the terminal.
  end
end

Then('the terminal shows {string}') do |content|
  expect(@terminal.gsub(/\e\[[\d;?]*[A-Za-z]/, '')).to include(content)
end

Then(/^SDKMAN! is absent$/) do
  expect(Dir["#{ENV['HOME']}/.sdkman/*"].count).to eq(0)
  response = run_bash_command("sdk version")
  expect(response[:status]).to_not eq(0)
end

Then('SDKMAN! is present') do
  expect(Dir["#{ENV['HOME']}/.sdkman/*"].count).to be > 1
  response = run_bash_command("sdk version")
  expect(response[:status]).to eq(0)
end
