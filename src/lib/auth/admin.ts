import {supabaseServer} from "@/lib/supabase/server";
export async function getAdmin(){
 const db=await supabaseServer();const {data:{user}}=await db.auth.getUser();
 if(!user)return {user:null,authorized:false};
 const {data}=await db.from("user_roles").select("role").eq("user_id",user.id).maybeSingle();
 return {user,authorized:data?.role==="admin"||data?.role==="super_admin"};
}
