#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:5pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.3em))
  show figure.caption:set text(size:10pt)
  show figure: set block(above:6pt,below:6pt)
  show table:set text(size:11pt)
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(inset:(x:3pt,y:4pt),align:left+top)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show footnote.entry:set text(size:10pt)
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if authors.len()>0{
    block(width:100%,below:6pt,align(center,authors.map(a=>[
      #a.name
      #let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if marks.len()>0{super(marks.join(","))}
      #if a in contacts{super("✉")}
    ]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(str(i+1)) #u])}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:4pt,[*Correspondence:* #a.name, #link("mailto:"+a.email,a.email)])}}
  }
  let section(k,label,allow:true)=if allow and has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let abs()={
    if has(s("abstract")){
      if part=="main"{
        show footnote:f=>[ (Footnotes are not allowed in the abstract. See the complete proof.)]
        show figure:f=>[ (Figures and tables are not allowed in the abstract. See the complete proof.)]
        show table:t=>[ (Tables are not allowed in the abstract. See the complete proof.)]
        show cite:c=>[ (References are not allowed in the abstract. See the complete proof.)]
        section("abstract",[Abstract])
      }else{section("abstract",[Abstract])}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:3pt,hanging-indent:16pt)}else{s("bib_manual")}
    }
  }
  let declaration()={
    section("acknowledgements",[Acknowledgements],allow:named)
    section("funding",[Funding],allow:named)
    heading(numbering:none,outlined:false)[Declaration of conflicting interest]
    if named and has(s("competing-interests")){s("competing-interests")}
    else if has(s("competing-interests-blind")){s("competing-interests-blind")}
    else if g("conflict_status",d:"not-filled")=="none"{[The authors declare no conflicting interests regarding the content of this article.]}
    if named {section("data-availability",[Data availability])} else {section("data-availability-blind",[Data availability])}
    section("author-contributions",[Author contributions],allow:named)
    section("ethics-approval",[Ethics approval],allow:named)
    section("ethics-approval-blind",[Ethics approval],allow:not named)
    section("ai-declaration",[Declaration of AI-assisted writing])
  }
  let graph()=if has(s("graphical-abstract")) or has(s("graphical-summary")){
    heading(numbering:none,outlined:false)[Graphical abstract]
    if has(s("graphical-abstract")){
      show figure:f=>f.body
      set image(width:80mm,height:50mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
    if has(s("graphical-summary")){block(width:100%,above:6pt,s("graphical-summary"))}
  }
  let supplement()=if has(s("supplementary-information")) or has(s("supplementary-caption")){
    heading(numbering:none,outlined:false)[Electronic supplementary material]
    title()
    people()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplementary-information")
    section("supplementary-caption",[Supplementary captions])
  }
  if part=="cover-letter"{title();people();section("cover-letter",[Cover letter],allow:named);return}
  if part=="graphical-abstract"{title();graph();return}
  if part=="supplement"{supplement();refs();return}
  set page(columns:2)
  set columns(gutter:10mm)
  place(top,scope:"parent",float:true,{title();people();if part=="main"{abs()}})
  if part=="complete"{abs()}
  if named and has(s("author-note")){s("author-note")}
  if named and has(s("equal-contribution")){s("equal-contribution")}
  s("body")
  if has(s("experimental-methods")){
    heading(level:1,numbering:"1.1")[Methods]
    s("experimental-methods")
  }
  if has(s("conclusion")){
    heading(level:1,numbering:"1.1")[Conclusions]
    s("conclusion")
  }
  section("schemes",[Schemes])
  if has(s("tables")){s("tables")}
  if has(s("figures")){s("figures")}
  section("figure-legends",[Figure legends])
  declaration()
  section("supporting-note",[Electronic supplementary material])
  refs()
  if has(s("appendix")) {
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:10pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let an(n)=[#numbering("A",counter(heading).get().first())#n]
      set figure(numbering:an)
      set math.equation(numbering:n=>[(#an(n))])
      s("appendix")
    }
  }
  if named and has(s("author-biography")){
    show figure:f=>{f.body; if f.has("caption") and f.caption!=none {f.caption.body}}
    section("author-biography",[Author biography])
  }
  graph()
  if has(s("supplementary-information")) or has(s("supplementary-caption")){
    if part=="complete"{pagebreak(weak:true);set page(columns:1);supplement()}
    else{block(width:100%,above:5pt,text(style:"italic",[Electronic supplementary material is supplied as a separate file.]))}
  }
  if named and has(s("cover-letter")) and part=="complete"{pagebreak(weak:true);set page(columns:1);section("cover-letter",[Cover letter])}
}
