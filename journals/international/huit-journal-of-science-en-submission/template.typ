#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:22.7pt,all:true),leading:1.65pt,spacing:2pt)
  let r(v,n:11pt,a:left,above:0pt,below:0pt,keep:false,j:false,lead:1.65pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  set page(width:190mm,height:270mm,margin:(top:17mm,bottom:17mm,left:25mm,right:20mm),
    header:r([HUIT Journal of Science],n:10pt),
    footer:context r(counter(page).display("1"),n:10pt,a:center))
  r(strong(upper(meta.title)),n:14pt,a:center,above:8pt,below:12pt,keep:true)
  if aa.len()>0{
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let units=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=each.at(i).map(u=>str(units.position(x=>x==u)+1))
      if a.name==ca{marks.push("*")}
      [#a.name#(if marks.len()>0{super(marks.join(","))})]
    }).join(", ")),n:12pt,a:center,below:4pt,keep:true)
    for (i,u) in units.enumerate(){r([#super(str(i+1)) #u],a:center,below:3pt)}
    if ok(g("email")){r([*Corresponding author's email:* #link("mailto:"+g("email"),g("email"))],a:center,below:5pt)}
  }
  if ok(s("abstract")){
    r(strong[ABSTRACT],a:center,above:12pt,below:6pt,keep:true)
    r(s("abstract"),n:10pt,j:true,below:7pt)
  }
  if meta.keywords_list.len()>0{r([*Keywords:* #meta.keywords_list.join(", ")],n:11pt,below:8pt)}
  set heading(numbering:"1.1.")
  show heading:h=>context{
    let v=if h.numbering==none{h.body}else{[#counter(heading).display(h.numbering) #h.body]}
    r(if h.level==1{strong(upper(v))}else if h.level==2{strong(v)}else{emph(v)},a:if h.level==1{center}else{left},above:6pt,below:5pt,keep:true)
  }
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body],n:10pt,a:center,above:4pt,below:4pt,keep:c.kind==table)
  show table:set table(inset:(x:4pt,y:3pt),stroke:.45pt)
  show table:t=>text(size:10pt,t)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  show table.cell.where(y:0):set align(center+top)
  if ok(s("body")){s("body")}
  if ok(s("bibliography")){
    heading(level:1,numbering:none)[References]
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,hanging-indent:.45cm,entry-spacing:2pt)
  }
  let extra=(("contributions",[Author Contributions]),("conflict",[Conflict of Interest]),("ai_disclosure",[Artificial Intelligence (AI) use]),("funding",[Funding]))
  if not meta.is_blind {
    if ok(s("acknowledgements")) or extra.any(z=>ok(g(z.first()))) {r(strong[Additional Information],n:9pt,above:11pt,below:4pt,keep:true)}
    for (k,t) in extra{if ok(g(k)){r([#strong(t): #g(k)],n:9pt,above:3pt,j:true)}}
    if ok(s("acknowledgements")){r([*Acknowledgments:* #s("acknowledgements")],n:9pt,above:3pt,j:true)}
    let ids=aa.filter(a=>ok(a.at("orcid",default:"")))
    if ids.len()>0{
      r(strong[Author ORCIDs],n:9pt,above:6pt,below:4pt,keep:true)
      for a in ids{r([#a.name: #a.orcid],n:9pt,below:2pt)}
    }
    if ok(g("author_contacts")){r(strong[Author Contact Information],n:10pt,above:6pt,below:3pt,keep:true);r(g("author_contacts"),n:10pt,j:true)}
  }else if ok(g("ai_disclosure")){
    r([*Artificial Intelligence (AI) use:* #g("ai_disclosure")],n:9pt,above:6pt,j:true)
  }
  if ok(s("appendix")){s("appendix")}
}
