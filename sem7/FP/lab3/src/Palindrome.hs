module Palindrome (findPalindromes, longestPalindrome) where

import Data.Array (Array, (!), listArray)
import Data.Char (toLower)
import Data.List (sortOn)
import qualified Data.Set as Set

-- Distinct contiguous palindromes of at least three characters, shortest first.
findPalindromes :: String -> [String]
findPalindromes [] = []
findPalindromes text = reverse (snd (foldl collect (Set.empty, []) orderedCandidates))
  where
    size = length text
    original :: Array Int Char
    original = listArray (0, size - 1) text
    normalized = fmap toLower original
    centers = concatMap (\index -> [(index, index), (index, index + 1)]) [0 .. size - 1]
    candidates = concatMap expand centers
    orderedCandidates = sortOn (\(start, value) -> (length value, start)) candidates

    expand (left, right)
        | left >= 0 && right < size && normalized ! left == normalized ! right =
            let lengthHere = right - left + 1
                rest = expand (left - 1, right + 1)
            in if lengthHere >= 3
                then (left, take lengthHere (drop left text)) : rest
                else rest
        | otherwise = []

    collect (seen, found) (_, value)
        | Set.member (map toLower value) seen = (seen, found)
        | otherwise = (Set.insert (map toLower value) seen, value : found)

-- Returns the original, contiguous substring. Only letter case is ignored.
-- For equal lengths the first occurrence wins.
longestPalindrome :: String -> String
longestPalindrome [] = []
longestPalindrome text = take bestLength (drop bestStart text)
  where
    size = length text
    original :: Array Int Char
    original = listArray (0, size - 1) text
    normalized = fmap toLower original
    centers = concatMap (\index -> [(index, index), (index, index + 1)]) [0 .. size - 1]
    (bestStart, bestLength) = foldl choose (0, 0) (map expand centers)

    expand (left, right) = grow left right
    grow left right
        | left >= 0 && right < size && normalized ! left == normalized ! right =
            grow (left - 1) (right + 1)
        | otherwise = (left + 1, right - left - 1)

    choose best@(oldStart, oldLength) candidate@(newStart, newLength)
        | newLength > oldLength = candidate
        | newLength == oldLength && newStart < oldStart = candidate
        | otherwise = best
