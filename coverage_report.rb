#!/usr/bin/env ruby

require 'json'
require 'pathname'

class CoverageReport
  def initialize(coverage_dir = 'coverage')
    @coverage_dir = coverage_dir
    @resultset_file = File.join(coverage_dir, '.resultset.json')
  end

  def generate_report
    unless File.exist?(@resultset_file)
      puts "❌ Coverage data not found at #{@resultset_file}"
      puts "Run tests first: bundle exec cucumber && bundle exec rspec"
      exit 1
    end

    data = JSON.parse(File.read(@resultset_file))

    puts "🎯 Code Coverage Report"
    puts "=" * 50

    total_lines = 0
    covered_lines = 0
    file_coverage = {}

    # Process all coverage data
    data.each do |test_type, results|
      next unless results['coverage']

      results['coverage'].each do |file_path, line_data|
        # Skip files we don't want to count
        next if should_skip_file?(file_path)

        rel_path = relative_path(file_path)

        if line_data.is_a?(Array)
          # Line-by-line coverage data
          lines = line_data.size
          covered = line_data.count { |hits| hits && hits > 0 }
        elsif line_data.is_a?(Hash) && line_data['lines']
          # Newer format with lines hash
          lines = line_data['lines'].size
          covered = line_data['lines'].count { |hits| hits && hits > 0 }
        else
          next
        end

        file_coverage[rel_path] ||= { lines: 0, covered: 0 }
        file_coverage[rel_path][:lines] = [file_coverage[rel_path][:lines], lines].max
        file_coverage[rel_path][:covered] = [file_coverage[rel_path][:covered], covered].max

        total_lines += lines
        covered_lines += covered
      end
    end

    # Calculate overall coverage
    overall_coverage = total_lines > 0 ? (covered_lines.to_f / total_lines * 100) : 0

    puts "📊 Overall Coverage: #{overall_coverage.round(2)}% (#{covered_lines}/#{total_lines} lines)"
    puts

    # Group files by type
    groups = {
      'Controllers' => [],
      'Models' => [],
      'MCP Tools' => [],
      'Helpers' => [],
      'Other' => []
    }

    file_coverage.each do |file_path, data|
      coverage_percent = data[:lines] > 0 ? (data[:covered].to_f / data[:lines] * 100) : 0

      group = case file_path
              when %r{app/controllers/}
                'Controllers'
              when %r{app/models/}
                'Models'
              when %r{app/mcp/}
                'MCP Tools'
              when %r{app/helpers/}
                'Helpers'
              else
                'Other'
              end

      groups[group] << {
        file: file_path,
        coverage: coverage_percent,
        lines: data[:lines],
        covered: data[:covered]
      }
    end

    # Display grouped results
    groups.each do |group_name, files|
      next if files.empty?

      puts "📁 #{group_name}:"
      files.sort_by { |f| f[:file] }.each do |file_data|
        status_icon = coverage_icon(file_data[:coverage])
        puts "   #{status_icon} #{file_data[:file].ljust(50)} #{file_data[:coverage].round(1).to_s.rjust(6)}% (#{file_data[:covered]}/#{file_data[:lines]})"
      end

      # Group summary
      group_lines = files.sum { |f| f[:lines] }
      group_covered = files.sum { |f| f[:covered] }
      group_coverage = group_lines > 0 ? (group_covered.to_f / group_lines * 100) : 0
      puts "   " + "─" * 65
      puts "   📈 #{group_name} Total: #{group_coverage.round(1)}% (#{group_covered}/#{group_lines} lines)"
      puts
    end

    # Coverage status
    puts coverage_status(overall_coverage)
    puts
    puts "🔗 Detailed report: #{File.expand_path(File.join(@coverage_dir, 'index.html'))}"
  end

  private

  def should_skip_file?(file_path)
    file_path.include?('/spec/') ||
    file_path.include?('/features/') ||
    file_path.include?('/test/') ||
    file_path.include?('/vendor/') ||
    file_path.include?('/node_modules/') ||
    file_path.end_with?('_test.rb') ||
    file_path.end_with?('_spec.rb')
  end

  def relative_path(file_path)
    Pathname.new(file_path).relative_path_from(Pathname.new(Dir.pwd)).to_s
  rescue
    file_path
  end

  def coverage_icon(coverage)
    case coverage
    when 90..100
      "🟢"
    when 70..89
      "🟡"
    when 50..69
      "🟠"
    else
      "🔴"
    end
  end

  def coverage_status(coverage)
    case coverage
    when 90..100
      "🎉 EXCELLENT COVERAGE! (#{coverage.round(1)}%)"
    when 80..89
      "✅ GOOD COVERAGE (#{coverage.round(1)}%)"
    when 70..79
      "⚠️  FAIR COVERAGE (#{coverage.round(1)}%)"
    when 60..69
      "🟡 LOW COVERAGE (#{coverage.round(1)}%)"
    else
      "🔴 POOR COVERAGE (#{coverage.round(1)}%)"
    end
  end
end

# Run the report
if __FILE__ == $0
  reporter = CoverageReport.new
  reporter.generate_report
end
