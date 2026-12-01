module Main (main) where

import Palindrome (findPalindromes, longestPalindrome)
import System.Exit (exitFailure)
import Test.HUnit (Counts (..), Test (..), assertEqual, runTestTT)
import TextModel (TextDocument (..), normalizeSpaces, parseDocument)

main :: IO ()
main = do
    counts <- runTestTT (TestList tests)
    if errors counts + failures counts == 0 then return () else exitFailure

tests :: [Test]
tests =
    [ TestLabel "odd palindrome" $ TestCase $ assertEqual "odd" "level" (longestPalindrome "level")
    , TestLabel "even palindrome" $ TestCase $ assertEqual "even" "abba" (longestPalindrome "abba")
    , TestLabel "case ignored, original preserved" $ TestCase $ assertEqual "case" "AbBa" (longestPalindrome "xAbBay")
    , TestLabel "first occurrence on tie" $ TestCase $ assertEqual "tie" "aba" (longestPalindrome "aba xyz cdc")
    , TestLabel "empty input" $ TestCase $ assertEqual "empty" "" (longestPalindrome "")
    , TestLabel "spaces normalized" $ TestCase $ assertEqual "spaces" "a b c" (normalizeSpaces " a\t  b\n c ")
    , TestLabel "sentence parsing" $ TestCase $ assertEqual "sentences" 2 (length (documentSentences (parseDocument "One. Two!")))
    , TestLabel "all distinct palindromes" $ TestCase $ assertEqual "all" ["abba"] (findPalindromes "abba")
    , TestLabel "short palindromes omitted" $ TestCase $ assertEqual "minimum length" [] (findPalindromes "aa")
    , TestLabel "repeat shown once" $ TestCase $ assertEqual "unique" ["eve", "level"] (findPalindromes "level, level")
    ]
