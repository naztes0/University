module TextModel
    ( Symbol (..)
    , WordToken (..)
    , Punctuation (..)
    , Sentence (..)
    , TextDocument (..)
    , normalizeSpaces
    , parseDocument
    ) where

newtype Symbol = Symbol Char deriving (Eq, Show)
newtype WordToken = WordToken [Symbol] deriving (Eq, Show)
newtype Punctuation = Punctuation Symbol deriving (Eq, Show)
data Sentence = Sentence [WordToken] (Maybe Punctuation) deriving (Eq, Show)
data TextDocument = TextDocument
    { documentText :: String
    , documentSentences :: [Sentence]
    } deriving (Eq, Show)

-- Convert tabs, line breaks, and runs of spaces to one space.
normalizeSpaces :: String -> String
normalizeSpaces = unwords . words

parseDocument :: String -> TextDocument
parseDocument raw = TextDocument cleaned (collect cleaned [] [])
  where
    cleaned = normalizeSpaces raw

    collect [] current finished =
        reverse (finish Nothing current finished)
    collect (char:rest) current finished
        | char `elem` (".!?" :: String) =
            collect rest [] (finish (Just (Punctuation (Symbol char))) current finished)
        | otherwise = collect rest (char:current) finished

    finish mark current finished
        | null tokens = finished
        | otherwise = Sentence tokens mark : finished
      where
        tokens = map (WordToken . map Symbol) (words (reverse current))
