import {z} from "zod";
export const membershipSchema=z.object({
 full_name:z.string().trim().min(2).max(120),email:z.email(),phone:z.string().trim().min(7).max(30),
 class_department:z.string().trim().min(1).max(100),student_id:z.string().trim().min(1).max(80),
 interests:z.array(z.string().trim().min(1).max(60)).min(1).max(12),motivation:z.string().trim().min(20).max(2000)
});
