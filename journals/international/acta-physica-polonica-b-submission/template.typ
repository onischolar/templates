#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:42mm,top:53.5mm,bottom:53.5mm),header:context align(if calc.even(counter(page).get().first()){left}else{right},counter(page).display("1")))
  set text(font:("Latin Modern Roman",)+latin-serif,size:10.95pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:6mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set block(above:14pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:10.95pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%)
  show heading.where(level:2):set text(size:10.95pt,weight:"regular",style:"italic")
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set text(size:9pt,weight:"bold",style:"normal")
  show heading.where(level:4):set text(size:10.95pt,weight:"regular",style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:none)
  show table:set text(size:10pt)
  let eq-number(n)=[(#calc.max(counter(heading).get().first(),1).#n)]
  let by-section=meta.at("equation_scope",default:"Continuous")=="By section"
  set math.equation(numbering:if by-section {eq-number}else{n=>[(#n)]},supplement:[Eq.])
  show heading.where(level:1):h=>{
    if h.numbering!=none and by-section {counter(math.equation).update(0)}
    h
  }
  let field(label,content)=if has(content) {heading(level:2,numbering:none,label);content}
  let authors()=if named and au.len()>0 {
    let aff=au.map(a=>a.at("affiliation",default:"")).dedup()
    for af in aff {
      let people=au.filter(a=>a.at("affiliation",default:"")==af)
      block(width:100%,above:6pt,align(center,text(size:10.95pt,smallcaps(people.map(a=>a.name).join(", ")))))
      if has(af) {block(width:100%,align(center,text(size:10pt,af)))}
      for a in people {
        if a.at("corresponding",default:false) and has(a.at("email",default:"")) {block(width:100%,align(center,text(size:9pt,[Corresponding author: #a.email])))}
        if has(a.at("orcid",default:"")) {
          let oid=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
          block(width:100%,align(center,text(size:9pt,link(oid,oid))))
        }
      }
    }
    s("author-note")
  }
  block(width:100%,above:10pt,below:10pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:12pt,hyphenate:false,upper(meta.title))}))
  authors()
  if has(s("abstract")) {block(width:100%,inset:(left:6mm,right:6mm),above:10pt,below:10pt,text(size:10pt,s("abstract")))}
  if meta.keywords_list.len()>0 {block(width:100%,inset:(left:6mm,right:6mm),text(size:9pt,[*Keywords:* #meta.keywords_list.join(", ")]))}
    if has(s("introduction")) {heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(counter(heading).get().first(),1)).#n)])
      show heading.where(level:1):h=>{counter(math.equation).update(0);h}
      s("appendix")
    }
    s("tables");s("figures")
    field("Figure legends",s("figure-legends"))
    if named {field("Acknowledgements",s("acknowledgements"));field("Funding",s("funding"));field("Author contributions",s("author-contributions"))}
    field("Competing interests",s("competing-interests"))
    field("Ethical approval",s("ethics-statement"))
    field("AI declaration",s("ai-declaration"))
    field("Data availability",s("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:2,numbering:none,[References])
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      s("bib_manual")
      oni-bib-default(mode:"grid",entries:slots.at("bib_entries",default:()),leading:1.8pt,entry-spacing:1.8pt)
    }
}
