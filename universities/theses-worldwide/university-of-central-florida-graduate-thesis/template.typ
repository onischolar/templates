#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults.with(table-align:center,continued:(p,last)=>none)
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ],())
  let present(k)=has(src(k))
  let next()=pagebreak(weak:true)
  let named=not meta.is_blind
  let author=if named{meta.authors.at(0,default:(:)).at("name",default:"")}else{""}
  let names=if has(author){(author,)}else{()}
  let title-text=get("title")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree")
  let year=get("year")
  let prior=if named{get("prior_degrees").split(regex(";\\s*")).filter(has)}else{()}
  let prof=if named{get("major_professor")}else{""}
  let font=if get("font_family",default:"serif")=="sans"{latin-sans}else{latin-serif}
  let size=int(get("font_size",default:"12"))*1pt
  let pitch=2*size
  let leading=pitch - size
  let single=.2*size
  let spaced=get("paragraph_style",default:"space")=="space"
  let b=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let content=("ai-declaration","abstract","dedication","acknowledgements","abbreviations","symbols","glossary","introduction","body","conclusion","appendix","endnotes").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let is-major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let caps(c)=if c.has("text"){upper(c.text)}else if c.has("children"){c.children.map(caps).join()}else if c.func()==emph{emph(caps(c.body))}else if c.func()==strong{strong(caps(c.body))}else{upper(c)}
  let upper-heading(h,num,kind)={
    let tag=h.at("label",default:none)
    let heading-text=if kind==[Appendix] and num==none{[APPENDIX: #caps(h.body)]}else{caps(h.body)}
    let updated=heading(level:1,numbering:num,outlined:true,bookmarked:true,supplement:kind,heading-text)
    if tag==none{updated}else{[#updated#tag]}
  }
  set document(title:if has(title-text){title-text}else{"Thesis"},author:names)
  set text(font:font,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:if spaced{leading+size}else{leading},first-line-indent:if spaced{0pt}else{(amount:36pt,all:true)},justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:(x:1in,top:100pt,bottom:76pt),numbering:none,header:none,footer:none,{
    set text(size:12pt)
    set par(leading:2.4pt,spacing:2.4pt,first-line-indent:0pt)
    align(center,{
      if has(title-text){upper(title-text)}
      v(1fr)
      if has(author){[by];v(.85fr);upper(author)}
      for p in prior{linebreak();p}
      v(.8fr)
      if doctor{[A dissertation submitted in partial fulfilment of the requirements]}else{[A thesis submitted in partial fulfilment of the requirements]}
      if has(degree){linebreak();[for the degree of #degree]}
      if has(get("department")){linebreak();[in the #get("department")]}
      if has(get("school")){linebreak();[in the #get("school")]}
      if has(get("college")){linebreak();[in the #get("college")]}
      linebreak()
      [at the University of Central Florida]
      linebreak()
      [Orlando, Florida]
      v(1.35fr)
      if has(year){[#get("term",default:"Spring") Term];linebreak();year}
      v(.5fr)
      if has(prof){[Major Professor: #prof]}
    })
  })
  let title(x,listed:false,kind:[Front matter])={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:kind)
    heading(level:1,x)
  }
  show heading:h=>{
    let level=h.level
    let main=level==1
    let before=if main{0pt}else if level==6{2*size}else{3.4*size}
    let after=if main{if h.supplement==[End matter] and h.body==[LIST OF REFERENCES]{3.4*size}else{4*size}}else if level==2{3*size}else if level==6{2*size}else{2.65*size}
    block(width:100%,above:before,below:after,sticky:true,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      set text(size:if main{1.2*size}else{size},weight:if main{"bold"}else{"regular"},style:if level in (3,4){"italic"}else{"normal"})
      let body=if main{
        upper(h)
      }else{h}
      if level==6{pad(left:.25in,underline(body))}else{align(if level<=3{center}else{left},body)}
    })
  }
  let front(k,x,listed:false)=if present(k){
    title(x,listed:listed)
    src(k)
    next()
  }
  let compact-outline(sel,depth:6,heading-list:false)={
    set text(size:size,weight:"regular")
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:it=>{
      let h=it.element
      let is-head=h.func()==heading
      let main=is-head and h.level==1
      let prefix=if not is-head{[#it.prefix():]}else{it.prefix()}
      let body=if main{upper(h.body)}else{it.body()}
      let row=it.indented(prefix,[#body #box(width:1fr,repeat([.],gap:.15em)) #it.page()])
      block(above:if heading-list{if main{3*size}else{2*size}}else{leading},below:single,link(h.location(),row))
    }
    outline(title:none,target:sel,depth:depth,indent:.25in)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    compact-outline(sel)
    next()
  }
  if content{
    set page(margin:(x:1in,top:102pt,bottom:72pt),numbering:"i",footer:folio("i"),footer-descent:14pt)
    counter(page).update(2)
    next()
    if named and get("copyright",default:"yes")=="yes" and (has(author) or has(year)){
      align(center+horizon,compact([© #year #author]))
      next()
    }
    front("ai-declaration",[GENERATIVE ARTIFICIAL INTELLIGENCE USE DISCLOSURE])
    front("abstract",[ABSTRACT])
    if named and present("dedication"){
      align(center+horizon,src("dedication"))
      next()
    }
    if named{front("acknowledgements",[ACKNOWLEDGMENTS])}
    context if query(heading.where(outlined:true)).len()>0{
      title([TABLE OF CONTENTS])
      v(size)
      compact-outline(heading.where(outlined:true),heading-list:true)
      next()
    }
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    front("abbreviations",[LIST OF ABBREVIATIONS],listed:true)
    front("symbols",[LIST OF SYMBOLS],listed:true)
    front("glossary",[GLOSSARY],listed:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:14pt)
    counter(page).update(1)
    next()
    set figure(gap:7pt)
    show figure:set block(above:leading+size,below:leading+size)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,compact(it)))
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    let fmt=if get("chapter_style",default:"arabic")=="roman"{"I"}else{"1"}
    let chapter-numbering=n=>[CHAPTER #numbering(fmt,n):]
    let by-chapter=get("figure_numbering",default:"chapter")=="chapter"
    let reset-objects()={
      if by-chapter{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    let main-title(h)={
      reset-objects()
      upper-heading(h,chapter-numbering,[Chapter])
    }
    set heading(numbering:none,supplement:[Section],outlined:true)
    let chapters(c)=for x in seq(c){
      if is-major(x){next();main-title(x)}else{x}
    }
    // The scoped body settings also apply when the manuscript begins without a heading.
    counter(heading).update(0)
    {
      set figure(numbering:if by-chapter{n=>numbering("1.1",calc.max(1,counter(heading).get().first()),n)}else{"1"})
      set math.equation(numbering:if by-chapter{n=>[(#numbering("1.1",calc.max(1,counter(heading).get().first()),n))]}else{"(1)"})
      if present("introduction"){
        if not seq(src("introduction")).any(is-major){main-title(heading(level:1)[INTRODUCTION])}
        chapters(src("introduction"))
        next()
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        next()
        if not seq(src("conclusion")).any(is-major){main-title(heading(level:1)[CONCLUSION])}
        chapters(src("conclusion"))
      }
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      let app=seq(src("appendix"))
      let n=app.filter(is-major).len()
      let app-title(h)={
        reset-objects()
        upper-heading(h,if n>1{v=>[APPENDIX #numbering("A",v):]}else{none},[Appendix])
        next()
      }
      set figure(numbering:if by-chapter{v=>numbering("A.1",calc.max(1,counter(heading).get().first()),v)}else{"1"})
      set math.equation(numbering:if by-chapter{v=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),v))]}else{"(1)"})
      if n==0{app-title(heading(level:1)[SUPPLEMENTARY MATERIAL])}
      for x in app{
        if is-major(x){next();app-title(x)}else{x}
      }
    }
    if present("endnotes"){next();title([ENDNOTES],listed:true,kind:[End matter]);src("endnotes")}
    if b{
      next()
      title([LIST OF REFERENCES],listed:true,kind:[End matter])
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
  }
}
