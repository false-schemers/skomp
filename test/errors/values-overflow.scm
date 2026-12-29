(import (scheme base) (scheme write))
;; a continuation captured deep in a recursion takes more values than the
;; rest of the stack can hold
(define k #f)
(define used #f)
(define (deep n)
  (if (= n 0)
      (call-with-values
       (lambda () (call/cc (lambda (c) (set! k c) (values 1 2))))
       (lambda l (length l)))
      (+ 0 (deep (- n 1)))))
(write (deep 4000)) (newline)
(unless used (set! used #t) (apply k (make-list 40000 7)))
