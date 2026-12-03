; extends

; Keep block endings dim regardless of the kind of block they close.
(("end") @keyword.milka_end
  (#set! priority 110))

; Quotes take the plain text color, apart from the string body.
((string
  start: _ @punctuation.milka_quote
  end: _ @punctuation.milka_quote)
  (#set! priority 110))
