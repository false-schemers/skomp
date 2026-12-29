;;; t02-ports.scm -- text ports, the reader and files of a program compiled
;;; with -D NUNICODE: bytes go through them as they are.
;;;
;;; The oracle is what a Skint built without OPT_UNICODE prints for the same
;;; program.  [cco]
(import (scheme base) (scheme write) (scheme read) (scheme file))

(define-syntax say
  (syntax-rules ()
    ((_ e ...) (begin (begin (write e) (display " ")) ... (newline)))))

(define-syntax try
  (syntax-rules ()
    ((_ e) (guard (x (#t 'raised)) e))))

(define (codes x)
  (cond ((string? x) (map char->integer (string->list x)))
        ((symbol? x) (list 'sym (codes (symbol->string x))))
        ((char? x) (list 'chr (char->integer x)))
        ((pair? x) (cons (codes (car x)) (codes (cdr x))))
        (else x)))

(define l "λ€😀")

;; what the printer writes
(define (written x)
  (let ((o (open-output-string))) (write x o) (codes (get-output-string o))))
(say (written "é\x7f;\xe9;\x1;\t"))
(say (written '|é|) (written #\xe9) (written #\xff) (written #\x80))
(say (written (string->symbol (string #\a #\x0 #\b))))
(display l) (write l) (write #\x7f) (write #\xe9) (newline)

;; string and bytevector ports
(let ((o (open-output-string)))
  (display l o) (write-char #\xce o) (write-string "€" o 1 3)
  (say (codes (get-output-string o))))
(let ((p (open-input-string "é\nλ x")))
  (let* ((a (read-char p)) (b (peek-char p)) (c (read-line p))
         (d (read-string 3 p)) (e (read-line p)))
    (say (codes a) (codes b) (codes c) (codes d) (codes e)
         (eof-object? (read-char p)))))
(let ((p (open-input-bytevector (bytevector 200 206 187))))
  (let* ((a (read-u8 p)) (b (read-u8 p)) (c (read-u8 p))) (say a b c)))

;; the reader of a running program
(define (rd s) (codes (read (open-input-string s))))
(say (rd "\"é\"") (rd "|λ|") (rd "\"\\xe9;\"") (rd "#\\xe9")
     (rd "#\\x0ff") (rd "(a \"€\" #\\a)"))
(say (try (rd "\"\\x3bb;\"")) (try (rd "#\\x100")) (try (rd "\"\\x100;\""))
     (try (rd "(#\\é)")))

;; files, one with a name that is not ASCII
(define f "t02é.tmp")
(call-with-output-file f
  (lambda (p)
    (write l p) (newline p) (write-string "é\nü" p) (write-char #\xff p)))
(call-with-input-file f
  (lambda (p)
    (let* ((a (read p)) (b (read-line p)) (c (read-line p))
           (d (read-char p)) (e (read-line p)))
      (say (codes a) (codes b) (codes c) (codes d) (codes e)))))
;; the bytes of a file; without a newline, which Windows writes as two
(call-with-output-file f (lambda (p) (write l p) (write-char #\xff p)))
(let* ((p (open-binary-input-file f)) (b (read-bytevector 100 p)))
  (close-port p)
  (say b))
(say (file-exists? f))
(delete-file f)
(say (file-exists? f) (try (open-input-file "nö")))

;; more than a port's buffer holds, taken a character, a line and a piece at
;; a time; a character is never two bytes, so no piece ends inside one
(define count 30000)
(call-with-output-file f
  (lambda (p)
    (do ((i 0 (+ i 1))) ((= i count))
      (write-char (integer->char (+ 128 (modulo i 128))) p)
      (when (= 0 (modulo i 7001)) (newline p)))))
(define (hash x h)
  (if (char? x)
      (modulo (+ (* h 31) (char->integer x)) 1000003)
      (let loop ((cs (string->list x)) (h h))
        (if (null? cs) h (loop (cdr cs) (hash (car cs) h))))))
(define (total next)
  (call-with-input-file f
    (lambda (p)
      (let loop ((n 0) (h 0))
        (let ((x (next p)))
          (if (eof-object? x) (list n h) (loop (+ n 1) (hash x h))))))))
(say (total read-char) (total read-line)
     (total (lambda (p) (read-string 1000 p))))
(delete-file f)
