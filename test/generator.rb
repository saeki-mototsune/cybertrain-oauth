# `spin test`: the generator's tests. The generator is Ruby that Spinel does
# not compile, so this program, which it does compile, runs them under Ruby
# (script/generator-test) and shows their output only when they fail.
out = `script/generator-test 2>&1`
if $?.success?
  puts "ok   script/generator-test"
else
  puts out
  exit 1
end
