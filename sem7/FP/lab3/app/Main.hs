module Main (main) where

import Control.Exception (IOException, try)
import Palindrome (findPalindromes, longestPalindrome)
import System.Environment (getArgs)
import System.IO (hFlush, stdout)
import TextModel (TextDocument (..), parseDocument)

main :: IO ()
main = do
    arguments <- getArgs
    path <- case arguments of
        [filePath] -> return filePath
        _ -> do
            putStr "Text file path (Enter for data/sample-text.txt): "
            hFlush stdout
            entered <- getLine
            return (if null entered then "data/sample-text.txt" else entered)
    result <- try (readFile path) :: IO (Either IOException String)
    case result of
        Left problem -> putStrLn ("Cannot read file: " ++ show problem)
        Right raw -> do
            let document = parseDocument raw
                palindromes = findPalindromes (documentText document)
                palindrome = longestPalindrome (documentText document)
            if null (documentText document)
                then putStrLn "The file contains no text."
                else do
                    putStrLn "Found palindromes (length 3 or more):"
                    if null palindromes
                        then putStrLn "None found."
                        else mapM_ (\value -> putStrLn (show value ++ " — length " ++ show (length value))) palindromes
                    putStrLn ""
                    putStrLn ("Longest palindrome: " ++ show palindrome)
                    putStrLn ("Length: " ++ show (length palindrome))
