Monads: the `IO` monad and side effects

> module Monad where
> import Control.Monad
  

Monads are all about sequencing an effect.
* Maybe: effect is failure propagation
* IO: monad that lets us interact with the outside world
* State s: monad that lets us have a single variable `s` in the program
* Except err: monad that lets us throw and handle errors of type `err`

`IO ()` operations can be categorised as consumers and producers:
[Producers]
< putStrLn :: String -> IO ()
< print :: Show a => a -> IO ()
< writeFile :: FilePath -> String -> IO ()

[Consumers]
< getChar :: IO Char
< getLine :: IO String
< readFile :: FilePath -> IO String
< readLine :: Read a => IO a
< readLine = fmap read getLine

The `()` is a unit and acts as `void`.
`IO` only does something when it reaches main:
< main :: IO ()
< main = do putStrLn "hello world"

With consumers we can also get input from the user:
< greet :: IO ()
< greet = 
<   do putStrLn "What is your name?"
<      name <- getLine
<      putStrLn ("Hello" ++ name ++ ", nice to meet you!")

For `readLine` we can specify the type it should read in from:
< converse = 
<   do age <- readLine @Int

This sets age to only take in an Int.

`forM` and `forM_` monadic operators
We can have 'for-loop'-like functionality in Haskell. However, if we really think about it, 
iterating through a list to perform an act is pretty much the same as mapping over a list. So we get:
< forM xs f = mapM f xs
where mapM is the monad equivalent of `map`. The arguments are flipped as well.

We use `forM_` where we do not want the results of the for-loop.
This is best for *side effects* such as printing/logging where we do not care about side effects.


Side effects
In functional programming, functions are pure: given the same inputs they always return the same output
without modifying global state or interacting with the external environment.
Side effects refer to actions beyong computing values such as reading user input/files or producing non-deterministic outcomes.

Monads formalise how effects interact from its type signatures, e.g.
< safeDiv :: Float -> Float -> Maybe Float
In this case, the `Maybe` monad handles failure effects that crash or throw exceptions, without crashing the main program.

