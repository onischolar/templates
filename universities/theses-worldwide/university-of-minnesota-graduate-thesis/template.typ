#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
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
  let degree=get("degree",default:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let advisor=if named{get("advisor")}else{""}
  let coadvisor=if named{get("coadvisor")}else{""}
  let year=get("year")
  let size=int(get("size",default:"12"))*1pt
  let font=if get("font")=="arial"{("Arial",)+latin-sans}else if get("font")=="helvetica"{("Helvetica",)+latin-sans}else if get("font")=="courier"{("Courier",)+mono-stack}else{latin-serif}
  let leading=if get("spacing",default:"double")=="one-half"{0.75*size}else{1.3*size}
  let single=0.15*size
  let baseline=size+leading
  let left-margin=if get("print_margin",default:"standard")=="binding"{1.5in}else{1in}
  let margins=(left:left-margin,right:1in,top:1in,bottom:1in)
  let position=get("folio",default:"bottom-center")
  let upper-folio=position.starts-with("top")
  let folio-align=(if upper-folio{top}else{bottom})+(if position.ends-with("right"){right}else{center})
  let copyright=named and get("copyright",default:"off")=="on"
  let bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("acknowledgements","dedication","abstract","abbreviations","glossary","introduction","body","appendix").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
      v(0.3in)
      meta.title
      v(1fr)
      if phd{[A Dissertation]}else{[A Thesis]}
      linebreak()
      compact([SUBMITTED TO THE FACULTY OF THE UNIVERSITY \
      OF MINNESOTA \
      BY])
      if has(author){v(1fr);author}
      v(1fr)
      compact([IN PARTIAL FULFILLMENT OF THE REQUIREMENTS \
      FOR THE DEGREE OF \
      #upper(degree)])
      if has(advisor) or has(coadvisor){
        v(1fr)
        (advisor,coadvisor).filter(has).join(", ")
      }
      if has(year){v(1fr);year}
      v(0.8in)
    })
  })
  if copyright{
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      v(1fr)
      align(center,{
        [© #year #author]
        if has(get("license")){linebreak();get("license")}
      })
      v(1fr)
    })
  }
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set text(size:size,weight:"bold")
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let prelim(k,t,listed:false)=if present(k){title(t,listed:listed);src(k);next()}
  let list(t,sel)=context if query(sel).len()>0{
    title(t)
    outline(title:none,target:sel)
    next()
  }
  if substantial{
    let folio-margins=if upper-folio{(left:left-margin,right:1in,top:1in+size+22pt,bottom:1in)}else{(left:left-margin,right:1in,top:1in,bottom:1in+size+22pt)}
    set page(margin:folio-margins,numbering:"i",number-align:folio-align,header:if upper-folio{auto}else{none},footer:if upper-folio{none}else{auto},header-ascent:12pt,footer-descent:12pt)
    counter(page).update(1)
    next()
    if named{
      prelim("acknowledgements",[Acknowledgments])
      prelim("dedication",[Dedication])
    }
    prelim("abstract",[Abstract])
    title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
    next()
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    prelim("abbreviations",[List of Abbreviations],listed:true)
    prelim("glossary",[Glossary],listed:true)
    if present("introduction") or present("body") or bib or present("appendix"){
      set page(numbering:"1")
      counter(page).update(1)
      next()
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):it=>compact(it)
      show footnote.entry:it=>compact(text(size:calc.max(9pt,size - 2pt),it))
      set figure(gap:7pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(it)))
      let chapters(c)={
        for x in seq(c){
          if major(x){next()}
          x
        }
      }
      if present("introduction"){
        set heading(numbering:none)
        if not seq(src("introduction")).any(major){title([Introduction])}
        src("introduction")
        next()
      }
      if present("body"){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        chapters(src("body"))
      }
      if bib{
        next()
        title([Bibliography])
        render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
