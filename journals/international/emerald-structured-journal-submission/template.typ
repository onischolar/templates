#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(memberships).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let i=memberships(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    [#a.name#if i!=""{super(i)}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"medium",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"medium",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,weight:"medium",style:"italic")
  block(width:100%,sticky:true,below:12pt,text(meta.title,size:16pt,weight:"bold"))
  if names.len()>0{
    block(width:100%,above:6pt,names.join([, ]))
    if units.len()>0{block(width:100%,above:6pt,units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak()))}
    if primary!=none and primary.at("email",default:"")!=""{
      block(width:100%,above:6pt,[*Corresponding author:* #primary.name, #link("mailto:"+primary.email,primary.email)])
    }
  }
  let fields=(([Purpose],"purpose"),([Design/methodology/approach],"design"),([Findings],"findings"),
    ([Research limitations/implications],"research_implications"),([Practical implications],"practical_implications"),
    ([Social implications],"social_implications"),([Originality/value],"originality"))
  if "abstract" in slots or fields.any(((name,k))=>get(k)!=""){
    heading[Abstract]
    if fields.any(((name,k))=>get(k)!=""){
      for (label,k) in fields{let val=get(k);if val!=""{block(width:100%,[#strong(label) #text("–") #val])}}
    }else{slots.abstract}
  }
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0{block(width:100%,[*Keywords:* #kw.slice(0,calc.min(12,kw.len())).join(", ")])}
  if get("article_classification")!=""{block(width:100%,[*Paper type:* #get("article_classification")])}
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):f=>context{
    let n=counter(figure.where(kind:table)).at(f.location()).first()
    let lab=numbering("I",n)
    block(width:100%,above:6pt,below:6pt,[#link(label("emerald-table-"+str(n)),[Insert Table #lab here])])
  }
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:.35pt,inset:4pt)
  set footnote(numbering:"[1]")
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let prose(c) = {
    set par(spacing:12pt)
    c
  }
  prose(slots.body)
  if "appendix" in slots{heading[Appendix];prose(slots.appendix)}
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading[Acknowledgements]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  if data!=""{heading[Data availability];data;parbreak()}
  if "notes" in slots{heading[Notes];slots.notes}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  context{
    let ts=query(figure.where(kind:table))
    if ts.len()>0{
      pagebreak()
      for f in ts{
        let n=counter(figure.where(kind:table)).at(f.location()).first()
        [#block(width:100%,above:12pt,below:7pt,sticky:true,[*Table #numbering("I",n).* #if f.caption!=none{f.caption.body}])#label("emerald-table-"+str(n))]
        align(center,f.body)
      }
    }
  }
}
