#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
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
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctor{"dissertation"}else{"thesis"}
  let director=if doctor{"Dissertation Director"}else{"Thesis Advisor"}
  let degree=get("degree")
  let initials=get("degree_abbr",default:if degree=="Doctor of Philosophy"{"PhD"}else if degree=="Master of Public Health"{"MPH"}else{""})
  let undergrad=if named{get("undergrad_degree")}else{""}
  let graduate=if named{get("masters_degree")}else{""}
  let year=get("year")
  let date=if named{get("defense_date")}else{""}
  let advisor=if named{get("advisor")}else{""}
  let members=if named{get("members").split(regex(";\\s*")).filter(has)}else{()}
  let leading=if get("spacing",default:"double")=="one-half"{8.7pt}else{15.6pt}
  let single=1.8pt
  let heading-gap=if get("spacing",default:"double")=="one-half"{18pt}else{24pt}
  let chapter-fig=get("figure_numbering",default:"continuous")=="chapter"
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let any-content=("abstract","preface","acknowledgements","dedication","abbreviations","symbols","glossary","introduction","body","conclusion","appendix","endnotes").any(present) or bib
  let jump()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:true)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let bookmark(label,form)={
    show heading:set text(size:12pt,weight:"regular")
    show heading:it=>form
    heading(level:1,numbering:none,outlined:false,bookmarked:true,label)
  }
  let folio(f)=context align(center,counter(page).display(f))
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,footer:none,align(center,compact({
    if has(meta.title){bookmark([Title Page],text(weight:"bold",meta.title))}
    if has(author){
      v(96pt)
      [by]
      v(12pt)
      text(weight:"bold",author)
    }
    if has(undergrad){v(12pt);undergrad}
    if has(graduate){v(12pt);graduate}
    v(96pt)
    [Submitted to the Graduate Faculty of the]
    v(12pt)
    [School of Public Health in partial fulfillment]
    v(12pt)
    [of the requirements for the degree of]
    if has(degree){v(12pt);degree}
    v(96pt)
    [University of Pittsburgh]
    if has(year){v(12pt);year}
  })))
  show heading:set text(size:12pt,weight:"bold")
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else if it.level==2{leading+2*heading-gap}else{leading},below:if it.level==1{leading+2*heading-gap}else if it.level<=3{leading+heading-gap}else{leading},sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    set text(weight:"bold")
    align(if it.level<=2{center}else{left},it)
  })
  let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,x)
  let list-contents(sel)={
    set par(leading:leading,spacing:leading,first-line-indent:0pt)
    set text(weight:"bold")
    show outline.entry:set block(above:leading)
    outline(title:none,target:sel,depth:5,indent:24pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x)
    list-contents(sel)
    jump()
  }
  let front(k,x,listed:true)=if present(k){title(x,listed:listed);src(k);jump()}
  if any-content{
    set page(numbering:"i",footer:folio("i"),footer-descent:8pt)
    counter(page).update(2)
    jump()
    if named and (has(author) or has(date) or members.len()>0 or has(advisor)){
      align(center,{
        set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
        bookmark([Committee Membership Page],[UNIVERSITY OF PITTSBURGH])
        parbreak()
        [SCHOOL OF PUBLIC HEALTH]
        v(if members.len()>4{66pt}else{110.4pt})
        [This #kind was presented]
        parbreak()
        [by]
        if has(author){v(13.8pt);text(weight:"bold",author)}
        if has(date){
          v(13.8pt)
          [It was defended on]
          parbreak()
          date
        }
        if members.len()>0{
          parbreak()
          [and approved by]
          for m in members{parbreak();m}
        }
        if has(advisor){parbreak();[#director: #advisor]}
      })
      jump()
    }
    if named and (has(author) or has(year)){
      align(center+horizon,{
        set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
        bookmark([Copyright Page],[Copyright © by #author])
        if has(year){parbreak();year}
      })
      jump()
    }
    if present("abstract"){
      set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true),justify:true)
      align(center,{
        set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
        if has(meta.title){bookmark([Abstract],compact(text(weight:"bold",meta.title)))}else{title([Abstract])}
        if has(author) or has(initials){
          parbreak()
          if has(author) and has(initials){[#author, #initials]}else{[#author #initials]}
        }
        parbreak()
        if has(year){[University of Pittsburgh, #year]}else{[University of Pittsburgh]}
      })
      v(41.4pt)
      src("abstract")
      jump()
    }
    if ("abstract","introduction","body","conclusion","appendix","preface").any(present) or bib{
      title([Table of Contents])
      list-contents(heading.where(outlined:true))
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    if named and (present("preface") or present("acknowledgements")){
      title([Preface],listed:true)
      if present("preface"){src("preface")}
      if present("acknowledgements"){src("acknowledgements")}
      jump()
    }
    if named{front("dedication",[Dedication])}
    set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
    counter(page).update(1)
    jump()
    set table(align:left+top,stroke:.5pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    set figure(gap:12pt)
    set figure.caption(separator:[ ])
    show figure:set block(above:leading,below:leading)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,compact(text(size:10pt,weight:"bold",it))))
    show quote.where(block:true):it=>pad(left:36pt,compact(it))
    show footnote.entry:it=>compact(it)
    let chapters(c)=for x in seq(c){if major(x){jump()};x}
    set heading(numbering:(..n)=>if n.pos().len()==1{[#n.pos().first().0]}else{numbering("1.1",..n.pos())},supplement:[Section])
    show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
    set math.equation(numbering:if chapter-fig{n=>[(#calc.max(1,counter(heading).get().first()).#n)]}else{"(1)"})
    show heading.where(level:1):it=>{
      if it.numbering!=none{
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
      jump()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      jump()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("endnotes"){jump();title([Endnotes],listed:true);src("endnotes")}
    if present("appendix"){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)]}else{"(1)"})
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if bib{
      jump()
      title([Bibliography],listed:true)
      render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
  }
}
