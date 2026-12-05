Functors, applicatives and monads

> module Monads where
> import Control.Monad
>

We first visit the definitions:
Functors implement `fmap`:
< instance Functor f where
<   fmap :: (a -> b) -> f a -> f b

Functors also come with some laws:
< fmap id mx = mx 
< fmap f . fmap g = fmap (f . g)

Applicatives

Monads implement `bind`:
< class Applicative m => Monad m where
<   pure :: a -> m a
<   (>>=) :: m a -> (a -> m b) -> m b

Monads also come with extra laws:
< return x >>= f = f x
< mx >>= return  = f x                        // return has no effect on computation
< (mx >>= f) >>= g = mx >>= (\x -> f x >>= g) // associative

`liftM` and `fmap`
How do we get the functionality of `fmap` in monads?
< map f xs = concatMap (pure . f) xs
When we generalise this we get `liftM`.

(>=>) fish operator and (.) function composition
(>=>) is used to compose two functions that returns a monadic value.
< (>=>) :: Monad m => (a -> m b) -> (b -> m c) -> (a -> m c)
< (f >=> g) x = f x >>= g

Then we could rewrite our monadic laws as such:
< return >=> f = f x                    // id . f = f
< f >=> return = f x                    // f . id = f
< (f >=> g) >=> h = f >=> (g >=> h)     // (f . g) . h = f . (g . h)


As we may know, lists and Maybes are monadic structures:
< instance Monad [] where
<   return :: a -> [a]
<   return x = [x]
<   (>>=) :: [a] -> (a -> [b]) -> [b]
<   xs >>= f = concatMap f xs

< instance Monad Maybe where
<   return :: a -> [a]
<   return = Just
<   (>>=) :: Maybe a -> (a -> Maybe b) -> Maybe b
<   Nothing >>= _ = Nothing
<   Just x >>= f = f x

Now we see more of what (>>=) actually does.
(>>=) achieves some form of function composition between computations under some `m`.
* For Maybes we ignore the explicit handling of Nothing when computations may fail.
* It instead short circuits and returns Nothing early.

