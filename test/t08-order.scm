;;; The definitions of a body are evaluated in order (R7RS 4.2.2, 5.3.2), so an
;;; init that reads a variable must wait for an earlier one that assigns it, even
;;; from inside a procedure it calls, and a check must come before the operation
;;; it protects.

(import (scheme base) (scheme write))

(define (show name x) (write name) (display " ") (write x) (newline))

(define-syntax show-guarded
  (syntax-rules ()
    ((_ name e) (show name (guard (x ((symbol? x) (list 'raised x))) e)))))

(define pos 0)
(define (next!) (set! pos (+ pos 1)) pos)

(define (parse)
  (define start pos)
  (define tok (begin (next!) (next!) 'tok))
  (define end pos)
  (list tok start end))
(show 'tokenizer (parse))

(define (after-local-call)
  (let* ((n 0) (inc! (lambda () (set! n (+ n 1)) n)))
    (let ()
      (define a (inc!))
      (define b n)
      (define c (inc!))
      (define d n)
      (list a b c d))))
(show 'local (after-local-call))

(define (seen-by-a-lambda)
  (define a (next!))
  (define b pos)
  (define (get) b)
  (define c (next!))
  (list (- b a) (- c a) (- (get) a)))
(show 'captured (seen-by-a-lambda))

(define (star) (letrec* ((a (next!)) (b pos)) (= a b)))
(show 'letrec* (star))

(define (check-divide x)
  (define ok (if (= x 0) (raise 'zero) #t))
  (define y (/ (+ 10 x) (* x x)))
  (list y y ok))
(show-guarded 'divide-0 (check-divide 0))
(show-guarded 'divide-5 (check-divide 5))

(define (check-length x)
  (define ok (if (string? x) #t (raise 'not-a-string)))
  (define n (- (+ 1 (string-length x)) (* 2 (string-length x))))
  (list n n ok))
(show-guarded 'length-5 (check-length 5))
(show-guarded 'length-abc (check-length "abc"))

(define (escape x k)
  (define ok (if (vector? x) #t (k 'escaped)))
  (define n (- (+ 1 (vector-length x)) (* 2 (vector-length x))))
  (list n n ok))
(show 'escape (call/cc (lambda (k) (escape 5 k))))
