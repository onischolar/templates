#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind {()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:1.65pt,first-line-indent:(amount:28.35pt,all:true))
  let r(v,n:11pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:1.65pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(justify:j,first-line-indent:0pt,leading:lead,spacing:lead)
    align(a,text(size:n,v))
  })
  let head={
    grid(columns:(83pt,1fr,83pt),align:center+horizon,gutter:3pt,
      image("indo-islamika-wordmark.jpg",width:73pt,alt:"Jurnal Indo-Islamika"),
      {r(strong[JURNAL INDO-ISLAMIKA],n:10pt,a:center,below:2pt)
       r([P-ISSN 2088-9445 | e-ISSN 2723-1135],n:8pt,a:center,below:1pt)
       r(text("Journal website"),n:8pt,a:center)},
      []
    )
    line(length:100%,stroke:.55pt)
  }
  set page(paper:"a4",margin:1in,header:context { if counter(page).get().first()==1 {head} else {r([JURNAL INDO-ISLAMIKA #h(1fr) P-ISSN 2088-9445 | e-ISSN 2723-1135],n:9pt);line(length:100%,stroke:.45pt)} },header-ascent:18pt)
  v(29pt,weak:false)
  r(strong(meta.title),n:16pt,a:center,above:0pt,below:8pt,sticky:true)
  if aa.len()>0 {
    let val(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let each=aa.map(a=>a.affiliation_list.map(val).filter(ok).dedup())
    let all=each.flatten().dedup()
    let ca=g("corresponding_author")
    r(strong(aa.enumerate().map(((i,a))=>{
      let marks=each.at(i).map(u=>str(all.position(x=>x==u)+1))
      if a.name==ca{marks.push("*")}
      [#a.name#(if marks.len()>0{super(marks.join(","))})]
    }).join(", ")),a:center,below:6pt,sticky:true)
    for (i,u) in all.enumerate(){r([#super(str(i+1)) #u],a:center,below:2pt)}
  }
  if ok(s("abstract")) or meta.keywords_list.len()>0 {
    let left-panel={
      if meta.keywords_list.len()>0{
        r(strong[Article Info],n:9pt,below:8pt,sticky:true)
        r(strong[Keywords:],n:10pt,below:3pt,sticky:true)
        r(emph(meta.keywords_list.join(", ")),n:10pt)
      }
    }
    let right-panel={
      if ok(s("abstract")){
        r(strong[ABSTRACT],below:4pt,sticky:true)
        r(s("abstract"),n:10pt,j:true)
      }
    }
    block(width:100%,above:12pt,below:10pt,{
      line(length:100%,stroke:.55pt)
      grid(columns:(160pt,1fr),gutter:10pt,inset:(x:6pt,y:7pt),align:left+top,left-panel,right-panel)
      line(length:100%,stroke:.55pt)
    })
  }
  if aa.len()>0 and ok(g("email")) {
    v(1fr)
    r([*Correspondence Author:* #g("corresponding_author"), #link("mailto:"+g("email"),g("email"))],n:9pt,below:5pt)
  }
  if ok(s("body")) or ok(s("bibliography")) or ok(s("appendix")){pagebreak(weak:true)}
  let label(x)=r(strong(x),above:12pt,below:5pt,sticky:true)
  set heading(numbering:none)
  show heading:h=>label(if h.level==1{upper(h.body)}else{h.body})
  set figure(numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context r([#strong([#c.supplement #c.counter.display(c.numbering). #c.body])],above:4pt,below:4pt,sticky:c.kind==table)
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:(x:4pt,y:3pt))
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.65pt)
  if ok(s("body")){s("body")}
  if not meta.is_blind {
    if ok(s("acknowledgements")){label([Acknowledgements]);s("acknowledgements")}
    let ds=(("contributions",[Author Contributions]),("conflict",[Competing Interests]),("funding",[Funding]),("ethics",[Research Ethics]),("data_availability",[Data Availability]))
    for (k,t) in ds {if ok(g(k)){label(t);r(g(k),j:true)}}
  }
  if ok(g("ai_disclosure")){label([Use of Artificial Intelligence]);r(g("ai_disclosure"),j:true)}
  if ok(s("bibliography")){
    label([REFERENCES])
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,hanging-indent:28.35pt,entry-spacing:2pt)
  }
  if ok(s("appendix")){s("appendix")}
}
