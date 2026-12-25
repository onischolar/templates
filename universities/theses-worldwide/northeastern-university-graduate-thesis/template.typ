#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center)
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(x=>x.name)}else{()}
  let author=names.join(", ")
  let phd=get("degree_type",default:"doctoral")=="doctoral"
  let department=get("department")
  let program=get("program")
  let graduation=get("graduation")
  let bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","acknowledgements","dedication","preface","symbols","abbreviations","glossary","introduction","body","appendix").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let size=int(get("font_size",default:"12"))*1pt
  let leading=if get("spacing",default:"double")=="one-half"{0.75*size}else{1.3*size}
  let single=0.15*size
  let line=size+single
  let baseline=size+leading
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,compact({
      v(1in)
      if has(meta.title){upper(meta.title);v(3*line)}
      if phd{[A Dissertation Presented]}else{[A Thesis Presented]}
      if has(author){
        v(line)
        [By]
        v(line)
        author
      }
      if has(department){
        v(line)
        [to]
        v(line)
        [The Department of #department]
      }
      v(2*line)
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of]
      v(2*line)
      if phd{[Doctor of Philosophy]}else{[Master of Science]}
      if has(program){
        v(line)
        [in the field of]
        v(line)
        program
      }
      v(3*line)
      [Northeastern University]
      linebreak()
      [Boston, Massachusetts]
      if has(graduation){v(2*line);graduation}
    }))
  })
  show heading.where(numbering:none):set text(weight:"regular")
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    set text(size:size,weight:if it.numbering==none{"regular"}else{"bold"})
    align(if it.level==1{center}else{left},it)
  })
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let front-title(t,listed:true)={
    v(1in)
    show heading:it=>block(width:100%,above:0pt,below:4*line - size,sticky:true,{
      set text(size:size,weight:"regular")
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      align(center,it)
    })
    title(t,listed:listed)
  }
  let front(k,t,listed:false)=if present(k){
    front-title(t,listed:listed)
    src(k)
    next()
  }
  let list(t,sel)=context if query(sel).len()>0{
    front-title(t)
    outline(title:none,target:sel)
    next()
  }
  if substantial{
    set page(numbering:"i",number-align:right+top,header:auto,footer:none,header-ascent:36pt)
    counter(page).update(2)
    next()
    if present("abstract"){
      front-title([ABSTRACT],listed:false)
      set par(leading:single,spacing:leading,first-line-indent:0pt)
      src("abstract")
      next()
    }
    if named{
      front("acknowledgements",[ACKNOWLEDGMENTS])
      front("dedication",[DEDICATION])
    }
    front("preface",[PREFACE])
    front-title([TABLE OF CONTENTS],listed:false)
    outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
    next()
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    front("symbols",[LIST OF SYMBOLS],listed:true)
    front("abbreviations",[LIST OF ABBREVIATIONS],listed:true)
    front("glossary",[GLOSSARY],listed:true)
    set page(numbering:"1")
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    set figure(gap:7pt)
    show figure:set block(above:baseline,below:baseline)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,compact(it)))
    let chapters(c)=for x in seq(c){
      if major(x){next()}
      x
    }
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Chapter])
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if bib{
      next()
      front-title([REFERENCES])
      let manual=slots.at("bib_manual",default:none)
      let entries=slots.at("bib_entries",default:())
      if manual!=none{
        render-bib(manual,size:size,leading:leading,entry-spacing:leading,hanging-indent:36pt)
      }
      if entries.len()>0{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        for e in entries{
          let entry=oni-bib-default(mode:if e.label==none{"hanging"}else{"grid"},entries:(e,),leading:leading,entry-spacing:leading,hanging-indent:36pt)
          context block(breakable:measure(entry,width:6in).height>8.8in,above:leading,below:leading,entry)
        }
      }else if manual==none{
        render-bib(src("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:36pt)
      }
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      let multiple=seq(src("appendix")).filter(major).len()>1
      set heading(numbering:(..n)=>if n.pos().len()==1{
        if multiple{[APPENDIX #numbering("A",n.pos().first())]}else{[APPENDIX]}
      }else{
        if multiple{numbering("A.1",..n.pos())}else{numbering("1",..n.pos().slice(1))}
      },supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,{
        v(1in)
        align(center,it)
      })
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
  }
}
