; extends

; Quotes take the plain text color, apart from the string body.
([
  (string_start)
  (string_end)
] @punctuation.milka_quote
  (#set! priority 110))
