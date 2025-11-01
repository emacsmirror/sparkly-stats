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

  ;;;;; Range of one month, shown wrapped in the middle
  ;;    (requires sparkly 0.3.0)
  (sparkly-stats-report :num 1 :beg "2042-04-16" :end "2042-05-15"
                        :rng-args '(:wrp 15)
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
[2042-04-16 Wed]--[2042-05-15 Thu] (30 days)
 mode    median    average    sum
 0       0         8.43       253

        ▂  ▂  ▂
        █  █  █
        █▃ █  █
        ██ █  █
     ▅  ██▆█  █
__▅▅_█▂_████__█
 ▂
 █
 █
 █
▆█
██▅____________


▂
█
█_▁__▃_______▁▂____________▁______________▄
0                                        42
"

  ;;;;; Range of one month, using alternative bars
  ;;    (requires sparkly 0.3.0)
  (let ((sparkly-bars "_░▒▓█"))
    (sparkly-stats-report :num 1 :beg "2042-04-16" :end "2042-05-15"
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
                                | [2042-04-18 Fri] |       5 |"))
  => "\
[2042-04-16 Wed]--[2042-05-15 Thu] (30 days)
 mode    median    average    sum
 0       0         8.43       253

        ▒  ▒  ▒ ▒
        █  █  █ █
        █  █  █ █
        █  █  █ █
        █▓ █  █ █
        ██ █  █ █
        ██ █  █ █
     ░  ██▒█  █▒█
     █  ████  ███
  ░░ █  ████  ███░
__██_█▒_████__████____________
beg                        end

▒
█
█
█
█_░__▓_______░▒____________░______________█
0                                        42
"


  ;;;; Different input formats — :tbl is flexible!
  ;;;;; Other date formats are accepted
  (sparkly-stats-report :num 1
                        :tbl "| Date                   | Flanges |
                              |------------------------+---------|
                              | 2042-04-18             |       5 |
                              | [2042-04-19 Sat]       |       5 |
                              | <2042-04-21 Mon>       |      13 |
                              | [2042-04-22 Tue 21:42] |       2 |")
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

  ;;;;; Other key–value structures are accepted
  ;;;;;; List of Lists
  (sparkly-stats-report
   :num 1 :tbl '(("Date" "Flanges")
                 ("2042-04-18"   5)
                 ("2042-04-19"   5)
                 ("2042-04-21"  13)
                 ("2042-04-22"   2)))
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

  ;;;;;; TSV
  (sparkly-stats-report
   :num 1 :tbl "\
Date	Flanges
2042-04-18	5
2042-04-19	5
2042-04-21	13
2042-04-22	2")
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

  ;;;;;; CSV
  (sparkly-stats-report
   :num 1 :tbl "\
Date,Flanges
2042-04-18,5
2042-04-19,5
2042-04-21,13
2042-04-22,2")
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

  ;;;;;; 2D Hash Table
  (sparkly-stats-report
   :num 1 :tbl (h* "2042-04-18" (h* "Date" "2042-04-18" "Flanges" "5")
                   "2042-04-19" (h* "Date" "2042-04-19" "Flanges" "5")
                   "2042-04-21" (h* "Date" "2042-04-21" "Flanges" "13")
                   "2042-04-22" (h* "Date" "2042-04-22" "Flanges" "2")))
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

  ;;;;;; 1D Hash Table
  (sparkly-stats-report
   :num 1 :tbl (h* "2042-04-18"  5 "2042-04-19" 5
                   "2042-04-21" 13 "2042-04-22" 2))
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

  ;;;;;; Association List
  (sparkly-stats-report
   :num 1 :tbl '(("2042-04-18" .  5) ("2042-04-19" . 5)
                 ("2042-04-21" . 13) ("2042-04-22" . 2)))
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

  ;;;;;; Property List
  (sparkly-stats-report
   :num 1 :tbl '("2042-04-18"  5 "2042-04-19" 5
                 "2042-04-21" 13 "2042-04-22" 2))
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

  ;;;;;; Key–Value Lines
  (sparkly-stats-report
   :num 1  ; none of these need to be sorted, by the way:
   :tbl "\
2042-04-21 = 13
2042-04-19 =  5
2042-04-18 =  5
2042-04-22 =  2")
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

  ;;;; Reports
  ;;;;; Exclude sparks — report #0
  (sparkly-stats-report :num 0
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-03-23 Sun] |       3 |
                              | [2042-03-23 Sun] |       3 |
                              | [2042-03-21 Fri] |       6 |
                              | [2042-03-20 Thu] |       6 |
                              | [2042-03-19 Wed] |       3 |
                              | [2042-03-18 Tue] |       3 |
                              | [2042-03-11 Tue] |       6 |
                              | [2042-03-10 Mon] |       3 |
                              | [2042-03-09 Sun] |       6 |
                              | [2042-03-08 Sat] |      12 |
                              | [2042-03-07 Fri] |       6 |
                              | [2042-03-06 Thu] |       6 |
                              | [2042-03-05 Wed] |       6 |
                              | [2042-03-04 Tue] |       6 |
                              | [2042-03-03 Mon] |       8 |
                              | [2042-03-02 Sun] |       2 |
                              | [2042-03-01 Sat] |       7 |")
  => "\
[2042-03-01 Sat]--[2042-03-23 Sun] (23 days)
 mode    median    average    sum
 6       3         3.87       89
"

  (sparkly-stats-report :num 0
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
"

  ;;;;; Include weekday frequencies — report #2
  (sparkly-stats-report :num 2
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-03-23 Sun] |       3 |
                              | [2042-03-23 Sun] |       3 |
                              | [2042-03-21 Fri] |       6 |
                              | [2042-03-20 Thu] |       6 |
                              | [2042-03-19 Wed] |       3 |
                              | [2042-03-18 Tue] |       3 |
                              | [2042-03-11 Tue] |       6 |
                              | [2042-03-10 Mon] |       3 |
                              | [2042-03-09 Sun] |       6 |
                              | [2042-03-08 Sat] |      12 |
                              | [2042-03-07 Fri] |       6 |
                              | [2042-03-06 Thu] |       6 |
                              | [2042-03-05 Wed] |       6 |
                              | [2042-03-04 Tue] |       6 |
                              | [2042-03-03 Mon] |       8 |
                              | [2042-03-02 Sun] |       2 |
                              | [2042-03-01 Sat] |       7 |")
  => "\
[2042-03-01 Sat]--[2042-03-23 Sun] (23 days)
 mode    median    average    sum
 6       3         3.87       89

       ▄
▇▂█▆▆▆▆█▆▃▆______▃▃▆▆_▃
beg                 end

▇_▁▄__█▁▁___▁
0          12

     ▃
▃▇▁▄▄█▃
███████
MTWTFSS
"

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

  ;;;;; Include weekday and monthly frequencies — report #3
  ;; (we also tweak the vertical sizes of these two)
  (sparkly-stats-report :num 3
                        :wdf-args '(:fac .05)
                        :mof-args '(:fac .05)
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

    ▆
  ▁▆█ ▁
  ███▂█
▅▁█████
MTWTFSS

   ▅
   █
   █
   █
   █
   █
   █
   ██
   ██
___██_______
JFMAMJJASOND
"

  ;;;;; Include all frequencies, fit some side by side — report #6
  ;; (we also tweak all vertical sizes)
  (sparkly-stats-report :num 6
                        :wkf-args '(:fac .05) :mof-args '(:fac .05)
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

   ▅
   █
   █
   █
   █                   ▂                     ▂  ▂  ▂
   █                   █                     █  █  █
   █                   █                     █▃ █  █
   ██                  █                     ██ █  █
   ██                 ▆█                  ▅  ██▆█  █
___██_______          ██▅______________▅▅_█▂_████__█_         ▂
JFMAMJJASOND          d01                         d31         █
                                                              █
                █                                            ██
                █▁                                          ▂██ ▂
                ██                                          ███ █
                ██                                          ███ █
                ██                                          █████
                ██                                        ▅ █████
_______________▄██___________________________________     █▂█████
W01                                               W53     MTWTFSS
"

  ;;;;; Same, but building the input with sparkly-stats-seq->ht
  (let* ((beg "2042-04-18")
         (seq '(5 5 0 13 2 0 42 27 14 42 0 0 42 14 42 5))
         (htb (sparkly-stats-seq->ht beg seq)))
    (sparkly-stats-report :tbl htb :num 6
                          :wkf-args '(:fac .05)
                          :mof-args '(:fac .05)))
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

   ▅
   █
   █
   █
   █                   ▂                     ▂  ▂  ▂
   █                   █                     █  █  █
   █                   █                     █▃ █  █
   ██                  █                     ██ █  █
   ██                 ▆█                  ▅  ██▆█  █
___██_______          ██▅______________▅▅_█▂_████__█_         ▂
JFMAMJJASOND          d01                         d31         █
                                                              █
                █                                            ██
                █▁                                          ▂██ ▂
                ██                                          ███ █
                ██                                          ███ █
                ██                                          █████
                ██                                        ▅ █████
_______________▄██___________________________________     █▂█████
W01                                               W53     MTWTFSS
"

  ;;;; Coercion to zero
  ;; Non-numeric values are coerced to zero
  (sparkly-stats-report :wkf-args '(:fac .05)
                        :mof-args '(:fac .05)
                        :num 1 :tbl "\
| Date             | Flanges |
|------------------+---------|
| [2042-05-03 Sat] |       ? |
| [2042-05-02 Fri] |      42 |
| [2042-05-01 Thu] |      14 |
| [2042-04-30 Wed] |     nil |
| [2042-04-27 Sun] |     N/A |
| [2042-04-26 Sat] |      14 |
| [2042-04-25 Fri] |      27 |
| [2042-04-24 Thu] |     foo |
| [2042-04-22 Tue] |       t |
| [2042-04-21 Mon] |         |
| [2042-04-19 Sat] |       5 |
| [2042-04-18 Fri] |       5 |
")
  => "\
[2042-04-18 Fri]--[2042-05-03 Sat] (16 days)
 mode    median    average    sum
 0       0         6.69       107

              ▂
              █
       ▃      █
       █      █
       █▆    ▆█
▅▅_____██____██_
beg          end

▂
█____▂________▂____________▁______________▁
0                                        42
"

  ;;;; Corner cases
  ;;;;; Just one day
  (sparkly-stats-report :num 0
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-01 Thu] |      14 |")
  => "\
[2042-05-01 Thu] (1 day)
 mode    median    average    sum
 14      14        14.0       14
"

  (sparkly-stats-report :num 6
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-05-01 Thu] |      14 |")
  => "\
[2042-05-01 Thu] (1 day)
 mode    median    average    sum
 14      14        14.0       14

▆
█
beg

▁
14

    ▆                 ▆
____█_______          █______________________________
JFMAMJJASOND          d01                         d31

                 ▆                                           ▆
_________________█___________________________________     ___█___
W01                                               W53     MTWTFSS
"

  ;;;; Errors
  ;;;;; Dates, if passed, must be strings: ISO 8601 or org timestamps
  (sparkly-stats-report :beg '2042-04-15
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  !!> wrong-type-argument

  (sparkly-stats-report :beg "20420415"
                        :tbl "| Date             | Flanges |
                              |------------------+---------|
                              | [2042-04-21 Mon] |      13 |
                              | [2042-04-19 Sat] |       5 |
                              | [2042-04-18 Fri] |       5 |")
  !!> error

  ;;;;; With no :tbl passed — and no org table at point
  (sparkly-stats-report) !!> error)


;;;;; Make input

(exemplify-ert sparkly-stats-seq->ht
  (sparkly-stats-seq->ht "2042-11-01" '(2 7 18 5 3 0 1))
  H=> (h* "2042-11-01" 2
          "2042-11-02" 7
          "2042-11-03" 18
          "2042-11-04" 5
          "2042-11-05" 3
          "2042-11-06" 0
          "2042-11-07" 1)

  (sparkly-stats-seq->ht "[2042-11-01 Sat]" ["2" 7 "18" 5 "3" 0 1])
  H=> (h* "2042-11-01" 2
          "2042-11-02" 7
          "2042-11-03" 18
          "2042-11-04" 5
          "2042-11-05" 3
          "2042-11-06" 0
          "2042-11-07" 1)

  (sparkly-stats-seq->ht "[2042-11-01 Sat]" '("2" t "N/A" nil "" :zero 1))
  H=> (h* "2042-11-01" 2
          "2042-11-02" 0
          "2042-11-03" 0
          "2042-11-04" 0
          "2042-11-05" 0
          "2042-11-06" 0
          "2042-11-07" 1)

  (sparkly-stats-seq->ht "2042-11-01" "Not a list or a vector") !!> error)


;;;;; Support
;;;;;; Parse input

(exemplify-ert sparkly-stats--input-as-1d-htbl
  ;;;; Make sure that reading org tables is robust to hlines
  ;;;;; String directly passed, or at point
  (let* ((tbl1 "| Date             | Flanges |
                | [2042-04-21 Mon] |      13 |
                | [2042-04-19 Sat] |       5 |
                | [2042-04-18 Fri] |       5 |")
         (tbl2 "| Date             | Flanges |
                |------------------+---------|
                | [2042-04-21 Mon] |      13 |
                | [2042-04-19 Sat] |       5 |
                | [2042-04-18 Fri] |       5 |")
         (tbl3 "| Date             | Flanges |
                |------------------+---------|
                | [2042-04-21 Mon] |      13 |
                |------------------+---------|
                | [2042-04-19 Sat] |       5 |
                |------------------+---------|
                | [2042-04-18 Fri] |       5 |"))
    (h= (sparkly-stats--input-as-1d-htbl tbl1)
        (sparkly-stats--input-as-1d-htbl tbl2)
        (sparkly-stats--input-as-1d-htbl tbl3)))
  => t

  ;;;;; Corresponding output of org-sbe
  (let* ((tbl1 "((\"Date\" \"Flanges\") (\"[2042-04-21 Mon]\" 13) \
(\"[2042-04-19 Sat]\" 5) (\"[2042-04-18 Fri]\" 5))")
         (tbl2 "((\"[2042-04-21 Mon]\" 13) (\"[2042-04-19 Sat]\" 5) \
(\"[2042-04-18 Fri]\" 5))")
         (tbl3 "((\"Date\" \"Flanges\") hline (\"[2042-04-21 Mon]\" 13) \
hline (\"[2042-04-19 Sat]\" 5) hline (\"[2042-04-18 Fri]\" 5))"))
    (h= (sparkly-stats--input-as-1d-htbl tbl1)
        (sparkly-stats--input-as-1d-htbl tbl2)
        (sparkly-stats--input-as-1d-htbl tbl3)))
  => t)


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
  (sparkly-stats--date-range-length "2042-01-01" "2046-12-31") => (1+ (* 365 5))
  (sparkly-stats--date-range-length "2042-04-18" "2043-04-17") => 365
  (sparkly-stats--date-range-length "2042-03-01" "2042-03-31") => 31
  (sparkly-stats--date-range-length "2042-04-18" "2042-04-20") => 3
  (sparkly-stats--date-range-length "2042-04-20" "2042-04-18") => 3
  (sparkly-stats--date-range-length "2042-04-18" "2042-04-18") => 1)

(exemplify-ert sparkly-stats--date-add-days
  (sparkly-stats--date-add-days "2042-03-01" 30) => "2042-03-31"
  (sparkly-stats--date-add-days "2042-04-18"  2) => "2042-04-20"
  (sparkly-stats--date-add-days "2042-04-30"  2) => "2042-05-02"
  (sparkly-stats--date-add-days "2042-04-03" -3) => "2042-03-31"
  (sparkly-stats--date-add-days "2042-04-03"  0) => "2042-04-03"
  (sparkly-stats--date-add-days "2042-12-31"  1) => "2043-01-01")

(exemplify-ert sparkly-stats--date-org-to-iso
  (sparkly-stats--date-org-to-iso "[2042-10-17 Fri]") => "2042-10-17")

(exemplify-ert sparkly-stats--date-iso-to-org
  (sparkly-stats--date-iso-to-org "2042-10-17") => "[2042-10-17 Fri]")


;;;;;; String operations

(exemplify-ert sparkly-stats-string-paste
  ;;;; with two strings
  (sparkly-stats-string-paste " = " "a\nb\nc" "d\ne\nf")
  => "\
a = d
b = e
c = f"
  (sparkly-stats-string-paste "   " "a\nb\nc" "d\ne\nf")
  => "\
a   d
b   e
c   f"
  (sparkly-stats-string-paste "   " "a\nb\nc" "d\ne")
  => "\
a
b   d
c   e"
  (sparkly-stats-string-paste "   " "a\nb" "c\nd\ne")
  => "\
    c
a   d
b   e"
  (sparkly-stats-string-paste "   " " a\n b\nc" "d\ne")
  => "\
 a
 b   d
c    e"
  (sparkly-stats-string-paste "   " "a\nb" " c\n d\ne")
  => "\
     c
a    d
b   e"

  ;;;; with three or more strings
  (sparkly-stats-string-paste ":" "a\n z" "b\n c\nd" "  e\n f  ")
  => "\
  :b
a : c:  e
 z:d : f  "
  (sparkly-stats-string-paste "  ←→  " "a\n z" "b\n c\nd" "  e\n f  ")
  => "\
    ←→  b
a   ←→   c  ←→    e
 z  ←→  d   ←→   f  "
  (sparkly-stats-string-paste " " "3\n2\n1" "4\n3\n2\n1" "2\n1")
  => "\
  4
3 3
2 2 2
1 1 1"
  (sparkly-stats-string-paste "  " "2\n1" "X\n2\n1" "2\n1" "Y\n2\n1" "2\n1")
  => "\
   X     Y
2  2  2  2  2
1  1  1  1  1")


;;;; Wrapping up

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; examples.el ends here
