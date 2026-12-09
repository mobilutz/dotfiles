#!/usr/bin/env ruby
# frozen_string_literal: true

# PreToolUse guard for Bash git commands.
#
# A permission rule such as "Bash(git -C * log *)" puts a wildcard where git's
# own options go, so it also matches "git -C -c core.pager=<cmd> log" and
# approves it without a prompt. These options run arbitrary commands, so the
# guard downgrades any git invocation carrying one to a permission prompt: an
# allow rule can no longer make it silent, and a deliberate use still goes
# through by answering the prompt.
require 'json'

# Global options that reach a shell, an executable, or a config file that names
# one. All of them must appear before the subcommand, which is what lets a
# wildcard in that position pick them up.
DANGEROUS = %w[
  -c --config-env --exec-path --git-dir --work-tree --upload-pack --receive-pack
].freeze

# Scan the option tokens between "git" and its subcommand.
# -C takes a separate value, so the walk must step over it instead of
# stopping there: "git -C repo -c core.pager=<cmd> log" is exactly what a
# "git -C * log*" rule matches.
VALUE_OPTIONS = %w[-C --namespace].freeze

def offenders_in(tokens)
  found = []
  i = 0
  while i < tokens.length
    token = tokens[i]
    break unless token.start_with?('-')

    if DANGEROUS.include?(token)
      found << token
      i += 1 # its value, when given separately
    elsif DANGEROUS.any? { |d| token.start_with?("#{d}=") }
      found << token
    elsif VALUE_OPTIONS.include?(token)
      # Only step over a real value. "git -C -c core.pager=<cmd> log" puts an
      # option where the path belongs, and that must stay visible.
      i += 1 if tokens[i + 1] && !tokens[i + 1].start_with?('-')
    end
    i += 1
  end
  found
end

input = JSON.parse($stdin.read) rescue {}
command = input.dig('tool_input', 'command').to_s
exit 0 if command.empty?

# Walk each simple command; only the tokens between "git" and its subcommand
# matter, so "git commit -c HEAD" and a --git-dir belonging to another program
# are both left alone.
offenders = command.split(/[;&|]+|\n/).flat_map do |segment|
  tokens = segment.split(/\s+/).reject(&:empty?)
  next [] unless (git_index = tokens.index { |t| t == 'git' || t.end_with?('/git') })

  offenders_in(tokens[(git_index + 1)..])
end.uniq

exit 0 if offenders.empty?

puts JSON.generate(
  hookSpecificOutput: {
    hookEventName: 'PreToolUse',
    permissionDecision: 'ask',
    permissionDecisionReason: "git is invoked with #{offenders.join(', ')} before the " \
      'subcommand. Those options can execute arbitrary commands, so this needs ' \
      'confirmation even if a permission rule matches it.'
  }
)
