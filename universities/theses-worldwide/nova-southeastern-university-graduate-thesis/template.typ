#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #counter(figure.where(kind:table)).display() (Continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let degree=if doctoral{"Doctor of Philosophy"}else{get("master_degree",default:"Master of Science")}
  let specialty=get("specialty")
  let month=get("defense_month")
  let keywords=meta.at("keywords",default:"")
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","acknowledgements","preface","abbreviations","symbols","introduction","body","conclusion","appendix").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let size=12pt
  let leading=9pt
  let baseline=size+leading
  let single=1.8pt
  set document(title:meta.title,author:names,keywords:keywords)
  set text(font:("Times New Roman",)+latin-serif,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,compact({
      if not doctoral{v(14pt)}
      text(size:14pt,[NOVA SOUTHEASTERN UNIVERSITY])
      v(17pt)
      text(size:13pt,[HALMOS COLLEGE OF ARTS AND SCIENCES])
      if has(meta.title){
        v(97pt)
        text(size:14pt,meta.title)
      }
      if has(author){
        v(if doctoral{113pt}else{97pt})
        text(size:14pt,[By])
        v(17pt)
        text(size:14pt,author)
      }
      v(42pt)
      [Submitted to the Faculty of]
      linebreak()
      [Halmos College of Arts and Sciences]
      linebreak()
      [in partial fulfillment of the requirements for]
      linebreak()
      if has(specialty){[the degree of #degree with a specialty in:]}else{[the degree of #degree]}
      if has(specialty){
        v(if doctoral{14pt}else{28pt})
        specialty
      }
      v(if doctoral{42pt}else{55pt})
      [Nova Southeastern University]
      if has(month){v(26pt);month}
    }))
  })
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(size:size,weight:"bold")
    align(if it.numbering==none{center}else{left},it)
  })
  let title(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let front(k,t,listed:false)=if present(k){title(t,listed:listed);src(k);next()}
  let list(t,sel)=context if query(sel).len()>0{
    title(t,listed:true)
    outline(title:none,target:sel)
    next()
  }
  if substantial{
    set page(numbering:"i",footer:auto,number-align:center+bottom,footer-descent:24pt)
    counter(page).update(1)
    next()
    if present("abstract"){
      title([Abstract])
      compact({
        src("abstract")
        if has(keywords){parbreak();[Keywords: #keywords]}
      })
      next()
    }
    if named{front("acknowledgements",[Acknowledgments])}
    front("preface",[Preface])
    if ("introduction","body","conclusion","appendix").any(present) or bib{
      title([Table of Contents])
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
      next()
    }
    if get("lists",default:"on")=="on"{
      list([List of Figures],figure.where(kind:image,outlined:true))
      list([List of Tables],figure.where(kind:table,outlined:true))
    }
    front("abbreviations",[List of Abbreviations],listed:true)
    front("symbols",[List of Symbols],listed:true)
    set page(numbering:"1")
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    set figure(gap:7pt)
    show figure:set block(above:2*baseline,below:2*baseline)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,compact(it)))
    set heading(numbering:"1.1",supplement:[Section])
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
    }
    if present("body"){src("body")}
    if present("conclusion"){
      if not seq(src("conclusion")).any(major){heading(level:1)[Summary and Conclusions]}
      src("conclusion")
    }
    if bib{
      next()
      title([References],listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:12pt,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      for x in seq(src("appendix")){
        if major(x){next()}
        x
      }
    }
  }
}
