#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,"",[],[ ])
  let output=g("output")
  let cover=not meta.is_blind and output not in ("manuscript","supplement")
  let paper=(output!="title-page" or meta.is_blind) and output!="supplement"
  let people=if cover{meta.authors}else{()}
  let corr=g("corresponding_author")
  let aff(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
  let units=people.map(a=>a.affiliation_list.map(aff)).flatten().filter(ok).dedup()
  let id(a)=a.affiliation_list.map(aff).filter(ok).dedup().map(x=>str(units.position(y=>y==x)+1)).join(",")
  let details(k,name,default:"")={
    let r=g(k).split("\n").map(l=>l.split("|").map(v=>v.replace(regex("^\\s+|\\s+$"),""))).find(l=>l.len()==2 and l.first()==name)
    if r==none{default}else{r.last()}
  }
  set document(title:meta.title,author:if cover and not paper{people.map(x=>x.name)}else{()})
  set text(font:("Calibri",)+latin-sans,lang:"en",fill:black,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
  let row(c,size:9pt,a:left,above:0pt,below:0pt,keep:false,justify:false)=block(width:100%,above:above,below:below,sticky:keep,{
    set text(size:size)
    set par(first-line-indent:0pt,leading:.22*size,spacing:.22*size,justify:justify)
    align(a,c)
  })
  let head(c,i:1)=row(strong(if i==1{upper(c)}else{c}),size:if i==1{12pt}else{10pt},above:10.35pt,below:2pt,keep:true)
  let pair(k,v,size:9pt)={
    if ok(v){row([#strong(k) #v],size:size,above:4pt,below:3pt,justify:true)}
  }
  let objects(c)={
    show heading:x=>head(x.body,i:x.depth)
    set figure(gap:6pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set block(breakable:true)
    show figure.where(kind:image):f=>context{
      let gap=text.size+par.leading
      if f.placement==none{block(above:gap,below:gap,f)}
      else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
    }
    show figure.caption:x=>row([#strong([#x.supplement #x.counter.display(x.numbering).]) #x.body],size:8pt,keep:x.kind==table)
    set table(align:left+top,stroke:.5pt,inset:(x:4pt,y:2pt))
    show table.cell:set text(size:8pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
    c
  }
  if output=="supplement"{
    set page(paper:"us-letter",margin:70.85pt,numbering:"1",number-align:bottom+center)
    row(strong([SUPPLEMENTARY MATERIAL]),size:12pt,a:center,below:12pt,keep:true)
    row(strong(meta.title),size:14pt,a:center,below:12pt,keep:true)
    if ok(s("appendix")){objects(s("appendix"))}
    else if ok(s("body")){objects(s("body"))}
    if ok(s("bibliography")){
      head([References])
      render-bib(s("bibliography"),size:9pt,leading:2pt,hanging-indent:36pt,entry-spacing:2pt)
    }
    return
  }
  if cover{
    page(paper:"a4",margin:70.85pt,numbering:none,{
      row(strong([GLOBAL NURSING INSIGHTS]),size:11pt,a:center,below:16pt,keep:true)
      row(strong([TITLE PAGE]),size:11pt,a:center,below:18pt,keep:true)
      pair([The title:],meta.title,size:11pt)
      pair([The running head:],g("running_title"),size:11pt)
      if people.len()>0{
        row(strong([Authors]),size:11pt,a:center,above:10pt,below:2pt,keep:true)
        row(people.map(a=>{
          [#strong(if a.name==corr{underline(a.name)}else{a.name})#if ok(id(a)){super(id(a))}]
        }).join([, ]),size:11pt,a:center,below:10pt,keep:units.len()>0)
        for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],size:11pt,below:3pt)}
        for a in people{
          let r=details("author_details",a.name,default:a.at("email",default:""))
          if ok(r){row([#a.name: #r],size:11pt,above:3pt,below:3pt)}
        }
      }
      if ok(corr) or ok(g("corresponding_contact")){
        row(strong([Corresponding author and contact information]),size:11pt,above:10pt,below:2pt,keep:true)
        if ok(corr){row(corr,size:11pt)}
        if ok(g("corresponding_contact")){row(g("corresponding_contact"),size:11pt,below:6pt)}
      }
      for (k,v) in (
        ([Ethics Committee Approval:],g("ethics")),
        ([Clinical trial registration:],g("registration")),
        ([Conflict of Interest:],g("conflict")),
        ([Funding:],g("funding")),
        ([Participant Consent:],g("consent")),
        ([Author contributions:],g("contributions")),
        ([Acknowledgements:],s("acknowledgements")),
        ([Prior presentation:],g("presentation")),
        ([Generative AI and AI-Assisted Technologies Declaration:],g("ai_disclosure")),
      ){pair(k,v,size:11pt)}
    })
  }
  if paper{
    page(paper:"us-letter",margin:70.85pt,numbering:none,background:place(top+right,dx:-70.85pt,dy:733.5pt,text(font:latin-serif,size:8pt,emph([Global Nursing Insights]))),{
      row(strong([Research Article]),size:16pt,above:0pt,below:3.5pt,keep:true)
      block(width:100%,above:3.5pt,below:0pt,sticky:true,line(length:100%,stroke:.45pt))
      row(strong(meta.title),size:20pt,a:center,above:23.45pt,below:12pt,keep:true)
      let abs=(
        ([Aim:],g("abstract_aim")),([Material and Methods:],g("abstract_methods")),
        ([Results:],g("abstract_results")),([Conclusions:],g("abstract_conclusions")),
        ([Implication for nursing practice:],g("abstract_implications")),
      )
      let has-abstract=ok(s("abstract")) or abs.any(x=>ok(x.last()))
      if has-abstract{
        head([Abstract])
        if ok(s("abstract")){row(s("abstract"),size:8pt,justify:true)}
        else{for (k,v) in abs{if ok(v){row([#strong(k) #v],size:8pt,below:1.2pt,justify:true)}}}
      }
      if meta.keywords_list.len()>0{row([#strong([Keywords:]) #meta.keywords_list.join(", ")],size:8pt,above:3pt,below:5pt)}
      if has-abstract and ok(s("body")){pagebreak(weak:true)}
      if ok(s("body")){objects(s("body"))}
      pair([Ethics Committee Approval:],g("ethics_anonymous"))
      pair([Conflict of Interest:],g("conflict_anonymous"))
      pair([Data Availability:],g("data_availability"))
      pair([Generative AI and AI-Assisted Technologies Declaration:],g("ai_disclosure"))
      if ok(g("supplementary")){head([Supplementary Material]);row(g("supplementary"),justify:true)}
      if ok(s("bibliography")){
        head([References])
        render-bib(s("bibliography"),size:9pt,leading:2pt,hanging-indent:36pt,entry-spacing:2pt)
      }
      if ok(s("tables")){objects(s("tables"))}
      if ok(g("figure_legends")){head([Figure Legends]);row(g("figure_legends"),size:8pt)}
      if ok(s("appendix")) {
        if output=="preview" {head([Appendix]);objects(s("appendix"))}
        else {head([Supplementary Material]);row([The appendix is not included in this manuscript. Choose Output → Separate supplement (appendix) to export it.],size:8pt)}
      }
    })
  }
}
