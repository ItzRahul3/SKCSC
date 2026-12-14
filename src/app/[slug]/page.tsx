import {notFound} from "next/navigation";import {SectionTitle} from "@/components/section-title";
const pages:Record<string,{title:string;eyebrow:string;body:string}>={
about:{title:"Science begins with curiosity.",eyebrow:"About SKCSC",body:"Shahid Kamaruzzaman College Science Club is a space for students to explore scientific ideas, learn through experiments and collaborate. Add the club's verified history, vision, mission and objectives through the admin CMS."},
projects:{title:"Ideas in motion.",eyebrow:"Projects",body:"Published projects will appear here. Showcase work across physics, chemistry, biology, astronomy, robotics, programming, AI and engineering."},
articles:{title:"Ideas worth exploring.",eyebrow:"Scientific publications",body:"Read science articles and explainers published by the SKCSC community. Article content will be managed through the CMS."},
events:{title:"Meet, learn and experiment.",eyebrow:"Events",body:"Discover workshops, seminars, science fairs and competitions. Event schedules and registration open when published by club administrators."},
library:{title:"A growing archive of discovery.",eyebrow:"SKCSC Library",body:"Photographs, event memories, certificates and project documentation will be displayed here from approved media albums."},
team:{title:"The people behind the curiosity.",eyebrow:"Our team",body:"Official committee members and biographies will be published after the club provides verified member details."},
achievements:{title:"Celebrating discovery and effort.",eyebrow:"Achievements",body:"Awards, competition results, research accomplishments and recognitions will be added by authorized administrators."},
contact:{title:"Let's start a conversation.",eyebrow:"Contact SKCSC",body:"Official email, college contact information, verified social links and map location must be configured by the club before publication."}};
export default async function ContentPage({params}:{params:Promise<{slug:string}>}){const {slug}=await params;if(!pages[slug])notFound();const p=pages[slug];return <main className="container min-h-screen pt-36 pb-24"><SectionTitle eyebrow={p.eyebrow} title={p.title} description={p.body}/></main>}
