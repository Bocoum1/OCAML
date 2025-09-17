(*Verif Prog*)
(*let verif_prog prog =
  (*Lenvironnement de depart est vide*)
  let env0 = { var_env =[]; fun_env = [] } in 

  (*On parcours de maniere recursive la liste de fonctions *)
  let rec aux env decls=
  match decls with
  | []-> true (*Plus de declaration tout s'est bien passé*)
  
  | fdecl :: rest -> let signature_f = (fdecl.id, (List.map snd fdecl.var_list , fdecl.typ_retour)) in 
   let env_with_f = {
    env with
    fun_env = signature_f :: env.fun_env
   } in
   (*On verifie que decl_fun est bien typée dans cet env*)
   if verif_decl_fun env_with_f fdecl then
    (*On continue en utilisant l'environnement qui est à jour*)
    aux env_with_f rest
   else
    false
   in
(*Pour voir que "main" est bien fait aussi*)
 let good = aux env0 prog in
if not good then 
  false 
else
(*On voit s'il y'a une fonction main() avec 0 parametre*)  
match List.find_opt (fun f -> f.id = "main") prog with

|None->false (*Pas de main*)

|Some fdecl ->
  (*On verifie qu'elle n'a pas de parametre*)
  fdecl.var_list = []*)

  