#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let slot(k)=slots.at(k,default:[])
  let has(k)=slot(k) not in (none,[],[ ],"") and measure(block(width:468pt,slot(k))).height>.1pt
  let p(k)=meta.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let authors=if blind{()}else{meta.at("authors",default:())}
  let people=authors.filter(a=>a.at("name",default:"") not in (none,""))
  let title=if p("title") in (none,""){""}else{p("title")}
  let n=p("pi_count")
  let np=if n in (none,""){1}else{calc.max(1,int(n))}
  let pis=people.enumerate().filter(((i,a))=>i < np).map(((i,a))=>a.at("name"))
  let headtext=(pis.join("; "),title,"2027").filter(t=>t not in (none,"",[],[ ])).join(" | ")
  set document(title:title,author:people.map(a=>a.at("name")))
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt,justify:false)
  let hh=measure(block(width:468pt,text(headtext))).height
  set page(paper:"us-letter",margin:(left:72pt,right:72pt,top:calc.max(72pt,hh+32pt),bottom:72pt),header:none,
    foreground: context pdf.artifact({
      place(top+left,dx:72pt,dy:16pt,block(width:468pt,text(headtext)))
      place(bottom+center,dy:-36pt,counter(page).display("1"))
    }))
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:7.8pt,below:1.8pt,sticky:true)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  set heading(numbering:none)
  let part(k,title)={
    heading(level:1,title)
    if has(k){slot(k);parbreak()}
  }
  let sections=(("objectives",[Purpose, Specific Objectives and Hypotheses]),("relevance",[Relevance to Dietetic Practice]),
    ("background",[Present State of Knowledge]),("body",[Research Design]))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let active=(title!="" or people.len()>0 or refs or has("abstract") or sections.any(x=>has(x.first())) or ("response","budget").any(k=>has(k)) or has("appendix") or (not blind and ("team-roles","cv").any(k=>has(k))))
  if title!=""{block(above:0pt,below:9pt,sticky:true,text(size:15pt,weight:"bold",title))}
  part("abstract",[Abstract])
  if active{
    pagebreak(weak:true)
    outline(title:[Table of Contents],depth:1)
    pagebreak(weak:true)
  }
  for (i,(k,h)) in sections.enumerate(){
    part(k,h)
    if active and has(k) and k!="body" and sections.slice(i+1).any(y=>has(y.first())){pagebreak(weak:true)}
  }
  if has("response"){pagebreak(weak:true);part("response",[Response to Registration-Stage Comments])}
  if refs {
    pagebreak(weak:true)
    heading(level:1,[References])
    render-bib(slot("bibliography"),size:12pt,leading:0pt,entry-spacing:0pt)
  }
  if not blind and (people.len()>0 or has("team-roles") or has("cv")) {
    pagebreak(weak:true)
    heading(level:1,[Principal Investigator(s) and Team Information])
    for (i,a) in people.enumerate() {
      let label=if i==0{[Principal Investigator]}else if i < np{[Co-Principal Investigator]}else{[Team Member]}
      let email=a.at("email",default:"")
      let job=a.at("title",default:"")
      let affs=a.at("affiliation_list",default:()).map(u=>{
        let en=u.at("name_en",default:"")
        if en in (none,""){u.at("name",default:"")}else{en}
      }).filter(v=>v not in (none,"")).dedup()
      block(width:100%,above:1pt,below:6pt,breakable:false,{
        [#label: #strong(a.at("name"))]
        if job not in (none,""){linebreak();job}
        if affs.len()>0{linebreak();affs.join("; ")}
        if email not in (none,""){linebreak();email}
      })
    }
    if has("team-roles"){heading(level:2,[Expertise and Project Roles]);slot("team-roles");parbreak()}
    if has("cv"){heading(level:2,[Abbreviated CVs]);slot("cv");parbreak()}
  }
  if has("budget"){pagebreak(weak:true);part("budget",[Budget])}
  if has("appendix"){pagebreak(weak:true);part("appendix",[Appendices])}
}
