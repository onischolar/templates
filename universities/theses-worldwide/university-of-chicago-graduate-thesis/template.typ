#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p>0{
    block(width:100%,above:0pt,below:0pt,inset:(bottom:4pt),align(left,text(size:10pt,[Table #counter(figure.where(kind:table)).display() (Continued)])))
  })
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
  let division=get("division")
  let program=get("program")
  let graduation=get("graduation")
  let copyright=named and get("copyright")=="on" and has(author) and has(get("copyright_year"))
  let bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","dedication","epigraph","illustrations","maps","abbreviations","acknowledgements","preface","introduction","body","appendix","supplementary-files").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let leading=15.6pt
  let line=27.6pt
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let margins=1in
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  let hidden(c)=page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,c)
  hidden(align(center,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    [THE UNIVERSITY OF CHICAGO]
    if has(meta.title){
      v(2*line)
      upper(meta.title)
    }
    v(2*line)
    [A DISSERTATION SUBMITTED TO]
    linebreak()
    if has(division){[THE FACULTY OF #upper(division)];linebreak()}
    [IN CANDIDACY FOR THE DEGREE OF]
    linebreak()
    [DOCTOR OF PHILOSOPHY]
    if has(program){v(2*line);upper(program)}
    if has(author){
      v(2*line)
      [BY]
      linebreak()
      upper(author)
    }
    v(2*line)
    [CHICAGO, ILLINOIS]
    if has(graduation){linebreak();upper(graduation)}
  }))
  if copyright{
    hidden([© #get("copyright_year") by #author
      #if has(get("license")){linebreak();get("license")}
    ])
  }
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set text(size:12pt,weight:"bold")
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let prelim(k,t)=if present(k){title(t);src(k);next()}
  if present("abstract"){
    hidden({
      title([Abstract],listed:false)
      src("abstract")
    })
  }
  if named and present("dedication"){hidden(align(center,src("dedication")))}
  if present("epigraph"){hidden(src("epigraph"))}
  let list(t,sel)=context if query(sel).len()>0{
    title(t)
    compact(outline(title:none,target:sel))
    next()
  }
  if substantial{
    set page(numbering:"i",number-align:center+bottom,footer:auto,footer-descent:12pt)
    next()
    title([Table of Contents],listed:false)
    compact({
      show outline.entry:set block(above:2pt,below:2pt)
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
    })
    next()
    list([List of Figures],figure.where(kind:image,outlined:true))
    list([List of Tables],figure.where(kind:table,outlined:true))
    prelim("illustrations",[List of Illustrations])
    prelim("maps",[List of Maps])
    prelim("abbreviations",[List of Abbreviations])
    if named{prelim("acknowledgements",[Acknowledgments])}
    prelim("preface",[Preface])
    set page(numbering:"1")
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(text(size:10pt,it))
    set figure(gap:7pt)
    show figure:set block(above:line,below:line)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(it)))
    let chapters(c)=for x in seq(c){
      if major(x){next()}
      x
    }
    if present("introduction"){
      set heading(numbering:none)
      if not seq(src("introduction")).any(major){title([Introduction])}
      src("introduction")
      next()
    }
    if present("body"){
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
      chapters(src("body"))
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      let multiple=seq(src("appendix")).filter(major).len()>1
      set heading(numbering:(..n)=>if n.pos().len()==1{
        if multiple{[Appendix #numbering("A",n.pos().first()):]}else{[Appendix:]}
      }else{
        if multiple{numbering("A.1",..n.pos())}else{numbering("1",..n.pos().slice(1))}
      },supplement:[Appendix])
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if bib{
      next()
      title(get("bib_title",default:"Bibliography"))
      render-bib(src("bibliography"),size:12pt,leading:1.8pt,entry-spacing:leading,hanging-indent:36pt)
    }
    prelim("supplementary-files",[Supplementary Files])
  }
}
