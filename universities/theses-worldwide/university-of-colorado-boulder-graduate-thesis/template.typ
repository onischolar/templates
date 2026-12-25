#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree")
  let department=get("department")
  let initials=get("degree_abbr",default:if doctoral and degree=="Doctor of Philosophy"{"Ph.D."}else if not doctoral and degree=="Master of Arts"{"M.A."}else if not doctoral and degree=="Master of Science"{"M.S."}else{""})
  let year=get("year")
  let prior=if named{get("prior_degrees").split(regex(";\\s*")).filter(has)}else{()}
  let members=if named{get("members").split(regex(";\\s*")).filter(has)}else{()}
  let advisor=if named{get("advisor")}else{""}
  let abstract-name=if named{get("abstract_author",default:author)}else{""}
  let split=get("folio_style",default:"split")=="split"
  let frontfmt=if split{"i"}else{"1"}
  let print-cover=get("print_hidden",default:"no")=="yes"
  let chapter-fig=get("figure_numbering",default:"continuous")=="chapter"
  let prefront=get("preface_position",default:"front")=="front"
  let intro-front=get("intro_position",default:"body")=="front"
  let leading=if get("spacing",default:"double")=="single"{1.8pt}else if get("spacing")=="one-half"{6pt}else{12pt}
  let single=1.8pt
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let any-content=("abstract","dedication","acknowledgements","preface","abbreviations","symbols","glossary","introduction","body","conclusion","endnotes","appendix").any(present) or bib
  let jump()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:if get("font_choice",default:"sans")=="serif"{latin-serif}else{latin-sans},size:12pt,fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:31pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none)
  page(paper:"us-letter",margin:1in,footer:if print-cover{folio(frontfmt)}else{none},{
    set par(leading:12pt,spacing:12pt,first-line-indent:0pt,justify:false)
    v(if members.len()>5{46pt}else{72pt})
    align(center,{
      if has(meta.title){upper(meta.title);parbreak()}
      if has(author){[by];parbreak();upper(author);parbreak()}
      for (i,d) in prior.enumerate(){d;parbreak()}
      v(24pt)
      [A thesis submitted to the]
      linebreak()
      [Faculty of the Graduate School of the]
      linebreak()
      [University of Colorado in partial fulfillment]
      linebreak()
      [of the requirement for the degree of]
      if has(degree){linebreak();degree}
      if has(department){linebreak();department}
      if has(year){linebreak();year}
    })
    if members.len()>0{
      v(12pt)
      align(right,{
        [Committee Members:]
        for n in members{parbreak();n}
      })
    }
  })
  show heading:set text(size:12pt)
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt)
    set text(weight:"regular")
    align(if it.level==1{center}else{left},if it.level==1{upper(it)}else{it})
  })
  let heading-page(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:false)=if present(k){heading-page(x,listed:listed);src(k);jump()}
  let list-contents(sel,prefix:none)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    if prefix!=none{prefix;v(leading)}
    show outline.entry:set block(above:leading)
    show outline.entry:it=>{
      if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let n=counter(heading).at(it.element.location()).first()
        let appendix=it.element.supplement==[Appendix]
        let label=if appendix{numbering("A.",n)}else{numbering("I.",n)}
        if appendix and n==1{[APPENDIX];v(single)}
        link(it.element.location(),it.indented(label,[#upper(it.element.body) #box(width:1fr,repeat([.])) #it.page()]))
      }else{it}
    }
    outline(title:none,target:sel,depth:3,indent:18pt)
  }
  let list(x,sel,prefix)=context if query(sel).len()>0{
    heading-page(x)
    list-contents(sel,prefix:prefix)
    jump()
  }
  if any-content{
    set page(numbering:frontfmt,footer:folio(frontfmt),footer-descent:8pt)
    counter(page).update(2)
    jump()
    if present("abstract"){
      heading-page([ABSTRACT],listed:false)
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      if has(abstract-name) or has(initials) or has(department){
        if has(initials) or has(department){[#abstract-name (#((initials,department).filter(has).join(", ")))]}else{abstract-name}
        parbreak()
      }
      if has(meta.title){meta.title;parbreak()}
      if has(advisor){[Thesis directed by #advisor];parbreak()}
      v(leading)
      src("abstract")
      jump()
    }
    if named and present("dedication"){
      if not print-cover{
        page(paper:"us-letter",margin:1in,numbering:none,footer:none,{heading-page([DEDICATION]);src("dedication")})
      }else{
        heading-page([DEDICATION]);src("dedication");jump()
      }
    }
    if named{front("acknowledgements",[ACKNOWLEDGMENTS])}
    if ("body","introduction","conclusion","appendix","abstract").any(present) or bib{
      heading-page([CONTENTS])
      list-contents(heading.where(outlined:true),prefix:[CHAPTER])
      jump()
    }
    list([TABLES],figure.where(kind:table,outlined:true),[Table])
    list([FIGURES],figure.where(kind:image,outlined:true),[Figure])
    front("abbreviations",[ABBREVIATIONS])
    front("symbols",[SYMBOLS])
    front("glossary",[GLOSSARY])
    if prefront{front("preface",[PREFACE])}
    if intro-front and present("introduction"){
      if not seq(src("introduction")).any(major){heading-page([INTRODUCTION],listed:true)}
      src("introduction")
      jump()
    }
    if split{
      counter(page).update(1)
    }
    set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
    jump()
    if not prefront{front("preface",[PREFACE])}
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",default:"bottom")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show footnote.entry:it=>compact(it)
    show quote.where(block:true):it=>pad(left:36pt,compact(it))
    let chapters(c)=for x in seq(c){if major(x){jump()};x}
    set heading(numbering:(..n)=>if n.pos().len()==1{[CHAPTER #numbering("I",n.pos().first()) #linebreak()]}else{none},supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none,supplement:none)
    show heading.where(level:3):set heading(numbering:none,supplement:none)
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
    set math.equation(numbering:if chapter-fig{n=>[(#calc.max(1,counter(heading).get().first()).#n)]}else{"(1)"})
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        counter(footnote).update(0)
        if chapter-fig{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
      }
      it
    }
    counter(heading).update(0)
    if not intro-front and present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      jump()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      jump()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("endnotes"){jump();heading-page([ENDNOTES],listed:true);src("endnotes")}
    if bib{
      jump()
      heading-page(get("bib_title",default:"BIBLIOGRAPHY"),listed:true)
      render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[APPENDIX #numbering("A",n.pos().first()) #linebreak()]}else{none},supplement:[Appendix])
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)]}else{"(1)"})
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
  }
}
