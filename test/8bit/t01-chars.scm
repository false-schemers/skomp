;;; t01-chars.scm -- a program compiled with -D NUNICODE: its characters are
;;; bytes, those of its source file as well as those it works with.
;;;
;;; The oracle is what a Skint built without OPT_UNICODE prints for the same
;;; program, not what skomp printed when the test was written.  Strings are
;;; shown as lists of codes, so that it does not matter how bytes are
;;; written.  [cco]
(import (scheme base) (scheme write) (scheme char))

(define-syntax say
  (syntax-rules ()
    ((_ e ...) (begin (begin (write e) (display " ")) ... (newline)))))

(define (codes x)
  (cond ((string? x) (map char->integer (string->list x)))
        ((symbol? x) (list 'sym (codes (symbol->string x))))
        ((char? x) (list 'chr (char->integer x)))
        ((pair? x) (cons (codes (car x)) (codes (cdr x))))
        ((vector? x) (list 'vec (codes (vector->list x))))
        (else x)))

(say (cond-expand (full-unicode 'unicode) (else 'bytes))
     (memq 'full-unicode (features)))

;; literals: the bytes of the source
(define e "é")
(define l "λ€😀")
(say (codes e) (codes l) (string-length "naïve"))
(say (codes "\xe9;") (codes "\xff;\x80;\x0;"))
(say (codes '(|é| |a λ| "ü" #\xe9 #(|ß| "ß" #\xff) . "ö")))
(say (codes `(,e ,@(list "à") "Å")))
(say (eq? '|é| (string->symbol "\xc3;\xa9;")) (equal? "é" "\xc3;\xa9;")
     (eq? '|é| '|\xe9;|))

;; what the reader skips is skipped by bytes too: é, #\à, "unbalanced ü
#| a block: é #\Å |# #;"é" (say 'after)

;; names and patterns
(define |ñ| 5)
(set! |ñ| (+ |ñ| 1))
(say |ñ|)
(define-syntax which
  (syntax-rules ()
    ((_ "é" x) (list 'two-bytes x))
    ((_ y x) (list 'other x))))
(say (which "é" 1) (which "\xc3;\xa9;" 2) (which "\xe9;" 3))

;; other source files
(include "include/part.scm")
(include-ci "include/part-ci.scm")
(say (codes included) (codes ci-name) (codes ci-string) (codes ci-symbol))

;; every character: a sum over a predicate or a mapping
(define (sum f)
  (let loop ((i 0) (n 0))
    (if (= i 256)
        n
        (loop (+ i 1)
              (let ((v (f (integer->char i))))
                (modulo (+ (* n 3)
                           (cond ((char? v) (char->integer v))
                                 ((number? v) (+ v 1))
                                 (v 1)
                                 (else 0)))
                        1000003))))))
(say (map sum (list char-alphabetic? char-numeric? char-whitespace?
                    char-upper-case? char-lower-case? char-upcase
                    char-downcase char-foldcase digit-value)))
(say (map char-whitespace? '(#\x9 #\xb #\xc #\xd #\x1c #\x85 #\xa0)))

(define all
  (let ((s (make-string 256 #\a)))
    (do ((i 0 (+ i 1))) ((= i 256) s)
      (string-set! s i (integer->char i)))))
(say (codes all))
(say (codes (string-upcase all)))
(say (codes (string-downcase all)))
(say (codes (string-foldcase all)))

;; strings
(say (codes (string-append e l e)) (codes (substring l 1 4))
     (codes (string-copy l 5)) (codes (string #\xe9 #\a))
     (codes (list->string (reverse (string->list l)))))
(define s (string-copy l))
(string-set! s 0 #\z)
(string-copy! s 2 "éé")
(string-fill! s #\xf0 7)
(say (codes s) (codes (string-ref s 1)))
(say (string<? "é" "ê" "λ") (string=? e "é") (string-ci=? "É" "é")
     (string-ci=? "AÉ" "aÉ") (string<? "z" e) (string>? "\xff;" "é"))
(say (codes (string->vector e)) (codes (vector->string (vector #\a #\xe9)))
     (codes (string-map char-upcase "aé")) (codes (make-string 3 #\xe9)))
(for-each
 (lambda (n)
   (let ((x (make-string n #\xe9)))
     (say n (string-length (string-append x "a" x))
          (equal? (substring (string-append x x) n (* 2 n)) x)
          (string-length (symbol->string (string->symbol x))))))
 '(0 1 2 3 4 5 7 8 9 255 256 257 1000))

;; bytes
(say (string->utf8 l) (string->utf8 e 1)
     (codes (utf8->string (bytevector 206 187 255 0 65)))
     (codes (utf8->string (bytevector 1 2 3) 1 2)))

;; symbols, some with a null in their names
(define n (string->symbol (string #\a #\x0 #\b)))
(say (codes n) (eq? n '|a\x0;b|) (codes (symbol->string '|\x0;|))
     n '|\x0;| '|a b| (eq? n (string->symbol "a")))
