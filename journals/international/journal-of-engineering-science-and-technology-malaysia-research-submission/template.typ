#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=1.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:31.75mm,right:62mm,top:25.4mm,bottom:57.15mm),numbering:"1",footer:context align(center,text(font:("Arial",)+latin-sans,size:9pt,counter(page).display("1"))),footer-descent:8%)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:lead,spacing:6pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,top-edge:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:12pt,below:5pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  let field(c,v)=if has(v){heading(numbering:none,c);v;parbreak()}
  let private(k)=s(if named{k}else{k+"-blind"})
  v(60pt)
  block(width:100%,sticky:true,below:15pt,align(center,par(justify: false, first-line-indent: 0pt, text(font:("Arial",)+latin-sans,size:11pt,top-edge:11pt,weight:"bold",upper(meta.title)))))
  if named{
    align(center,{
      let names=authors.map(a=>[#upper(a.name)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      if names.len()>0{text(font:("Arial",)+latin-sans,size:10pt,names.join(", "));parbreak()}
      for (i,u) in orgs.enumerate(){text(size:9pt,[#super(str(i+1)) #u]);parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){text(size:9pt,[\*Corresponding Author: #a.email]);parbreak()}
    })
    v(5pt)
  }
  if has(s("abstract")) or meta.at("keywords_list",default:()).len()>0{
    block(width:100%,inset:(left:6.3mm,right:8mm),{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:4pt,justify:true)
      if has(s("abstract")){strong[Abstract];parbreak();s("abstract")}
      let words=meta.at("keywords_list",default:()).sorted(key:lower)
      if words.len()>0{parbreak();[#strong[Keywords:] #words.join(", ")]}
    })
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},align(center,[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering).]} #c.body]))
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt,top-edge:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{
    field([Acknowledgments],s("acknowledgements"))
    field([Funding],s("funding"))
  }
  field([Conflict of interest],private("competing-interests"))
  if has(s("nomenclature")) or has(s("symbols")) or has(s("abbreviations")){
    heading(numbering:none,[Nomenclature])
    s("nomenclature")
    parbreak()
    s("symbols")
    parbreak()
    s("abbreviations")
    parbreak()
  }
  heading(numbering:none,[Declaration of Generative AI in Scientific Writing])
  if has(s("ai-disclosure")){s("ai-disclosure")}
  else if meta.at("ai_mode",default:"custom")=="no"{[No generative AI tools were used in the preparation of this manuscript.]}
  else if meta.at("ai_mode",default:"custom")=="language"{[Generative AI tools were used only for language and readability enhancement. The authors take full responsibility for the content.]}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:3pt,hanging-indent:6.3mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A-1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A-1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
}
