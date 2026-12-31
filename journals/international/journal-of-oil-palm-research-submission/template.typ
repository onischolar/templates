#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let mode=g("document_mode",d:"main")
  let private(k)=s(if named{k}else{k+"-blind"})
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,
    header:align(left,text(font:("Arial",)+latin-sans,size:12pt,style:"italic")[Journal of Oil Palm Research]))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:12.5mm,leading:lead,spacing:lead,justify:true)
  // The current Word sample restarts neither line numbers nor paragraphs between pages.
  set par.line(numbering:n=>text(font:("Calibri",)+latin-sans,size:11pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:12pt) if g("line_numbers",d:true) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:lead)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,if h.numbering==none{upper(h.body)}else{context [#counter(heading).display(h.numbering) #upper(h.body)]}))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  let field(c,v)=if has(v){heading(numbering:none,c);v;parbreak()}
  let title()=block(width:100%,sticky:true,below:15.6pt,{
    set par(first-line-indent:0pt,justify:false)
    align(center,text(size:16pt,top-edge:16pt,weight:"bold",hyphenate:false,upper(meta.title)))
  })
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  let contact()=if named{
    set par(first-line-indent:0pt,justify:false)
    let corresponding=authors.filter(a=>a.at("corresponding",default:false))
    for a in if corresponding.len()>0{corresponding}else{authors}{
      [#a.name#if has(a.at("email",default:"")){[ — #a.email]}]
      parbreak()
    }
    if has(g("correspondence_phone")){[Telephone: #g("correspondence_phone")];parbreak()}
    if has(g("correspondence_address")){[Postal address: #g("correspondence_address")];parbreak()}
  }
  let cover()=if named and has(s("cover-letter")){
    heading(numbering:none,[COVER LETTER])
    contact()
    s("cover-letter")
    parbreak()
  }
  let separate(c,part,plural:false)=if has(c) and mode!="complete"{
    block(width:100%,above:lead,below:lead,[
      #part #if plural { [are] } else { [is] } submitted separately. Choose Export part → #part to view it.
    ])
  }
  // Exports remain independent of the software's anonymity switch.
  if mode=="highlights"{title();field([HIGHLIGHTS],s("highlights"));return}
  if mode=="graphical-abstract"{title();field([GRAPHICAL ABSTRACT],s("graphical-abstract"));return}
  if mode=="supplement"{title();field([SUPPLEMENTARY MATERIAL],s("supplementary"));refs();return}
  if mode=="cover-letter"{title();cover();return}
  title()
  if named{
    set par(first-line-indent:0pt,justify:false)
    let names=authors.map(a=>[#upper(a.name)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
    if names.len()>0{
      align(center,strong(if names.len()>1{[#names.slice(0,-1).join("; ") and #names.last()]}else{names.first()}))
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors.filter(a=>has(a.at("email",default:""))){
      emph([#if a.at("corresponding",default:false){[\*Corresponding author e-mail:]}else{[E-mail:]} #a.email])
      parbreak()
    }
    for a in authors.filter(a=>has(a.at("orcid",default:""))){[ORCID: #a.orcid];parbreak()}
  }
  field([ABSTRACT],s("abstract"))
  let words=meta.at("keywords_list",default:())
  if words.len()>0{
    set par(first-line-indent:0pt)
    [#strong[Keywords:] #words.map(lower).sorted().join(", ").]
    parbreak()
  }
  let dates=(("Received:",g("received_date")),("Accepted:",g("accepted_date")),("Published online:",g("published_date"))).filter(q=>has(q.last()))
  if dates.len()>0{set par(first-line-indent:0pt);dates.map(q=>[#strong(q.first()) #q.last()]).join("; ");parbreak()}
  separate(s("highlights"),[Highlights],plural:true)
  separate(s("graphical-abstract"),[Graphical abstract])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},align(center,
    if c.kind==table {strong(upper([#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}. #c.body]))}
    else {emph([#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}. #c.body])}))
  show figure:set block(above:12pt,below:12pt)
  show ref:r=>context {
    if r.element!=none and r.element.func()==figure and r.element.kind in (image,table){emph(r)}else{r}
  }
  set table(align:center+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{field([ACKNOWLEDGEMENT],s("acknowledgements"));field([FUNDING],s("funding"))}
  field([CONFLICT OF INTEREST],private("competing-interests"))
  field([AI DISCLOSURE],s("ai-disclosure"))
  refs()
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [APPENDIX #counter(heading).display(h.numbering) #h.body]))
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if mode=="complete"{
    field([HIGHLIGHTS],s("highlights"))
    field([GRAPHICAL ABSTRACT],s("graphical-abstract"))
    field([SUPPLEMENTARY MATERIAL],s("supplementary"))
    cover()
  }else{
    separate(s("supplementary"),[Supplementary material])
    if named{separate(s("cover-letter"),[Cover letter])}
  }
}
