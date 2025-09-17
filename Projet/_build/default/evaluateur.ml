open (Syntax)

type value =
  | VInt of int
  | VBool of bool
  |VUnit of unit
  | VFloat of float

(* Les environnements *)
type env_val = (idvar * value) list

type fun_env_val = (idfun * fun_decl) list
 
(*Fonction eval_expr*)
let rec eval_expr env fun_env e =
  match e with
  |Int n-> VInt n
  |Float f -> VFloat f
  |Bool b -> VBool b
  |Var x ->
    (try List.assoc x env with Not_found -> failwith ("Variable non definie: " ^ x))

  | BinaryOp (binop, e1, e2) ->
   let v1 = eval_expr env fun_env e1 in
   let v2 = eval_expr env fun_env e2 in
    (match binop, v1, v2 with 
     |Plus, VInt n1, VInt n2-> VInt (n1+n2)
     |Minus, VInt n1, VInt n2-> VInt (n1-n2)
     |Mult, VInt n1, VInt n2-> VInt (n1*n2)
     |Div, VInt n1, VInt n2-> 
      if n2 = 0 then failwith "Division par zéro" else VInt (n1/n2)
        (*extension float debut *)
         | PlusF, VFloat f1, VFloat f2 -> VFloat (f1 +. f2)
         | MinusF, VFloat f1, VFloat f2 -> VFloat (f1 -. f2)
         | MultF, VFloat f1, VFloat f2 -> VFloat (f1 *. f2)
         | DivF, VFloat f1, VFloat f2 ->
           if f2 = 0.0 then failwith "Division par zéro" else VFloat (f1 /. f2)
           (*fin extension float*)
      | And, VBool b1, VBool b2 -> VBool (b1 && b2)
      | Or, VBool b1, VBool b2 -> VBool (b1 || b2)
      
      | Equal, VInt n1, VInt n2 -> VBool (n1 = n2)
      | Equal, VFloat f1, VFloat f2 -> VBool (f1 = f2)

      | NEqual, VInt n1, VInt n2 -> VBool (n1 <> n2)
      | NEqual, VFloat f1, VFloat f2 -> VBool (f1 <> f2)

      | Less, VInt n1, VInt n2 -> VBool (n1 < n2)
      | Less, VFloat f1, VFloat f2-> VBool (f1 < f2)

      | LessEq, VInt n1, VInt n2 -> VBool (n1 <= n2)
      | LessEq, VFloat f1, VFloat f2 -> VBool (f1 <= f2)
      
      | Great, VInt n1, VInt n2 -> VBool (n1 > n2)
      | Great, VFloat f1, VFloat f2 -> VBool (f1 >f2)
      
      | GreatEq, VInt n1, VInt n2 -> VBool (n1 >= n2)
      | GreatEq, VFloat f1, VFloat f2 -> VBool (f1 >= f2)
      | _ -> failwith "Erreur d'évaluation: incompatibilité de types dans une opération")
    
      | UnaryOp (Not, e) ->
       (match eval_expr env fun_env e with
       | VBool b -> VBool (not b)
       | _ -> failwith "Erreur d'évaluation: not appliqué à une non-booléenne")
       | If (cond, e_then, e_else) ->
         (match eval_expr env fun_env cond with
         | VBool true -> eval_expr env fun_env e_then
         | VBool false -> eval_expr env fun_env e_else
         | _ -> failwith "Erreur d'évaluation: condition non booléenne dans if")
         | Let (x, _, e1, e2) ->
            let v1 = eval_expr env fun_env e1 in
            let new_env = (x, v1) :: env in
            eval_expr new_env fun_env e2
        | App (f, args) ->
           let fdecl =
           try List.assoc f fun_env
            with Not_found -> failwith ("Fonction " ^ f ^ " non définie")
            in
            let arg_values = List.map (fun e -> eval_expr env fun_env e) args in
            let local_env =
              List.combine (List.map fst fdecl.var_list) arg_values @ env
            in
            eval_expr local_env fun_env fdecl.corps
        | IdFun _ ->
            failwith "Evaluation d'identifiants de fonction non supportée"

      | Seq (m,n) -> (*Extension unit*) let _= eval_expr env fun_env m in eval_expr env fun_env n(* on retourne le résultat de n *)
       
      let build_fun_env prog  = (* Construction de l'environnement des fonctions à partir du programme.
      Chaque fonction est associée à son identifiant. *)
        List.map(fun fdecl -> (fdecl.id, fdecl)) prog

      let eval_prog prog =

        let main_decl = (* Recherche de la fonction main dans le programme *)
        try List.find (fun f -> f.id = "main") prog with Not_found -> failwith "La fonction main n'est pas definie" in
        
        (* On Vérifie que main n'a pas de paramètre *)
        if main_decl.var_list <> [] then
          failwith "La fonction main ne doit pas prendre d'argument"
        else
        (* Construction de l'environnement des fonctions à partir du programme *)
        let fun_env = build_fun_env prog in 

        (* Évaluation du corps de la fonction main dans un environnement vide *)
        let result =eval_expr [] fun_env main_decl.corps in 
            match result with 
            | VInt n -> print_endline ("Résultat: " ^ string_of_int n)
            | VBool b -> print_endline ("Résultat: " ^ string_of_bool b)
            | VFloat f -> print_endline ("Résultat: " ^ string_of_float f)
            | VUnit _ -> print_endline "Résultat: ()" (*Extension (_ car TUnit of unit)*)