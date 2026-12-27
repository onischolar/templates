#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:[])
 let blind=meta.at("is_blind",default:false)
 let a=if blind{()}else{meta.at("authors",default:())}
 let font-stack=latin-serif
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:36mm,header:none,footer-descent:45%,footer:context align(right,text(font:latin-serif,size:10pt,[#counter(page).get().first()/#counter(page).final().first()])))
 set text(font:font-stack,size:11.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
 set par(leading:4pt,spacing:10pt,justify:false,first-line-indent:0pt)
 block(width:100%,above:0pt,below:6pt,text(font:latin-sans,size:12pt,weight:"bold")[American University of Beirut – University Research Board (URB)])
 block(width:100%,above:0pt,below:18pt,text(font:latin-sans,size:12pt,weight:"bold")[Faculty Research Grants Program 2027-28 Cycle])
 block(width:100%,above:0pt,below:12pt,text(size:16pt,weight:"bold",meta.title))
 if meta.at("duration",default:"")!=""{[Duration: #meta.duration];parbreak()}
 if a.len()>0{
   strong[Research team];parbreak()
   for author in a {
     let units=author.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n!=none and n!="" {n}else{u.at("name",default:"")}}).filter(u=>u!="").dedup()
     let role=author.at("role",default:"")
     let title=author.at("title",default:"")
     block(above:0pt,below:6pt,{
       strong(author.name)
       if title!=none and title!="" {[, #title]}
       if role!=none and role!="" {[ (#role)]}
       if units.len()>0{linebreak();units.join("; ")}
     })
   }
   {
     show heading: set text(size:11.5pt,weight:"bold",style:"italic")
     show heading.where(level:3): set text(weight:"regular")
     s("cover-roles")
   }
 }
 pagebreak()
 let section(t,c)={
   block(above:10pt,below:6pt,sticky:c!=[],text(size:11.5pt,weight:"bold",t))
   c
 }
 show heading:it=>block(sticky:true,above:10pt,below:6pt,text(size:11.5pt,weight:"bold",it.body))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 section([2. Abstract],s("abstract"))
 section([3. Background],s("background"))
 section([4. Specific aims],s("specific-aims"))
 section([5. Significance],s("significance"))
 section([6. Methods],s("body"))
 section([7. Preliminary studies and results],s("preliminary-results"))
 section([8. Expected outcomes and impact],s("outcomes"))
 section([9. Challenges and mitigation plan],s("risk-mitigation"))
 section([10. Roles],if blind{[]}else{s("role-details")})
 section([11. Timeline],s("timeline"))
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){section([13. References],render-bib(s("bibliography"),size:11.5pt,leading:4pt,entry-spacing:10pt,hanging-indent:14pt))}
}
