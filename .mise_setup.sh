#!/bin/zsh

# Simple mise wrapper script for llm-bdd-fresh project
# Usage: source .mise_setup.sh

echo "🔧 Setting up mise environment for llm-bdd-fresh..."

# Check if mise is available
if ! command -v mise &> /dev/null; then
    echo "❌ Error: mise is not installed or not in PATH"
    return 1
fi

# Verify that Ruby 3.3.6 is available
if ! mise exec ruby@3.3.6 -- ruby --version &> /dev/null; then
    echo "❌ Error: Ruby 3.3.6 not available in mise"
    echo "   Run: mise install ruby@3.3.6"
    return 1
fi

# Get current Ruby version for comparison
CURRENT_RUBY=$(mise exec ruby@3.3.6 -- ruby --version 2>/dev/null)
echo "✅ Using Ruby: $CURRENT_RUBY"

# Create wrapper functions that explicitly use the correct Ruby
ruby336() {
    mise exec ruby@3.3.6 -- ruby "$@"
}

bundle336() {
    mise exec ruby@3.3.6 -- bundle "$@"
}

cucumber() {
    echo "🥒 Running cucumber with Ruby 3.3.6..."
    mise exec ruby@3.3.6 -- bundle exec cucumber "$@"
}

rtest() {
    echo "🧪 Running rake test with Ruby 3.3.6..."
    mise exec ruby@3.3.6 -- bundle exec rake test "$@"
}

rails() {
    echo "🚂 Running rails with Ruby 3.3.6..."
    mise exec ruby@3.3.6 -- bundle exec rails "$@"
}

rspec() {
    echo "🔍 Running rspec with Ruby 3.3.6..."
    mise exec ruby@3.3.6 -- bundle exec rspec "$@"
}

# Export the functions so they're available in subshells
export -f ruby336 bundle336 cucumber rtest rails rspec

echo "🎯 Wrapper functions created:"
echo "   cucumber  -> uses Ruby 3.3.6 via mise exec"
echo "   rtest     -> uses Ruby 3.3.6 via mise exec"
echo "   rails     -> uses Ruby 3.3.6 via mise exec"
echo "   rspec     -> uses Ruby 3.3.6 via mise exec"
echo "   ruby336   -> direct Ruby 3.3.6 access"
echo "   bundle336 -> direct Bundle 3.3.6 access"

echo ""
echo "🚀 Environment ready! You can now run:"
echo "   cucumber                    # Run all BDD tests"
echo "   cucumber features/homepage  # Run specific feature"
echo "   rtest                      # Run rake test"
echo "   rails console              # Start Rails console"
echo ""
echo "💡 All commands will automatically use Ruby 3.3.6 via mise exec"
echo "💡 To check Ruby version: ruby336 --version"
