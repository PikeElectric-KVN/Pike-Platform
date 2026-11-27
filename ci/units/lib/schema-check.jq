# Validates the input against a JSON Schema subset: type (object/array/string),
# required, properties, additionalProperties:false, enum, pattern, items.
# Usage: jq -r --slurpfile schema unit.schema.json -f schema-check.jq unit.json
# Emits one error string per line; no output means valid.
def check($s; $p):
  ( if $s.type == null then []
    elif ($s.type == "object" and type != "object")
      or ($s.type == "array" and type != "array")
      or ($s.type == "string" and type != "string") then ["\($p): must be a \($s.type)"]
    else [] end ) as $typeErrors
  | if ($typeErrors | length) > 0 then $typeErrors else
      ( if type == "object" then
          [ ($s.required // [])[] as $r | select(has($r) | not) | "\($p): missing required property '\($r)'" ]
          + ( if $s.additionalProperties == false
              then [ keys[] as $k | select(($s.properties // {}) | has($k) | not) | "\($p): unknown property '\($k)'" ]
              else [] end )
          + [ to_entries[] as $e | select(($s.properties // {}) | has($e.key))
              | ($e.value | check($s.properties[$e.key]; $p + "." + $e.key))[] ]
        else [] end )
      + ( if $s.enum != null and (. as $v | any($s.enum[]; . == $v) | not)
          then ["\($p): '\(.)' is not one of: \($s.enum | join(", "))"] else [] end )
      + ( if $s.pattern != null and type == "string" and (test($s.pattern) | not)
          then ["\($p): '\(.)' does not match \($s.pattern)"] else [] end )
      + ( if $s.items != null and type == "array"
          then [ to_entries[] as $e | ($e.value | check($s.items; $p + "[" + ($e.key | tostring) + "]"))[] ] else [] end )
    end;
check($schema[0]; "unit") | .[]
