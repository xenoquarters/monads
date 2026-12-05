Functors, applicatives and monads

> module Monads where
> import Control.Monad
>

A monad is a monoid in the category of endofunctors.
For our purposes, a monad is an applicative that implements `bind` (>>=).
* fun fact: the bind operator is the Haskell logo

< instance Monad m where
<   return :: a -> m a
<   (>>=) :: m a -> (a -> m b) -> m b

For the very simple cases, a monad allows us to chain together various monadic operations together.
This can also be achieved using the `do` notation, which gives us imperative functional programming.
(https://www.youtube.com/watch?v=QQOJ_7dEJng)

Suppose we want to do a cartesian product of two lists xs and ys:
< cart :: [a] -> [b] -> [(a, b)]
< cart xs ys = [(x, y) | x <- xs, y <- ys]

Using do-notation we can instead rewrite it as:
< cart xs ys =
<   do x <- xs
<      y <- ys
<      return (x, y)


`join` and (>>=)
The `join` function generalises `concat`:
< join :: Monad m => m (m a) -> m a

In a way, `join` flattens a nested monadic structure into a singular structure, similar to `concat`.
< join [[3, 4], [5, 6]]  // [3, 4, 5, 6]
< join Just (Just 5)     // Just 5 

Since we have a generalisation of `concat`, what about `concatMap`?
< concatMap :: (a -> [b]) -> [a] -> [b]
< concatMap = concat . map

`bind` (>>=) generalises `concatMap`! 
< (>>=) :: Monad m => m a -> (a -> m b) -> m b
< mx >>= f = join (fmap f mx)

This relationship between `join` and `bind` is interchangeable: one operation can be defined by the other.
However for our definition of monads we use (>>=) as we saw above.
Going back to our do-notation example we see that
< cart xs ys = [(x, y) | x <- xs, y <- ys]
<            = concatMap (\x -> map (\y -> (x, y)) ys) xs
<            = xs >>= (\x -> map (\y -> (x, y)) ys)
<            = xs >>= (\x -> ys >>= (\y -> return (x, y)))

Realise in line 2 it is similar to `mx >>= f = join (fmap f mx)`. 
Substituting `join` for `concat` we get the last line.