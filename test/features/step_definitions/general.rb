# frozen_string_literal: true

require 'fileutils'
require 'tempfile'

module GeneralHelper
end
World GeneralHelper

When('we run fish script') do |script_content|
  script_file = Tempfile.new('fish_script')
  File.write(script_file, script_content)

  out, status = Open3.capture2e("fish #{script_file.path}")
  unless status.success?
    warn(out)
    raise "Fish command failed: #{out}"
  end

  @output_fish_script = out.strip
  @response = { stdout: out.lines }
end

Then(/^the output is$/) do |text|
  expect(@output_fish_script).to eq(text.strip)
end

When('we run {string} in Fish') do |command|
  @response = run_fish_command(command)
end

Then('the exit code is {int}') do |code|
  expect(@response[:status]).to eq(code)
end

Then(/^environment variable ([A-Z_]+) has value "([^"]+)"$/) do |key, value|
  expect(@response[:env][key]).to eq(value)
end

Then(/^environment variable ([A-Z_]+) ends with "([^"]+)"$/) do |key, value|
  expect(@response[:env][key]).to end_with(value)
end

Then('environment variable {env_name} does contain {string}') do |key, value|
  expect(@response[:env][key]).to include(value)
end

Then('environment variable {env_name} does not contain {string}') do |key, value|
  expect(@response[:env][key]).to_not include(value)
end

Then('environment variable {env_name} has no value') do |key|
  expect(@response[:env]).to_not have_key(key)
end

def _output_lines
  @response[:stdout]
    .select { |line| !line.strip.empty? }
    .map { |line| line.gsub(/\e\[[\d;]*m/, '').strip }
end

And('the output contains {string}') do |content|
  expect(_output_lines).to include(content)
end

And('the output does not contain {string}') do |content|
  expect(_output_lines).to_not include(content)
end

Then(/^file ([a-zA-Z0-9\-_.\/]+) contains$/) do |file,content|
  expect(File.readlines(file).join("").strip).to eq(content.strip)
end
