#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,text(size:12pt,[Table #counter(figure.where(kind:table)).display() (cont.)])))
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
  let prior=if named{get("prior_degree")}else{""}
  let author-line=(author,prior).filter(has).join(", ")
  let advisor=if named{get("advisor")}else{""}
  let date=if named{get("date")}else{""}
  let dtype=get("degree_type",default:"doctoral")
  let project=dtype=="project"
  let word=if project{"Doctoral Project"}else if dtype=="masters"{"Thesis"}else{"Dissertation"}
  let degree=get("degree",default:if project{"Doctor of Nursing Practice"}else if dtype=="masters"{"Master of Arts"}else{"Doctor of Philosophy"})
  let school=get("school",default:if project{"Berkley School of Nursing"}else{""})
  let program=get("program")
  let copyright=named and get("copyright")=="on" and has(author) and has(get("copyright_year"))
  let bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","acknowledgements","dedication","abbreviations","introduction","body","conclusion","endnotes","appendix","addenda").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let single=13.8pt
  let leading=15.6pt
  let line=27.6pt
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,compact({
      if has(meta.title){
        upper(meta.title)
        v(6*single)
      }
      if has(get("volume")){get("volume");linebreak()}
      [A #word]
      linebreak()
      if has(school){
        [submitted to the Faculty of the]
        linebreak()
        school
        linebreak()
        [of Georgetown University]
      }else{
        [submitted to the Faculty of Georgetown University]
      }
      linebreak()
      [in partial fulfillment of the requirements for the]
      linebreak()
      [degree of]
      linebreak()
      degree
      if has(program){
        linebreak()
        if program.starts-with("in "){program}else{[in #program]}
      }
      if has(author-line){
        v(4*single)
        [By]
        v(4*single)
        author-line
      }
      v(9*single)
      [Washington, D.C.]
      if has(date){linebreak();date}
    }))
  })
  show heading:it=>block(width:100%,above:leading,below:if it.level==1{2*single}else{leading},sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(size:12pt,weight:"bold")
    align(if it.level==1{center}else{left},if it.level==1{upper(it)}else{it})
  })
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let prelim(k,t,listed:false)=if present(k){title(t,listed:listed);src(k);next()}
  let list(t,sel)=context if query(sel).len()>0{
    title(t,listed:false)
    outline(title:none,target:sel)
    next()
  }
  if substantial or copyright{
    set page(margin:(left:1in,right:1in,top:1in,bottom:1in+34pt),numbering:"i",number-align:center+bottom,footer:auto,footer-descent:6pt)
    counter(page).update(2)
    next()
    if copyright{
      v(3*single)
      align(center,compact([Copyright #get("copyright_year") by #author \
      All Rights Reserved]))
      next()
    }
    if present("abstract"){
      align(center,compact({
        upper(meta.title)
        if has(author-line){v(single);author-line}
        if has(advisor){v(single);[Thesis Advisor: #advisor]}
        v(single)
        [ABSTRACT]
      }))
      src("abstract")
      next()
    }
    if named{
      prelim("acknowledgements",[Acknowledgements])
      prelim("dedication",[Dedication])
    }
    if substantial{
      title([Table of Contents],listed:false)
      set outline(indent:15pt)
      outline(title:none,target:heading.where(outlined:true),depth:5)
      next()
      list([List of Figures],figure.where(kind:image,outlined:true))
      list([List of Tables],figure.where(kind:table,outlined:true))
      prelim("abbreviations",[List of Abbreviations])
      set page(numbering:"1")
      counter(page).update(1)
      next()
      set table(align:left+top)
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):it=>compact(it)
      show footnote.entry:it=>compact(text(size:10pt,it))
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(center,compact(strong(it))))
      show: oni-figures.with(layout:p=>{
        set par(leading:1.8pt,spacing:0pt,first-line-indent:0pt)
        if p.above{
          p.words
          block(above:0pt,below:0pt,sticky:true,p.captions)
          v(7pt)
          block(above:0pt,below:0pt,p.body)
        }else{
          block(above:0pt,below:0pt,p.body)
          v(7pt)
          block(above:0pt,below:0pt,p.captions)
        }
        if p.note!=none{block(above:4pt,width:100%,align(center,compact(p.note)))}
        p.footnotes
      })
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
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
      if present("body"){chapters(src("body"))}
      if present("conclusion"){next();prelim("conclusion",[Conclusion],listed:true)}
      if present("endnotes"){next();prelim("endnotes",[Endnotes],listed:true)}
      if present("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()):]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
      if bib{
        next()
        title(get("bib_title",default:"Bibliography"))
        render-bib(src("bibliography"),size:12pt,leading:1.8pt,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("addenda"){next();prelim("addenda",[Addenda],listed:true)}
    }
  }
}
