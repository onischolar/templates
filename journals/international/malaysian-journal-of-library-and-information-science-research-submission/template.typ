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
  let mode=meta.at("document_mode",default:"main")
  let lead=1.65pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:33mm,right:33mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold",hyphenate:false)
  show heading:set block(width:100%,sticky:true,above:12pt,below:4pt)
  show heading.where(level:1):set par(justify:false)
  show heading.where(level:2):set par(justify:false)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,sticky:true,upper(h.body))
  show heading.where(level:3):h=>strong[#h.body. ]
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  let field(label,v,required:false)=if has(v) or required{heading(numbering:none,label);if has(v){v;parbreak()}}
  let private(k)=s(if named{k}else{k+"-blind"})
  let title()=block(width:100%,sticky:true,below:10pt,{
    set par(justify:false)
    align(center,text(font:("Berlin Sans FB Demi",)+latin-sans,size:26pt,top-edge:26pt,weight:"bold",hyphenate:false,meta.title))
  })
  let author-info()=if named{
    set par(justify:false)
    align(center,{
      let names=authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      if names.len()>0{strong(names.join(" and "));parbreak()}
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>has(a.at("email",default:""))){[e-mail: #if a.at("corresponding",default:false){[\*]}#a.email];parbreak()}
      for a in authors.filter(a=>has(a.at("orcid",default:""))){[ORCID ID: #a.orcid];parbreak()}
    })
    v(6pt)
  }
  let abstract()={
    if has(s("abstract")){field([ABSTRACT],s("abstract"))}
    let words=meta.at("keywords_list",default:())
    if words.len()>0{parbreak();[#strong[Keywords:] #words.join("; ")];parbreak()}
  }
  title()
  author-info()
  abstract()
  if mode=="title-page"{return}
  if mode=="complete" and named{pagebreak(weak:true);title();abstract()}
  show figure.caption:c=>context {
    let cap=[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}: #c.body]
    block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},if measure(cap).width>140mm{par(justify:true,cap)}else{align(center,cap)})
  }
  show figure.caption:set text(size:11pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:2pt)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named or has(s("ai-disclosure")){
    heading(numbering:none,[ACKNOWLEDGMENTS])
    if named{s("acknowledgements");parbreak();s("funding");parbreak()}
    s("ai-disclosure")
    parbreak()
  }
  field([CONFLICT OF INTEREST],private("competing-interests"),required:true)
  heading(numbering:none,[ETHICAL APPROVAL AND INFORMED CONSENT STATEMENTS])
  private("ethics")
  parbreak()
  private("consent")
  parbreak()
  if named or has(private("author-contributions")){field([AUTHOR CONTRIBUTIONS],private("author-contributions"),required:true)}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:8mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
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
}
