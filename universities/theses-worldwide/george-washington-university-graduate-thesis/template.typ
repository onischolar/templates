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
  let names=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let author=names.join(", ")
  let named=not meta.is_blind
  let phd=get("degree_type",default:"doctoral")=="doctoral"
  let word=if phd{"Dissertation"}else{"Thesis"}
  let degree=get("degree",default:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let college=get("college")
  let advisor=if named{get("advisor")}else{""}
  let advisor-title=if named{get("advisor_title")}else{""}
  let date=if named{get("conferral_date")}else{""}
  let prior=if named{get("prior_degrees")}else{""}
  let committee=if named{get("committee")}else{""}
  let defense=if named{get("defense_date")}else{""}
  let bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("dedication","acknowledgements","disclaimer","abstract","abbreviations","symbols","glossary","preface","thesis-statement","introduction","body","appendix").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let line=13.8pt
  let leading=15.6pt
  let baseline=27.6pt
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let rows(s)=for t in s.split("\n").filter(x=>x!=""){
    t
    linebreak()
  }
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  let margins=(left:1.25in,right:1.25in,top:1in,bottom:1in)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,compact({
      v(1in)
      if has(meta.title){meta.title}
      if has(author){v(3*line);[by #author]}
      if has(prior){v(3*line);rows(prior)}
      v(2*line)
      [A #word submitted to]
      v(3*line)
      [The Faculty of]
      linebreak()
      if has(college){college;linebreak();[of The George Washington University]}else{[The George Washington University]}
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of #degree]
      if has(date){v(3*line);date}
      if has(advisor) or has(advisor-title){
        v(3*line)
        [#word directed by]
        v(line)
        if has(advisor){advisor}
        if has(advisor-title){linebreak();advisor-title}
      }
    }))
  })
  show heading:it=>block(width:100%,above:leading,below:if it.level==1{2*line}else{leading},sticky:true,{
    set text(size:12pt,weight:"bold")
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let prelim(k,t)=if present(k){title(t);src(k);next()}
  let list(t,sel)=context if query(sel).len()>0{
    title(t)
    compact({
      show outline.entry:set block(above:line,below:line)
      outline(title:none,target:sel)
    })
    next()
  }
  if substantial or (phd and named and has(committee)) or (named and get("copyright")=="on"){
    set page(numbering:"i",number-align:center+bottom,footer:auto,footer-descent:6pt)
    counter(page).update(2)
    next()
    if phd and named and has(author) and (has(committee) or has(defense)){
      if has(college) and has(defense){
        set par(first-line-indent:0pt)
        [#if college.starts-with("The "){college}else{[The #college]} of The George Washington University certifies that #author has passed the Final Examination for the degree of #degree as of #defense. This is the final and approved form of the dissertation.]
      }
      v(3*line)
      align(center,compact(meta.title))
      v(3*line)
      align(center,author)
      if has(committee){
        v(3*line)
        block([Dissertation Research Committee:])
        v(line)
        block(inset:(left:36pt),compact({
          for (i,t) in committee.split("\n").filter(x=>x!="").enumerate(){
            if i>0{v(line)}
            t
          }
        }))
      }
      next()
    }
    if named and get("copyright")=="on"{
      v(1fr)
      align(center,compact([© Copyright #get("copyright_year") by #author \
      All rights reserved]))
      v(1fr)
      next()
    }
    if named{
      prelim("dedication",[Dedication])
      if present("acknowledgements"){
        title([Acknowledgments])
        set par(first-line-indent:(amount:36pt,all:true))
        src("acknowledgements")
        next()
      }
    }
    prelim("disclaimer",[Disclaimer])
    if present("abstract"){
      title([Abstract of #word])
      align(center,compact(meta.title))
      v(line)
      src("abstract")
      next()
    }
    if substantial{
      title([Table of Contents],listed:false)
      compact({
        show outline.entry:set block(above:line,below:line)
        outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
      })
      next()
      list([List of Figures],figure.where(kind:image,outlined:true))
      list([List of Tables],figure.where(kind:table,outlined:true))
      list([List of Equations],math.equation.where(block:true,numbering:"(1)"))
      prelim("abbreviations",[List of Abbreviations])
      prelim("symbols",[List of Symbols / Nomenclature])
      prelim("glossary",[Glossary of Terms])
      prelim("preface",[Preface])
      set page(numbering:"1")
      counter(page).update(1)
      next()
      set table(align:left+top)
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):it=>compact(it)
      show footnote.entry:it=>compact(text(size:10pt,it))
      set figure(gap:7pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(text(size:10pt,it))))
      let chapters(c)=for x in seq(c){
        if major(x){next()}
        x
      }
      prelim("thesis-statement",[Thesis Statement])
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
        src("introduction")
        next()
      }
      if present("body"){chapters(src("body"))}
      if bib{
        next()
        title(get("bib_title",default:"References"))
        render-bib(src("bibliography"),size:12pt,leading:1.8pt,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
