#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>none)
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let next()=pagebreak(weak:true)
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree")
  let year=get("year")
  let prior=if named{get("prior_degrees").split(regex(";\\s*")).filter(s=>s!="")}else{()}
  let prof=if named{get("major_professor")}else{""}
  let family=get("font_family",default:"serif")
  let font=if family=="sans"{latin-sans}else{latin-serif}
  let size=int(get("font_size",default:"12"))*1pt
  let line=2.3*size
  let leading=line - size
  let single=.24*size
  let spaced=get("paragraph_style",default:"indent")=="space"
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("abstract","dedication","acknowledgements","abbreviations","symbols","glossary","introduction","body","conclusion","appendix","endnotes").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:if spaced{leading+size}else{leading},first-line-indent:if spaced{0pt}else{(amount:36pt,all:true)},justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    set text(size:12pt)
    align(center,compact({
      if has(meta.title){upper(meta.title)}
      v(.65fr)
      if has(author){[by]}
      v(.65fr)
      if has(author){upper(author)}
      for p in prior{linebreak();p}
      v(1fr)
      if doctor{[A dissertation submitted in partial fulfillment of the requirements]}else{[A thesis submitted in partial fulfillment of the requirements]}
      if has(degree){linebreak();[for the degree of #degree]}
      if has(get("department")){linebreak();[in the #get("department")]}
      if has(get("college")){linebreak();[in the #get("college")]}
      linebreak()
      [at the University of Central Florida]
      linebreak()
      [Orlando, Florida]
      v(1fr)
      if has(year){
        [#get("term",default:"Spring") Term]
        linebreak()
        year
      }
      v(1fr)
      if has(prof){[Major Professor: #prof]}
      v(34pt)
    }))
  })
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:if it.level==1{leading+12pt}else{leading},sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    set text(size:if it.level==1{14pt}else{size},weight:if it.level<=2{"bold"}else{"regular"},style:if it.level==3 or it.level==4{"italic"}else{"normal"})
    align(if it.level<=3{center}else{left},if it.level==1{upper(it)}else{it})
  })
  let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:false)=if present(k){title(x,listed:listed);src(k);next()}
  let compact-outline(sel,depth:6)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:set block(above:leading)
    show outline.entry.where(level:1):it=>if it.element.func()==heading and it.element.numbering!=none{upper(it)}else{it}
    outline(title:none,target:sel,depth:depth,indent:12pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    compact-outline(sel)
    next()
  }
  if content{
    set page(numbering:"i",footer:folio("i"),footer-descent:8pt)
    counter(page).update(2)
    next()
    if named and get("copyright",default:"yes")=="yes" and (has(author) or has(year)){
      v(4in)
      align(center,compact([© #year #author]))
      next()
    }
    front("abstract",[ABSTRACT])
    if named and present("dedication"){align(center+horizon,src("dedication"));next()}
    if named{front("acknowledgements",[ACKNOWLEDGMENTS])}
    if ("introduction","body","conclusion","appendix").any(present) or b{
      title([TABLE OF CONTENTS])
      compact-outline(heading.where(outlined:true))
      next()
    }
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    front("abbreviations",[LIST OF ABBREVIATIONS],listed:true)
    front("symbols",[LIST OF SYMBOLS],listed:true)
    front("glossary",[GLOSSARY],listed:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
    counter(page).update(1)
    next()
    set figure(gap:7pt)
    show figure:set block(above:leading+size,below:leading+size)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    let fmt=if get("chapter_style",default:"roman")=="roman"{"I"}else{"1"}
    set heading(numbering:n=>[CHAPTER #numbering(fmt,n):],supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[INTRODUCTION]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1)[CONCLUSION]}
      src("conclusion")
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      if not seq(src("appendix")).any(major){heading(level:1)[SUPPLEMENTARY MATERIAL]}
      chapters(src("appendix"))
    }
    if present("endnotes"){next();title([ENDNOTES],listed:true);src("endnotes")}
    if b{
      next()
      title([LIST OF REFERENCES],listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
  }
}
