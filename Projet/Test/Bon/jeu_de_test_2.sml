let square (x:float) : float = x *. x

let add (x:float, y:float) : float = x +. y

let main () : float =
  let (a:float) = 3.0 in
  let (b:float) = 4.0 in
  add(square(a), square(b))
