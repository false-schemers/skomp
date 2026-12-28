;;; The full numeric tower: integers of any size, exact ratios and exact
;;; complex numbers.  Compiled with -D full-numeric-tower; without it the
;;; compiler refuses the ratios below.  The expected output was made by a
;;; Skint that has the tower.  [cco]
(import (scheme base) (scheme write) (scheme read) (scheme inexact)
        (scheme complex) (scheme char))

(define (p l v) (display l) (display " => ") (write v) (newline))
(define (rd s) (read (open-input-string s)))
(define (fact n) (if (= n 0) 1 (* n (fact (- n 1)))))

(p "the feature is on" (and (memq 'full-numeric-tower (features)) #t))

;; integers
(p "factorial" (fact 40))
(p "and back" (let loop ([n 40] [x (fact 40)]) (if (= n 0) x (loop (- n 1) (/ x n)))))
(p "powers" (list (expt 2 61) (expt 2 64) (expt -3 81)))
(p "doubling past the fixnum range"
   (let loop ([i 0] [x 1]) (if (= i 100) x (loop (+ i 1) (+ x x)))))
(p "a difference that fits again" (- (+ (expt 2 100) 5) (expt 2 100)))
(p "quotients"
   (let ([a (- (expt 10 30))] [b 7])
     (list (quotient a b) (remainder a b) (modulo a b)
           (call-with-values (lambda () (floor/ a b)) list)
           (call-with-values (lambda () (truncate/ a b)) list))))
(p "gcd and lcm" (list (gcd (fact 25) (expt 6 30)) (lcm (expt 2 70) (expt 3 5))))
(p "an integer square root"
   (call-with-values (lambda () (exact-integer-sqrt (+ (expt 10 40) 1))) list))
(p "order" (list (< (expt 2 80) (+ (expt 2 80) 1)) (> (- (expt 2 80)) 0)
                 (max (expt 2 80) (expt 3 50)) (even? (expt 3 50))))
(p "equality" (list (eqv? (expt 2 80) (* (expt 2 40) (expt 2 40)))
                    (equal? (list (fact 30)) (list (fact 30)))
                    (eqv? (expt 2 80) (inexact (expt 2 80)))))

;; ratios
(p "ratios" (list (/ 1 3) (/ 6 -4) (+ 1/3 1/6) (* 2/3 3/2) (- 1/2 1/3)))
(p "parts" (list (numerator 6/4) (denominator 6/4) (floor 7/2) (round 7/2) (truncate -7/2)))
(p "powers of a ratio" (list (expt 2/3 5) (expt 2/3 -5) (square 5/7)))
(p "roots" (list (sqrt 1/4) (sqrt (expt 10 40)) (sqrt 2)))
(p "kinds" (list (exact? 1/3) (integer? 4/2) (rational? 1/3) (integer? 1/3)))
(p "a harmonic sum"
   (let loop ([i 1] [s 0]) (if (> i 20) s (loop (+ i 1) (+ s (/ 1 i))))))

;; exact and inexact
(p "to inexact" (list (inexact 1/3) (inexact (expt 10 25)) (+ 1/2 0.5)))
(p "to exact" (list (exact 0.75) (exact 1e20) (rationalize 3/10 1/10)))

;; complex
(p "complex" (list (make-rectangular 1 2) (* (rd "+i") (rd "+i"))
                   (/ (rd "1+2i") (rd "3-4i")) (sqrt -4)
                   (real-part (rd "1/2+3i")) (imag-part (rd "1/2+3i"))))

;; text
(p "written in a radix" (list (number->string (expt 7 30) 16) (number->string -10/3 2)))
(p "read from a string"
   (list (string->number "123456789012345678901234567890") (string->number "22/8")
         (string->number "-ffffffffffffffffffff" 16) (string->number "1/0")))
(p "read from a port" (rd "(123456789012345678901234567890 -2/6 #xffffffffffffffffffff #e1.5)"))
(p "written and read again"
   (let ([x (list (fact 50) (/ (fact 20) (expt 7 25)) (- (expt 2 200)))])
     (let ([o (open-output-string)])
       (write x o) (equal? x (rd (get-output-string o))))))
