#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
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
  let unit=get("unit")
  let program=get("program")
  let field=get("degree_field")
  let year=get("year")
  let month=get("month",default:"May")
  let chair=if named{get("chair")}else{""}
  let cochair=if named{get("cochair")}else{""}
  let members=if named{get("members").split(regex(";\\s*")).filter(x=>x!="")}else{()}
  let chapter-fig=get("figure_numbering",default:"chapter")=="chapter"
  let size=12pt
  let leading=15.6pt
  let single=3.9pt
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("abbreviations","symbols","glossary","acknowledgements","dedication","abstract","preface","epigraph","introduction","body","conclusion","appendix","endnotes","biography").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:if doctor{leading}else{leading+10pt},first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let abstract-title=if doctor{[ABSTRACT OF THE DISSERTATION]}else{[ABSTRACT OF THE THESIS]}
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,compact({
      if doctor{v(33pt)}
      [WASHINGTON UNIVERSITY IN ST. LOUIS]
      if has(unit){v(10pt);unit}
      if has(program){linebreak();program}
      if doctor and (has(chair) or has(cochair) or members.len()>0){
        v(30pt)
        [Dissertation Examination Committee:]
        if has(chair){linebreak();[#chair, Chair]}
        if has(cochair){linebreak();[#cochair, Co-Chair]}
        for x in members{linebreak();x}
      }
      v(if doctor{1.25fr}else{2.1fr})
      if has(meta.title){meta.title}
      if has(author){linebreak();[by];linebreak();author}
      v(1fr)
      if doctor{[A dissertation presented to]}else{[A thesis presented to]}
      linebreak()
      [Washington University in St. Louis]
      linebreak()
      [in partial fulfillment of the]
      linebreak()
      [requirements for the degree]
      if has(degree){linebreak();[of #degree]}
      v(1.15fr)
      if has(year){[#month #year];linebreak()}
      [St. Louis, Missouri]
      if doctor{v(19pt)}else{v(70pt)}
    }))
  })
  if content and named and get("copyright",default:"yes")=="yes" and (has(year) or has(author)){
    page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
      v(if doctor{299pt}else{232pt})
      align(center,compact(if has(year) and has(author){[© #year, #author]}else{[© #year #author]}))
    })
  }
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading+12pt},below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    if it.body==abstract-title{
      set text(size:12pt,weight:"regular")
      align(center,it)
    }else{
      set text(size:if it.level==1{24pt}else if it.level==2{18pt}else if it.level==3{14pt}else{12pt},weight:"bold")
      align(if it.level==1{center}else{left},if it.level==1{underline(it)}else{it})
    }
  })
  let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:true)=if present(k){title(x,listed:listed);src(k);next()}
  let compact-outline(sel)={
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    show outline.entry:set block(above:6pt)
    show outline.entry:it=>if it.element.func()==heading and it.element.body==abstract-title{
      link(it.element.location(),it.indented(it.prefix(),[Abstract #box(width:1fr,repeat([.])) #it.page()]))
    }else{it}
    outline(title:none,target:sel,depth:3,indent:18pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    compact-outline(sel)
    next()
  }
  if content{
    set page(margin:(top:1in,left:1in,right:1in,bottom:94pt),numbering:"i",footer:folio("i"),footer-descent:8pt)
    counter(page).update(2)
    next()
    if ("introduction","body","conclusion","appendix","abstract","biography").any(present) or b{
      title([Table of Contents])
      compact-outline(heading.where(outlined:true))
      next()
    }
    list([List of Figures],figure.where(kind:image,outlined:true))
    list([List of Tables],figure.where(kind:table,outlined:true))
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    if named and present("acknowledgements"){
      title([Acknowledgments],listed:true)
      src("acknowledgements")
      if has(author){v(leading);align(right,author)}
      v(leading)
      [Washington University in St. Louis]
      if has(year){parbreak();[#month #year]}
      next()
    }
    if named and present("dedication"){align(center+horizon,compact(src("dedication")));next()}
    if present("abstract"){
      title(abstract-title,listed:true)
      align(center,{
        set text(weight:"regular")
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if has(meta.title){meta.title;parbreak()}
        if has(author){[by];parbreak();author;parbreak()}
        if has(degree) or has(field){
          if has(degree) and has(field){[#degree in #field]}else if has(degree){degree}else{field}
          parbreak()
        }
        if has(program){program;parbreak()}
        if has(year){[Washington University in St. Louis, #year]}else{[Washington University in St. Louis]}
        if has(chair){parbreak();[Professor #chair, Chair]}
        if has(cochair){parbreak();[Professor #cochair, Co-Chair]}
      })
      v(leading)
      src("abstract")
      next()
    }
    front("preface",[Preface])
    set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
    counter(page).update(1)
    next()
    if present("epigraph"){align(center+horizon,compact(src("epigraph")));next()}
    set par(spacing:leading+10pt)
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#counter(heading).get().first().#n]}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#counter(heading).get().first().#n]}else{"1"})
    set math.equation(numbering:if chapter-fig{n=>[(#counter(heading).get().first().#n)]}else{"(1)"})
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show quote.where(block:true):it=>pad(left:36pt,compact(it))
    show footnote.entry:it=>compact(it)
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show heading.where(level:6):set heading(numbering:none,outlined:false)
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
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("endnotes"){next();title([Endnotes],listed:true);src("endnotes")}
    if b{
      next()
      title(get("bib_title",default:"References"),listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()):]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#numbering("A",counter(heading).get().first()).#n)]}else{"(1)"})
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if named and present("biography"){next();title([Curriculum Vitae],listed:true);src("biography")}
  }
}
