; Внедрение YAML в Helm шаблоны
((comment) @injection.content
 (#set! injection.language "yaml")
 (#set! injection.combined))

; Внедрение в многострочные строки
(block_scalar) @injection.content
(#set! injection.language "yaml")
(#set! injection.combined)
