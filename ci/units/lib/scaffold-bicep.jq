# Bicep text generation for scaffold-adoption.sh. Kept out of the shell
# script so Bicep's single quotes need no shell escaping.
# Usage: jq -r --arg what <subscription-tags|resource-groups> -f scaffold-bicep.jq

# A Bicep single-quoted string literal: escape backslash, quote, and ${.
def bstr: "'" + (tostring | gsub("\\\\"; "\\\\") | gsub("'"; "\\'") | gsub("\\$\\{"; "\\${")) + "'";

# A property name: bare if it's a valid identifier (Bicep's linter prefers
# that), quoted otherwise (e.g. "hidden-link:..." or "cost-center").
def bkey: if test("^[A-Za-z_][A-Za-z0-9_]*$") then . else bstr end;

# A Bicep object literal of tags, keys sorted, at the given indent.
def tagsobj($indent):
  if (. // {}) == {} then "{}"
  else "{\n" + ([ to_entries | sort_by(.key)[] | $indent + "  " + (.key | bkey) + ": " + (.value | bstr) ] | join("\n")) + "\n" + $indent + "}"
  end;

if $what == "subscription-tags" then
  # Input: one inventory subscription row.
  if (.tags // {}) == {} then "// The subscription has no tags today."
  else "resource subscriptionTags 'Microsoft.Resources/tags@2024-03-01' = {\n  name: 'default'\n  properties: {\n    tags: " + (.tags | tagsobj("    ")) + "\n  }\n}"
  end
elif $what == "resource-groups" then
  # Input: the subscription's adoptable inventory RG rows.
  (to_entries[] |
    "resource rg\(.key) 'Microsoft.Resources/resourceGroups@2024-03-01' = {\n  name: \(.value.name | bstr)\n  location: \(.value.location | bstr)\n  tags: \(.value.tags | tagsobj("  "))\n}\n")
else error("unknown --arg what: \($what)")
end
