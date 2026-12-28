;;; Reading datum labels.  A label may name another label's reference, and the
;;; reader finds labels by their digits, so the cases below use labels with a
;;; common beginning, a common ending, leading zeroes and no digit but zero.
;;; Each group of shared parts is checked with eq?, not only by printing.  [cco]
(import (scheme base) (scheme read) (scheme write) (scheme cxr))

(define (rd s) (read (open-input-string s)))
(define (p l v) (display l) (display " => ") (write v) (newline))
(define (try s)
  (guard (e [(read-error? e) 'read-error] [#t 'other-error]) (rd s)))

(define chain (rd "(#0=(1) #1=#0# #2=#1# #2#)"))
(p "a label for a reference" chain)
(p "all four are one object"
   (and (eq? (car chain) (cadr chain)) (eq? (car chain) (caddr chain))
        (eq? (car chain) (cadddr chain))))
(p "two labels on one datum" (rd "(#1=#0=(1) #1# #0#)"))
(p "a cycle through a chain"
   (let ([x (rd "#0=(a . #1=#0#)")]) (eq? x (cdr x))))
(p "in a vector" (let ([v (rd "#(#1=(a) #2=#1# #2#)")])
                   (eq? (vector-ref v 0) (vector-ref v 2))))

(p "a common beginning" (rd "(#1=a #12=b #123=c #123# #12# #1#)"))
(p "a common ending" (rd "(#1000=a #2000=b #0=c #2000# #1000# #0#)"))
(p "leading zeroes" (rd "(#007=a #7# #0=b #000#)"))
(p "a long label" (rd "(#123456789012345678901=a #123456789012345678901#)"))

(p "a duplicate" (try "(#7=a #007=b)"))
(p "an undefined label" (try "(#5#)"))
(p "the beginning of a label is not a label" (try "(#123=a #12#)"))
(p "a longer label is another label" (try "(#12=a #123#)"))
(p "a label for itself" (try "#0=#0#"))
(p "labels last for one datum"
   (let ([i (open-input-string "(#1=a #1#) (#1=b #1#)")])
     (let* ([x (read i)] [y (read i)]) (list x y))))

;; many labels, each defined once and referred to once
(define n 2000)
(define many
  (let ([o (open-output-string)])
    (write-char #\( o)
    (do ([i 0 (+ i 1)]) ((= i n))
      (display "#" o) (display i o) (display "=(" o) (display i o) (display ") " o))
    (do ([i 0 (+ i 1)]) ((= i n)) (display "#" o) (display i o) (display "# " o))
    (write-char #\) o)
    (rd (get-output-string o))))
(p "every reference finds its own datum"
   (let loop ([a many] [b (list-tail many n)] [i 0])
     (cond [(null? b) (= i n)]
           [(and (eq? (car a) (car b)) (equal? (car a) (list i)))
            (loop (cdr a) (cdr b) (+ i 1))]
           [else (list 'bad i)])))
