#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="ro"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figura")
  let TB=T("Table","Tabelul")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,numbering:none,number-align:right+top)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:false,first-line-indent:(amount:12.7mm,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:15.6pt,below:1.8pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,above:5pt,below:5pt,{
    set par(first-line-indent:0pt,justify:false,leading:1.8pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);parbreak()}
    text(style:"italic",c.body)
  })
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Anexa")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:1.8pt,entry-spacing:1.8pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Cuvinte-cheie")): #kw]}
  }
  let dept=if g("department")=="applied"{[Departamentul de Psihologie Aplicată și Psihoterapie]}else{[Departamentul de Psihologie și Științe Cognitive]}
  let degree=if g("degree")=="master"{[Disertație de masterat]}else{[Teză de licență]}
  let author=if meta.is_blind{""}else if has(g("author_display")){g("author_display")}else{au.map(a=>a.name).join(", ")}
  let any-work=("abstract","abstract-other","acknowledgements","introduction","body","conclusion","bibliography","appendix","declaration","abbreviations").any(k=>has(s(k)))
  let cover(inner:false)={
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:12pt)
    align(center,{
      [UNIVERSITATEA DIN BUCUREȘTI]
      parbreak()
      [FACULTATEA DE PSIHOLOGIE ȘI ȘTIINȚELE EDUCAȚIEI]
      parbreak()
      dept
      v(1fr)
      text(size:16pt,weight:"bold",meta.title)
      parbreak()
      text(size:14pt,degree)
      v(.4fr)
      if has(author){text(size:14pt,author)}
    })
    if inner and not meta.is_blind and has(g("supervisor")){
      v(15mm)
      align(right,[Coordonator științific: #g("supervisor")])
    }
    v(1fr)
    if has(g("year")){align(center,g("year"))}
  }
  page(numbering:none, cover())
  set page(numbering:"1",number-align:top+right)
  if any-work or has(g("supervisor")){
    cover(inner:true)
  }
  if any-work{
    let front(n,b,kw:[])=if has(b) or has(kw){
      pagebreak(weak:true)
      set par(first-line-indent:0pt)
      heading(level:1,numbering:none,n)
      b
      if has(kw){parbreak();[*#if n==[Abstract]{"Keywords"}else{"Cuvinte-cheie"}:* #kw]}
    }
    front(T([Abstract],[Rezumat]),s("abstract"),kw:meta.keywords_list.join(", "))
    front(T([Rezumat],[Abstract]),s("abstract-other"),kw:g("keywords_other"))
    if not meta.is_blind{front(T([Acknowledgements],[Mulțumiri]),s("acknowledgements"))}
    front(T([Abbreviations],[Abrevieri]),s("abbreviations"))
    if has(s("body")) or has(s("introduction")){
      pagebreak(weak:true)
      outline(title:T([Contents],[Cuprins]),depth:3)
      pagebreak(weak:true)
      show heading.where(level:1):h=>{pagebreak(weak:true);align(center,text(weight:"bold",upper(h.body)))}
      show heading.where(level:2):set block(above:13.8pt,below:4pt,sticky:true)
      show heading.where(level:3):set text(weight:"bold")
      show heading.where(level:4):set text(weight:"bold")
      show heading.where(level:5):set text(weight:"bold")
      field(T([Introduction],[Introducere]),s("introduction"))
      s("body")
      field(T([Conclusions],[Concluzii]),s("conclusion"))
    }
    if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
      pagebreak(weak:true)
      bib-section(T([References],[Referințe]))
    }
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if not meta.is_blind and has(s("declaration")){front(T([Declaration],[Declarație]),s("declaration"))}
  }
}
