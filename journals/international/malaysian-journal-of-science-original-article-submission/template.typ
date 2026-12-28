#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let mode=g("export_part",d:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set page(paper:"a4",margin:(top:25mm,bottom:15mm,left:20mm,right:20mm),numbering:"1",number-align:bottom+center)
  set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt,justify:true)
  let title()=block(width:100%,below:14pt,sticky:true,text(size:14pt,top-edge:14pt,weight:"bold",upper(meta.title)))
  let names()={
    for (i,a) in authors.enumerate(){
      if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
      strong([#a.name#if units(a).len()>0{super(numbering("a",i+1))}#if a.at("corresponding",default:false){super("*")}])
    }
    parbreak()
    v(10pt)
    for (i,a) in authors.enumerate(){
      let org=units(a).join("; ")
      let email=a.at("email",default:"")
      if has(org) or has(email){
        [#if has(org){[#super(numbering("a",i+1)) #org]}#if has(email){[ E-mail: #email]}]
        parbreak()
      }
    }
    let email=if has(g("corresponding_author")){g("corresponding_author")}else{authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).join("; ")}
    if has(email){[*Corresponding Author:* #email];parbreak()}
  }
  let titlepage()={
    title()
    if named{names()}
    let fs=(biological:"Biological Sciences",bioinformatics:"Bioinformatics and Computational Biology",physics:"Physics",mathematics:"Mathematical Sciences",chemistry:"Chemistry",geology:"Geology")
    if named{
      v(14pt)
      strong([Field of Interest])
      parbreak()
      for (key,val) in fs{[#if key==g("field"){[☒]}else{[☐]} #val];parbreak()}
      v(12pt)
      strong([Nomination of three potential reviewers])
      parbreak()
      for (i,vv) in g("reviewers").split(";").map(str.trim).filter(has).enumerate(){[#(i+1). #vv];parbreak()}
    }
  }
  if mode=="title"{titlepage();return}
  if mode=="complete"{titlepage();pagebreak(weak:true)}
  let graphic()={set figure(numbering:none);s("graphical-abstract")}
  if mode=="graphical"{title();graphic();return}
  title()
  if named and mode=="manuscript"{names()}
  let abstract=if has(s("abstract")) and has(s("abstract-en")) and s("abstract")!=s("abstract-en"){s("abstract")+parbreak()+s("abstract-en")}else if has(s("abstract")){s("abstract")}else{s("abstract-en")}
  let words=g("keywords_list",d:()).join(", ")
  if has(abstract){[#strong([ABSTRACT]) #h(12pt) #abstract];parbreak()}
  if has(words){[#strong([Keywords:]) #words];parbreak()}
  if has(s("abstract-ms")){set text(lang:"ms");[#strong([ABSTRAK]) #h(12pt) #s("abstract-ms")];parbreak()}
  if has(g("keywords_ms")){[#strong([Kata kunci:]) #g("keywords_ms")];parbreak()}
  if has(s("graphical-abstract")){
    if mode=="complete"{heading(numbering:none,[GRAPHICAL ABSTRACT]);graphic();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}else{[The graphical abstract is exported separately using Export part → Graphical abstract.];parbreak()}
  }
  set heading(numbering:"1.",supplement:[Section])
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:13.8pt)
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:27.6pt,below:13.8pt,context [#if it.numbering!=none{counter(heading).display(it.numbering);h(12pt)}#upper(it.body)])
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering)]). #it.body]))
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  s("body")
  s("figures");s("tables")
  if named and has(s("acknowledgements")){parbreak();heading(level:1,[ACKNOWLEDGEMENT]);s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    parbreak()
    heading(level:1,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:27.6pt,below:13.8pt,context [Appendix #counter(heading).display(it.numbering) #it.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
}
