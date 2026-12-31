#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(continued:(none,"(Continued)","(Continued)"),repeat-caption:true)
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let mode=g("document_mode",d:"main")
  let p(k)=if named{g(k)}else{""}
  let private(k)=s(if named{k}else{k+"-blind"})
  let lead=1.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:5mm,leading:lead,spacing:lead,justify:true)
  let hnum(..ns)=if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())}
  set heading(numbering:hnum)
  show heading:set text(size:10pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:12pt,below:5pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  let field(c,v,required:false)=if has(v) or required{heading(numbering:none,c);if has(v){v;parbreak()}}
  let title()=block(width:100%,sticky:true,below:6pt,{
    set par(first-line-indent:0pt,justify:false)
    text(size:14pt,top-edge:14pt,weight:"bold",hyphenate:false,meta.title)
  })
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:8mm)}else{s("bib_manual")}
  }
  let supplementary()=if has(s("supplementary")){field([Supporting Information],s("supplementary"))}
  if mode=="highlights"{title();field([Highlights],s("highlights"));return}
  if mode=="graphical-abstract"{title();field([Graphical Abstract],s("graphical-abstract"));return}
  if mode=="supplement"{title();supplementary();refs();return}
  if mode=="cover-letter"{title();if named{field([Cover Letter],s("cover-letter"))};return}
  title()
  if named{
    {
      set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt,justify:false)
      let names=authors.map(a=>[#a.name#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      if names.len()>0{text(size:9pt,weight:"bold",names.join(", "));parbreak()}
      for (i,u) in orgs.enumerate(){text(size:9pt,[#if orgs.len()>1{super(str(i+1))} #u]);parbreak()}
      for a in authors{
        if has(a.at("email",default:"")){text(size:9pt,[#if a.at("corresponding",default:false){[Corresponding author:]}else{[Email:]} #a.email]);parbreak()}
        if has(a.at("orcid",default:"")){text(size:9pt,[ORCID: #a.orcid]);parbreak()}
      }
      if has(p("correspondence_address")){text(size:9pt,p("correspondence_address"));parbreak()}
      if has(p("correspondence_phone")){text(size:9pt,[Telephone: #p("correspondence_phone")]);parbreak()}
    }
    v(6pt)
  }
  let dates=(
    ("Received:",g("received_date")),("Revised:",g("revised_date")),("Accepted:",g("accepted_date")),("Published:",g("published_date"))
  ).filter(q=>has(q.last()))
  let words=meta.at("keywords_list",default:())
  if has(s("abstract")) or words.len()>0 or dates.len()>0{
    set text(size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt,justify:true)
    grid(columns:(70%,1fr),column-gutter:5mm,align:(left+top,left+top),
      {if has(s("abstract")){[#strong[Abstract] - #s("abstract")]}},
      {if dates.len()>0{strong[Article History];parbreak();for q in dates{[#q.first() #q.last()];parbreak()}};if words.len()>0{strong[Keywords];parbreak();emph(words.join("; "))}})
    v(8pt)
  }
  let separate(c,part,plural:false)=if has(c) and mode!="complete"{
    block(width:100%,above:5pt,below:5pt,[#part #if plural{[are]}else{[is]} submitted separately. Choose Export part → #part to view it.])
  }
  separate(s("highlights"),[Highlights],plural:true)
  separate(s("graphical-abstract"),[Graphical abstract])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(center,[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering).]} #c.body]))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:2pt)
  show raw:set text(font:("Courier New",)+mono-stack,size:9pt,style:"italic")
  set math.equation(numbering:"(1)",number-align:right,supplement:[Eq.])
  show math.equation.where(block:true):set align(left)
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{field([Acknowledgements],s("acknowledgements"),required:true)}
  field([Funding],if has(private("funding")){private("funding")}else if g("funding_status",d:"custom")=="none"{[This study was not supported by any grants from funding bodies in the public, private, or not-for-profit sectors.]},required:true)
  field([Declaration of Competing Interests],if has(private("competing-interests")){private("competing-interests")}else if g("coi_status",d:"custom")=="none"{[The authors declare no conflicts of interest.]},required:true)
  if named or has(private("author-contributions")){field([CRediT Author Contribution Statement],private("author-contributions"),required:true)}
  field([Availability of Data and Materials],if has(private("data-availability")){private("data-availability")}else if g("data_status",d:"custom")=="none"{[Data sharing is not applicable because no new datasets were generated or analysed.]},required:true)
  heading(numbering:none,[Ethics Declaration])
  if has(private("ethics")){private("ethics")}
  else if g("ethics_status",d:"custom")=="none"{[This study did not involve human participants or animal subjects. Ethical approval was therefore not required.]}
  if has(private("consent")){parbreak();private("consent")}
  parbreak()
  field([Generative AI Disclosure],if has(s("ai-disclosure")){s("ai-disclosure")}else if g("ai_status",d:"custom")=="none"{[No generative artificial intelligence tools were used in the preparation of this manuscript. All intellectual content is original and solely attributable to the authors.]}else if g("ai_status",d:"custom")=="language"{[AI-based tools were used solely for language editing and grammar refinement. No AI content generation or data interpretation was performed.]},required:true)
  if named{field([Preprint],s("preprint"))}
  refs()
  context {
    let appendix=query(<ijame-appendix-start>).first(default:none)
    let tables=query(figure.where(kind:table)).filter(f=>f.caption!=none and (appendix==none or f.location().page() < appendix.location().page()))
    if tables.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,[Table Legends])
      set par(first-line-indent:0pt)
      for f in tables{
        [#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}. #f.caption.body]
        parbreak()
      }
    }
  }
  if has(s("symbols")) or has(s("abbreviations")){
    heading(numbering:none,[Abbreviations])
    s("symbols")
    parbreak()
    s("abbreviations")
    parbreak()
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    pdf.artifact([#metadata(none)<ijame-appendix-start>])
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if mode=="complete"{
    field([Highlights],s("highlights"))
    field([Graphical Abstract],s("graphical-abstract"))
    supplementary()
    if named{field([Cover Letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){separate(s("supplementary"),[Supporting information])}
    if named and has(s("cover-letter")){separate(s("cover-letter"),[Cover letter])}
  }
}
