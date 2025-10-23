;;; examples.el --- Examples/tests for Sparkly Stats  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

;; SPDX-License-Identifier: GPL-3.0-or-later

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published
;; by the Free Software Foundation, either version 3 of the License,
;; or (at your option) any later version.
;;
;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this file. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; Examples-slash-regression-tests for Sparkly Stats functions.
;;
;;;; Running the tests
;;
;;;;; From here
;;
;; To interactively run all examples as tests:
;;
;; 1. (eval-buffer)                   ;<--C-x C-e
;;
;; 2. then either:
;;       M-x sparkly-stats-dev-run-all-tests
;;    or:
;;       M-x ert                      ; then add: "^sparkly-stats-"
;;    or:
;;      (ert "^sparkly-stats-")       ;<--C-x C-e
;;
;;    (See variable ‘ert-select-tests’ for other selectors,
;;     such as :new, :failed, etc.)
;;
;;;;; From the command line
;;
;; At the root of sparkly, execute:
;;
;;   ./run-tests.sh
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 'exemplify-ert)
(require 'dash)
(require 'ert)
(require 'f)
(require 'sparkly-stats (->> (f-this-file)  f-parent  f-parent
                             (f-expand "sparkly-stats")))


;;;; Commands

(defun sparkly-stats-dev-run-all-tests ()
  "Run all available ERT tests interactively."
  (interactive)
  (ert-run-tests-interactively "^sparkly-stats-"))


;;;; Examples
;;;;; Core

(exemplify-ert sparkly-stats-report
  ;;;; Common usage
  (sparkly-stats-report :num 1
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-18 Fri] |       5 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-22 Tue] |       2 |")
  => "\
[2042-04-18 Fri]--[2042-04-22 Tue] (5 days)
 mode    median    average    sum
 5       5         5.0        25

   ▅
▅▅_█▂
b   e

▁_▁__▂_______▁
0           13
"
  ;;;; Tweak vertical stretching
  (sparkly-stats-report :num 1 :rng-args '(:lns 4) :frq-args '(:fac .5)
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-18 Fri] |       5 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-22 Tue] |       2 |")
  => "\
[2042-04-18 Fri]--[2042-04-22 Tue] (5 days)
 mode    median    average    sum
 5       5         5.0        25

   █
   █
▄▄ █
██_█▅
b   e

▄_▄__█_______▄
0           13
"
  ;;;; Larger example, with latest dates first
  (sparkly-stats-report :num 1
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-18 Fri]--[2042-05-03 Sat] (16 days)
 mode    median    average    sum
 (0 42)  9         15.81      253

      ▂  ▂  ▂ ▂
      █  █  █ █
      █▃ █  █ █
      ██ █  █ █
   ▅  ██▆█  █▆█
▅▅_█▂_████__███▅
beg          end

▄_▁__▃_______▁▂____________▁______________▄
0                                        42
"

  ;;;; Same, but restricting the dates range
  ;;;;; Only the beginning
  (sparkly-stats-report :num 1 :beg "2042-04-28"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-28 Mon]--[2042-05-03 Sat] (6 days)
 mode    median    average    sum
 (0 42)  9.5       17.17      103

  ▂ ▂
  █ █
  █ █
  █ █
  █▆█
__███▅
b    e

▂____▁________▁___________________________▂
0                                        42
"
  ;;;;; Only the end
  (sparkly-stats-report :num 1 :end "2042-04-29"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-18 Fri]--[2042-04-29 Tue] (12 days)
 mode    median    average    sum
 0       5         12.5       150

      ▂  ▂
      █  █
      █▃ █
      ██ █
   ▅  ██▆█
▅▅_█▂_████__
beg      end

▄_▁__▂_______▁▁____________▁______________▂
0                                        42
"

  ;;;;; Both the beginning and the end
  (sparkly-stats-report :num 1 :beg "2042-04-22" :end "2042-04-29"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-22 Tue]--[2042-04-29 Tue] (8 days)
 mode    median    average    sum
 0       8         15.88      127

  ▂  ▂
  █  █
  █▃ █
  ██ █
  ██▆█
▂_████__
beg  end

▃_▁___________▁____________▁______________▂
0                                        42
"

  ;;;;; Same, but with dates that are outside the table's range
  (sparkly-stats-report :num 1 :beg "2042-04-01" :end "2042-05-31"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-01 Tue]--[2042-05-31 Sat] (61 days)
 mode    median    average    sum
 0       0         4.15       253

                       ▂  ▂  ▂ ▂
                       █  █  █ █
                       █▃ █  █ █
                       ██ █  █ █
                    ▅  ██▆█  █▆█
_________________▅▅_█▂_████__███▅____________________________
beg                                                       end

▁
█
█
█
█
█
█_▁__▃_______▁▂____________▁______________▄
0                                        42
"

  ;;;;; Include weekday frequencies — report #2
  (sparkly-stats-report :num 2
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-03 Sat] |       5 |
                              | [2042-05-02 Fri] |      42 |
                              | [2042-05-01 Thu] |      14 |
                              | [2042-04-30 Wed] |      42 |
                              | [2042-04-27 Sun] |      42 |
                              | [2042-04-26 Sat] |      14 |
                              | [2042-04-25 Fri] |      27 |
                              | [2042-04-24 Thu] |      42 |
                              | [2042-04-22 Tue] |       2 |
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  => "\
[2042-04-18 Fri]--[2042-05-03 Sat] (16 days)
 mode    median    average    sum
 (0 42)  9         15.81      253

      ▂  ▂  ▂ ▂
      █  █  █ █
      █▃ █  █ █
      ██ █  █ █
   ▅  ██▆█  █▆█
▅▅_█▂_████__███▅
beg          end

▄_▁__▃_______▁▂____________▁______________▄
0                                        42

    ▂
    █
    █
   ██
  ▂██ ▂
  ███ █
  ███ █
  █████
▅ █████
█▂█████
MTWTFSS
"

  ;;;;; Dates, if passed, must be strings in YYYY-MM-DD format
  (sparkly-stats-report :beg '2042-04-15
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  !!> error

  (sparkly-stats-report :beg "20420415"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  !!> error

  (sparkly-stats-report :end "[2042-04-22 Tue]"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  !!> error

  ;;;; With no :tbl passed — and no org table at point
  (sparkly-stats-report) !!> error)


;;;;; Support
;;;;;; Statistics

(exemplify-ert sparkly-stats--average
  (sparkly-stats--average '(1 5 7))   => 4.33
  (sparkly-stats--average '(1 5 6 9)) => 5.25)

(exemplify-ert sparkly-stats--median
  (sparkly-stats--median '(1 7 5))   => 5
  (sparkly-stats--median '(1 6 9 5)) => 5.5
  (sparkly-stats--median '(1 6 9 8)) => 7)

(exemplify-ert sparkly-stats--mode
  (sparkly-stats--mode '(1 2 1 3)) => 1
  (sparkly-stats--mode '(1 2 1 2)) => '(1 2)
  (sparkly-stats--mode '(1 2 3 4)) => '(1 2 3 4)
  (sparkly-stats--mode '(1 2 3 3)) => 3)

(exemplify-ert sparkly-stats--roundf
  (sparkly-stats--roundf float-pi 2) => 3.14
  (sparkly-stats--roundf float-pi 4) => 3.1416)

(exemplify-ert sparkly-stats--num-digits
  (sparkly-stats--num-digits   0)  => 1
  (sparkly-stats--num-digits   1)  => 1
  (sparkly-stats--num-digits   9)  => 1
  (sparkly-stats--num-digits  10)  => 2
  (sparkly-stats--num-digits  99)  => 2
  (sparkly-stats--num-digits  100) => 3
  (sparkly-stats--num-digits -99)  => 2
  (sparkly-stats--num-digits -100) => 3)


;;;;;; Date operations

(exemplify-ert sparkly-stats--date-range-length
  (sparkly-stats--date-range-length "2042-04-18" "2042-04-20") => 3
  (sparkly-stats--date-range-length "2042-04-20" "2042-04-18") => 3
  (sparkly-stats--date-range-length "2042-04-18" "2042-04-18") => 1
  (sparkly-stats--date-range-length "2042-04-18" "2043-04-17") => 365)

(exemplify-ert sparkly-stats--date-add-days
  (sparkly-stats--date-add-days "2042-04-18"  2) => "2042-04-20"
  (sparkly-stats--date-add-days "2042-04-30"  2) => "2042-05-02"
  (sparkly-stats--date-add-days "2042-04-03" -3) => "2042-03-31"
  (sparkly-stats--date-add-days "2042-04-03"  0) => "2042-04-03"
  (sparkly-stats--date-add-days "2042-12-31"  1) => "2043-01-01")

(exemplify-ert sparkly-stats--date-org-to-iso
  (sparkly-stats--date-org-to-iso "[2042-04-18 Fri]") => "2042-04-18")

(exemplify-ert sparkly-stats--date-iso-to-org
  (sparkly-stats--date-iso-to-org "2042-04-18") => "[2042-04-18 Fri]")

(exemplify-ert sparkly-stats--date-iso-to-dow
  (sparkly-stats--date-iso-to-dow "2042-04-18") => "Fri")


;;;; Wrapping up

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; examples.el ends here
