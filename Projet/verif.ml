open (Syntax)
(* L'environnement de typage des variables :*) 

type var_env = (idvar * typ) list

(* L'environnement de typage des fonctions : associe un identifiant de fonction à sa signature,
   c'une paire (typ list * typ), où typ list correspond aux types des paramètres et typ au type de retour. *)

type fun_env = (idfun * (typ list * typ)) list

(* L'environnement de typage  *)
type env_type = {
  var_env : var_env;
  fun_env : fun_env;
}
 (*Signature de verif_expr si true ou false l'expression est bien typé *)

 let rec verif_expr env expr expected =
   match expr with
  | Int _ ->
      (* Pour un entier, le type doit être TInt *)
      expected = TInt

  | Bool _ ->
      (* Pour un booléen, le type doit être TBool *)
      expected = TBool
      
  | Float _->
        expected = TFloat

  | Var x ->
      (* Pour une variable, on recherche son type dans l'environnement *)
      (try
         let t = List.assoc x env.var_env in
         t = expected
       with Not_found -> false)
  | IdFun _ -> false
  | BinaryOp (binop, e1, e2) ->
    (*  Selon la nature du binop, on verifie les types attendus. *)
     begin match binop with
     | Plus |Minus | Mult | Div ->
      (*Ici les deux operandes doivent etre des Int et donc le resultat aussi on fera de meme pour float avec float à la place des Int *)
       verif_expr env e1 TInt && verif_expr env e2 TInt && expected = TInt
  
       | PlusF | MinusF | MultF | DivF ->
        verif_expr env e1 TFloat && verif_expr env e2 TFloat && expected = TFloat
  
        | And | Or ->
      (*Deux Bool et un retour booleen*)
      verif_expr env e1 TBool && verif_expr env e2 TBool && expected = TBool

      | Equal | NEqual ->
        if verif_expr env e1 TInt && verif_expr env e2 TInt then
          expected = TBool
        else if verif_expr env e1 TFloat && verif_expr env e2 TFloat then
          expected = TBool
        else
          false    
      
       | Less | LessEq | Great | GreatEq ->
        if verif_expr env e1 TInt && verif_expr env e2 TInt then
        expected = TBool
      else if verif_expr env e1 TFloat && verif_expr env e2 TFloat then
        expected = TBool
      else
        false
    end
  
  
  | UnaryOp (Not,e) -> (*on prend un booleen et on retourne un booleen*)
          verif_expr env e TBool && expected = TBool
  
  | If (cond, e_then, e_else) ->
    verif_expr env cond TBool && verif_expr env e_then expected && verif_expr env e_else expected

  | Let (x, t_x, e1, e2) ->
    (*let (x: t_x) = e1 in e2 : on verifie que e1 a le type t_x; on ettend l'environnement local puis on verifie que e2 a le typa attendu*)
    if verif_expr env e1 t_x then 
      let new_env = {
      env with var_env = (x,t_x):: env.var_env
    } in
    verif_expr new_env e2 expected
    else false
  | App (f, args) ->
   (*Appel de fonction f(arg1, arg2,...argn)*)
   begin
    match List.assoc_opt f env.fun_env with
     | None ->
      (* La fonction f n'est pas declarée dans fun_env *)
      false
    | Some (param_types, ret_type) -> 
      (* On verifie que le nombre d'arguments correspond *)
      if List.length param_types <> List.length args then
        false
      else
        (*On verifie chaque argument par rapport au type attendu*)
        let rec verif_args pts es =  (* pts: liste des types attendus pour les paramètres et es :la liste des expressions réellement passées en arguments.*)
          match pts, es with
          | [], [] -> true
          | t :: pts', e :: es' ->
              verif_expr env e t && verif_args pts' es'
          | _ -> false
        in
        verif_args param_types args
        && (ret_type = expected)
    end
    | Seq (m, n) ->
      (* On vérifie que m a bien le type unit, et que n a le type attendu *)
      verif_expr env m TUnit && verif_expr env n expected  


(* Verification de la declaration de fonction*)
let verif_decl_fun env fdecl =
  (*Recuperer la liste des parametres ainsi que leur type*)
  let param_list = fdecl.var_list in
  let ret_type = fdecl.typ_retour in 
  (* Construction d'un environnement où  chaque (x,t) sera ajouté à env.var_env pour verifier le corps de fdecl*)
  let new_env ={
    var_env = param_list @ env.var_env;  (*On etend l'environnement pour y ajouter les parametres de la fonction (x,y,...) afin qu'ils soient reconnus quand on va les verifier*)
    fun_env = env.fun_env  (**)
  } in
  verif_expr new_env fdecl.corps ret_type (*On vérifie que le corps de la fonction a bien le type ret_type attendu, en utilisant l’environnement enrichi.*)

  let verif_prog prog =
    (* Environnement initial vide *)
    let env0 = { var_env = []; fun_env = [] } in
  
    (*On ajoute *toutes* les signatures de fonctions dans fun_env *)
    let env_with_all_funs =
      List.fold_left
        (fun env fdecl ->
           let signature_f =
             ( fdecl.id
             , (List.map snd fdecl.var_list, fdecl.typ_retour)
             )
           in
           { env with fun_env = signature_f :: env.fun_env }
        )
        env0
        prog
    in
  
    (* On vérifie chaque fonction, maintenant *)
    List.for_all
      (fun fdecl ->
         verif_decl_fun env_with_all_funs fdecl
      )
      prog
  