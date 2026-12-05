Monads: `Except` and error handling

> module Monad where
> import Control.Monad.Except
  

With `Except` we now have better functionality in error handling as compared to using `Maybe`s.
There is another monad `Either` which work very similarly (and we'll slowly figure out what they all do!)
< class Monad m => MonadError e (m :: Type -> Type) | m -> e where
<   throwError :: e -> m a
<   catchError :: m a -> (e -> m a) -> m a

This definition is a bit confusing, instead we create our own instance of it:
< throwError :: err -> Except err a
< catchError :: Except err a -> (err -> Except err a) -> Except err a
< runExcept :: Except err a -> Either err a
                               ^^^^^^ this is an Either!

Suppose we have a custom evalator first using `Maybe`s that handles various errors:
< data Expr = Val Int | Var String | Add Expr Expr | Mul Expr Expr | Div Expr Expr

< eval :: Expr -> Map String Int -> Maybe Int
- eval (Val n) ctx = return n
< eval (Var v) ctx = Map.lookup v ctx 
< eval (Add e1 e2) = 
<   do m <- eval e1 ctx
<      n <- eval e2 ctx
<      guard (not (m >= 0 && n >= 0) || m + n >= 0) 
<      return (m+n)
- eval (Mul e1 e2) ctx = liftM2 (*) (eval e1 ctx) (eval e2 ctx)
< eval (Div e1 e2) ctx = 
<   do m <- eval e1 ctx
<      n <- eval e2 ctx
<      guard (n /= 0)
<      return (div m n)

More notably we use `guard` to check for the given predicates: if the guard returns True then the whole do-block returns Nothing. 
However, this means all errors will result in Nothing:
< eval (Div (Var "x") (Val 0)) Map.empty = Nothing
This has two errors: "x" is not defined, and there is a div by 0.

So now we define a better error type:
< data Error = OutOfScope String | OverflowAdd | DivByZero deriving Show

Instead of using `guard`s we now use `when` which works similarly but now we can throw errors:
< eval (Var v) ctx = case Map.lookup v ctx of
<   Nothing -> throwError (OutOfScope v)
<   Just x -> return x

< eval (Add e1 e2) = 
<   do m <- eval e1 ctx
<      n <- eval e2 ctx
<      when (not (m >= 0 && n >= 0) || m + n >= 0) (throwError OverflowAdd)
<      return (m+n)

< eval (Div e1 e2) ctx = 
<   do m <- eval e1 ctx
<      n <- eval e2 ctx
<      when (n /= 0) (throwError DivByZero)
<      return (div m n)



Limitations of monadic structures
From our above example, 
< runExcept (eval (Div (Var "x") (Val 0)) Map.empty) = Left (OutOfScope "x")

Consider the following error:
< runExcept (eval (Div (Var "x") (Var "y")) Map.empty)
This outputs `Left (OutOfScope "x")`, but that is not the only problem. "y" is also out of scope too.

Monads have an inherent sequentiality to them which is what makes it imperative.
However, this means we are unable to collect both errors, and this is when we use applicatives.