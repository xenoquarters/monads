Monads: the `State` monad

> module Monad where
> import Control.Monad.State
>

So far, Haskell do not really have "variables" that are mutable. With `State` we get access to mutability.
< newtype State s a = State { runState :: s -> (a, s) }
< get :: State s s
< put :: s -> State s ()
Here, `s` is the state of the system being passed through computation, and
      `a` is the produced result of the specific step of computation.

Unlike `IO` we can leave the state at any time:
< runState :: State s a -> s -> (a, s)
< evalState :: State s a -> s -> a
< execState :: State s a -> s -> s

Examples:
< runState get 6 = (6, 6)
< runState (put 5) 6 = ((), 5)
< runState (do x <- get; put 3; return x) 10 = (10, 3) 


(>>) "then / sequence operator" and (>>=) "bind operator"
Side effects are somewhat related to (>>). It chains together two monadic actions, but ignores the "return" value
but executes the side effects.
In comparison, (>>=) passes the unwrapped value from the first action to the next action.
< (>>)  :: Monad m => m a -> m b        -> m b
< (>>=) :: Monad m => m a -> (a -> m b) -> m b

< mx >> my = mx >>= (\_ -> my)
This is equivalent to `do mx; my`. mx >> my = do mx; my. It is also the monadic equivalent of `seq`.

In the context of `State` this let us define some useful laws:
< get >> get = get                      // two `get`s in a row does nothing extra
< get >>= put = return ()               // passing the output of `get` to `put` does nothing
< put x >> get = put x >> return x      // `put` then immediately `get` is the same as returning `put`
< put x >> put y = put y                // two `put`s is no different from just doing the second `put`

`modify` in `State` monad
This lets us update the state using a function f:
< modify :: (s -> s) -> State s ()
< modify f = 
<   do x <- get
<   put (f x)


Building a pseudo-random number generator
-----------------------------------------
< type Seed = Int
< type Rand a = State Seed a
< runRandom :: Rand a -> Seed a -> a
< runRandom = evalState

Then to build a random number generator we take in a seed and do some computations:
< random :: Rand Double
< random =
<   do seed <- get
<   let seed' = (1103515245 * seed + 12345) `mod` 2147483648
<   put seed'
<   return (fromIntegral seed' / 2147483648)
The `get` and `put` first takes in whatever number (seed) is in the state, does some computations, 
then `put`s it back into the state as an updated state.

Then we can define a function `randInt` that generates a random number within a range:
< randInt :: (Int, Int) -> Rand Int
< randInt (lo, hi) = 
< do u <- random
<    return (lo + floor (u * fromIntegral (hi - lo + 1)))

This allows us to create functions like rolling dice or flipping coins:
< rollDie :: Rand Int
< rollDie = randInt (1, 6)

< flipCoin :: Rand Bool
< flipCoin = fmap (==1) (randInt (0, 1))

`replicateM`, the monadic equivalent of `replicate`
If we wanted to repeat something multiple times, we could do the following:
< rollDice :: Int -> Rand [Int]
< rollDice n = replicateM n rollDie

With this, we have a list of random numbers. Suppose we want to be able to pick a random dice from it:
< pick :: [a] -> Rand a
< pick xs = 
<   do i <- randInt (0, length xs - 1)
<   return (xs !! i)
or equivalently, we could rewrite this as:
< pick xs = fmap (xs !!) (randInt (0, length xs - 1))

We could also shuffle lists by generating a list of random orderings and zipping them with our randomised list:
< shuffle :: [a] -> Rand [a]
< shuffle xs = 
< do is <- replicateM (length xs) random
<    let xs' = zip is xs
<    let ys = sortOn fst xs'
<    return (map snd ys)


`liftM2` and the generalisation of `cart`, the cartesian product
We first examine the definition of `liftM2`:
< liftM2 :: Monad m => (a -> b -> c) -> m a -> m b -> m c
< liftM2 f mx my = 
<   do x <- mx
<      y <- my
<      return (f x y)

This looks very similar to `cart`:
< cart :: [a] -> [b] -> [(a, b)]
< cart xs ys = 
<   do x <- xs
<      y <- ys
<      return (x, y)

In this instance, f x y = (x, y) which means f = (,):
< cart = liftM2 (,)

We now see the first instance where we can replace certain structures/patterns of do-blocks into a single function.
It is not really necessary to use them (do-blocks might be clearer) but it can be more succinct.
Where is this used? In our example we used the `replicateM` function:
< replicateM :: Monad m => Int -> m a -> m [a]
< replicateM 0 _ = return []
< replicateM n mx = 
<   do x <- mx
<      xs <- replicateM (n-1) mx
<      return (x:xs)

Comparing with liftM2 we get that
< replicateM 0 _ = return []
< replicateM n mx = liftM2 (:) mx (replicateM (n-1) mx)

