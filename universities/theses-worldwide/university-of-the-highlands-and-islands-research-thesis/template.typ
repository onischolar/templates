#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let named=not meta.is_blind
  let person(k)=if named{get(k)}else{""}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1

  let font=if get("font_choice")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let language="en"
  let gap=if get("line_spacing")=="2"{15.6pt}else{8.7pt}
  let margin=if get("binding")=="duplex"{(inside:40mm,outside:15mm,top:20mm,bottom:20mm)}else{(left:40mm,right:15mm,top:20mm,bottom:20mm)}
  let work=("body","abstract","acknowledgements","preface","appendix","bibliography","bib_manual","declaration","objectives","accompanying_material","definitions","glossary","covid_statement","dedication","introduction","endnotes","abbreviations","additional_bibliography").any(k=>has(at(k)))
  let award=if get("document_kind")=="doctoral"{if has(get("degree")){get("degree")}else{"Doctor of Philosophy"}}else{if has(get("degree")){get("degree")}else{"Master by Research"}}
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)

  set text(font:font,lang:language,region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:2*gap,below:gap,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front(t,b,listed:true)={next();show heading:set block(width:100%,above:0pt,below:gap,sticky:true);heading(level:1,numbering:none,outlined:listed,t);b}
  let chapter(h)={next();block(width:100%,above:0pt,below:gap,sticky:true,[#if h.numbering!=none{[#counter(heading).at(h.location()).first(). ]}#h.body])}
  let appendix(app)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,above:0pt,below:gap,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])
    }
    show heading.where(level:2):set heading(supplement:[Section])
    show heading.where(level:3):set heading(supplement:[Section])
    show heading.where(level:4):set heading(supplement:[Section])
    show heading.where(level:5):set heading(supplement:[Section])
    if not nodes(app).any(root){heading(level:1,[Supplementary material])}
    app
  }
  let refs()={
    if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:gap)}else{at("bib_manual")}
  }

  let name-cover=if not has(name){""}else if has(person("family_name")) and name.ends-with(person("family_name")){
    name.slice(0,name.len() - person("family_name").len())+upper(person("family_name"))
  }else{
    let a=name.split(" ")
    if a.len()==1{upper(name)}else{a.slice(0,a.len() - 1).join(" ")+" "+upper(a.last())}
  }
  let counted=get("cover_folio")=="yes"
  set page(numbering:if counted{"1"}else{none},footer:if counted{context align(right,counter(page).display("1"))}else{none},footer-descent:12pt)
  counter(page).update(1)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    v(42pt)
    text(size:18pt,meta.title)
    if has(get("subtitle")){parbreak();text(size:14pt,get("subtitle"))}
    v(44pt)
    if has(name-cover){text(size:14pt,name-cover);parbreak()}
    if has(person("department")){person("department");parbreak()}
    [University of the Highlands and Islands]
    v(38pt)
    [This thesis is submitted in partial fulfilment of the requirements of the University of the Highlands and Islands for the degree of #award.]
    if has(get("date")){v(20pt);get("date")}
    if has(person("supervisors")){v(20pt);[Supervisors: #person("supervisors")]}
    if has(person("funding")){v(20pt);person("funding")}
    if has(person("collaboration")){v(20pt);person("collaboration")}
  }))
  if work{
    next()
    set page(numbering:"1",footer:context align(right,counter(page).display("1")),footer-descent:12pt)
    if not counted{counter(page).update(1)}
    if has(at("abstract")){front([Abstract],at("abstract"))}
    if has(at("covid_statement")){front([COVID-19 impact statement],at("covid_statement"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Contents],{set par(first-line-indent:0pt,leading:2pt,spacing:4pt);show outline.entry.where(level:1):set block(above:7pt,below:0pt);outline(title:none,depth:5,indent:.28in)},listed:false)
    }
    for (t,k) in (([List of tables],table),([List of figures],image)){
      context if query(figure.where(kind:k)).len()>0{front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:4pt);outline(title:none,target:figure.where(kind:k))})}
    }
    if has(at("accompanying_material")){front([List of accompanying material],at("accompanying_material"))}
    if has(at("preface")){front([Preface],at("preface"))}
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if named and has(at("dedication")){front([Dedication],at("dedication"))}
    if named and has(at("declaration")){
      front([Author’s declaration],{
        at("declaration")
        v(25pt)
        line(length:3in,stroke:.5pt)
        if has(name){parbreak();name}
        if has(person("declaration_date")){parbreak();person("declaration_date")}
      })
    }
    if has(at("definitions")){front([Definitions],at("definitions"))}
    if has(at("abbreviations")){front([Abbreviations],at("abbreviations"))}
    next()
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter],outlined:true)
      show heading.where(level:1):h=>chapter(h)
      if has(at("objectives")){front([Objectives],at("objectives"))}
      if has(at("introduction")){front([Introduction],at("introduction"))}
      at("body")
    }
    if has(at("appendix")){appendix(at("appendix"))}
    if has(at("glossary")){front([Glossary],at("glossary"))}
    if has(at("endnotes")){front([Endnotes],at("endnotes"))}
    if has(at("bibliography")) or has(at("bib_manual")){front(if has(get("reference_title")){get("reference_title")}else{[References]},refs())}
    if has(at("additional_bibliography")){front([Bibliography],at("additional_bibliography"))}
  }
}
