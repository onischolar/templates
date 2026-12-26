#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract-en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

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
  let doctor=get("degree_type",default:"doctoral")!="masters"
  let dual=get("degree_type")=="dual"
  let program=get("program")
  let degree=get("degree")
  let dual-program=get("dual_program")
  let year=get("year")
  let lang=get("lang",default:"en-US").split("-").first()
  let tr=get("english_title")
  let local=if lang=="es"{("RESUMEN","RESUMEN PÚBLICO","AGRADECIMIENTOS","PREFACIO","ÍNDICE","LISTA DE TABLAS","LISTA DE FIGURAS","LISTA DE SÍMBOLOS","LISTA DE ABREVIATURAS","CAPÍTULO","APÉNDICE","INTRODUCCIÓN","CONCLUSIÓN","BIBLIOGRAFÍA")}else{("ABSTRACT","PUBLIC ABSTRACT","ACKNOWLEDGEMENTS","PREFACE","TABLE OF CONTENTS","LIST OF TABLES","LIST OF FIGURES","LIST OF SYMBOLS","LIST OF ABBREVIATIONS","CHAPTER","APPENDIX","INTRODUCTION","CONCLUSION","BIBLIOGRAPHY")}
  let (ab,pub,ack,pre,toc,lot,lof,sym,abbr,chapter,app,intro,concl,bibtitle)=local
  let table-word=if lang=="es"{"Tabla"}else{"Table"}
  let continuation=if lang=="es"{"continuación"}else{"continued"}
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[#table-word #counter(figure.where(kind:table)).display() (#continuation)]))
  })
  let numbered=get("chapter_format",default:"chapters")=="chapters"
  let size=int(get("font_size",default:"12"))*1pt
  let margin=float(get("margin",default:"1"))*1in
  let line=if get("spacing",default:"double")=="one-half"{1.725*size}else{2.3*size}
  let leading=line - size
  let single=.15*size
  let font=if get("font_family",default:"serif")=="sans"{latin-sans}else{latin-serif}
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("public-abstract","abstract","abstract-en","dedication","acknowledgements","preface","symbols","abbreviations","glossary","introduction","body","conclusion","appendix").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(paper:"us-letter",margin:margin,numbering:none,footer:none,header:none)
  let cover(t,program,degree,english:false)=page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none,{
    set text(lang:if english{"en"}else{lang})
    align(center,compact({
      v(2in - margin - 4pt)
      if has(t){upper(t)}
      v(.78fr)
      if has(author){if lang=="es" and not english{[Por]}else{[By]};v(25pt);author}
      v(1.5fr)
      if lang=="es" and not english{
        [UNA TESIS]
        v(27pt)
        [Presentada a]
        linebreak()
        [Michigan State University]
        linebreak()
        [en cumplimiento parcial de los requisitos]
        linebreak()
        [para el grado de]
      }else{
        if doctor{[A DISSERTATION]}else{[A THESIS]}
        v(27pt)
        [Submitted to]
        linebreak()
        [Michigan State University]
        linebreak()
        [in partial fulfillment of the requirements]
        linebreak()
        [for the degree of]
      }
      if has(program) or has(degree){
        v(line - size)
        if has(program) and has(degree){[#program — #degree]}else if has(program){program}else{degree}
      }
      if dual and has(dual-program){linebreak();[#dual-program — Dual Major]}
      if has(year){v(line - size);year}
      v(2in - margin - 5pt)
    }))
  })
  cover(meta.title,program,degree)
  if has(tr){cover(tr,get("english_program",default:program),get("english_degree",default:degree),english:true)}
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set text(size:size,weight:"bold")
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(if it.level==1{center}else{left},if it.level==1{upper(it)}else{it})
  })
  let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:false)=if present(k){title(x,listed:listed);src(k);next()}
  let compact-outline(sel,depth:6)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry.where(level:1):set block(above:leading)
    show outline.entry.where(level:1):it=>if it.element.func()==heading and (it.element.numbering!=none or (not numbered and it.element.body not in ([#lot],[#lof],[#sym],[#abbr],[GLOSSARY]))){upper(it)}else{it}
    outline(title:none,target:sel,depth:depth,indent:18pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    compact-outline(sel)
    next()
  }
  if content{
    front("public-abstract",pub)
    counter(page).update(2)
    next()
    front("abstract",ab)
    if present("abstract-en"){
      context {
        let page-value=counter(page).get().first()
        title([ABSTRACT])
        src("abstract-en")
        next()
        counter(page).update(page-value)
      }
    }
    if named and get("copyright",default:"no")=="yes" and (has(author) or has(year)){
      align(center+horizon,block(width:45%,align(left,compact({
        if has(author){[Copyright by];linebreak();upper(author)}
        if has(year){linebreak();year}
      }))))
      next()
    }
    set page(numbering:"i",footer:folio("i"),footer-descent:margin - .7in)
    next()
    if named and present("dedication"){align(center+horizon,compact(src("dedication")));next()}
    if named{front("acknowledgements",ack)}
    front("preface",pre)
    if ("introduction","body","conclusion","appendix").any(present) or b{
      title(toc)
      compact-outline(heading.where(outlined:true),depth:if get("toc_depth",default:"basic")=="basic"{1}else{2})
      next()
    }
    if get("figure_lists",default:"no")=="yes"{
      list(lot,figure.where(kind:table,outlined:true))
      list(lof,figure.where(kind:image,outlined:true))
    }
    front("symbols",sym,listed:true)
    front("abbreviations",abbr,listed:true)
    front("glossary",[GLOSSARY],listed:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:margin - .7in)
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    set heading(numbering:if numbered{(..n)=>if n.pos().len()==1{[#chapter #n.pos().first():]}else{numbering("1.1",..n.pos())}}else{none},supplement:if lang=="es"{[Capítulo]}else{[Chapter]})
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1,intro)}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1,concl)}
      src("conclusion")
    }
    if b{
      next()
      title(if get("bib_title",default:"BIBLIOGRAPHY")=="BIBLIOGRAPHY"{bibtitle}else{get("bib_title")},listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[#app #numbering("A",n.pos().first()):]}else{numbering("A.1",..n.pos())},supplement:if lang=="es"{[Apéndice]}else{[Appendix]})
      if not seq(src("appendix")).any(major){heading(level:1)[SUPPLEMENTARY MATERIAL]}
      chapters(src("appendix"))
    }
  }
}
