#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let filled(x)=x not in (none,"",[],[ ])
  let get(k,default:"")={let x=meta.at(k,default:default);if filled(x){x}else{default}}
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let program=get("program")
  let date=get("submission_date")
  let adviser=if meta.is_blind{""}else{get("advisor")}
  let committee=if meta.is_blind{()}else{get("committee").split("\n").filter(filled)}
  let main=("introduction","body","conclusion","appendix","notes","bibliography").any(has)
  let full=main or has("abstract") or has("acknowledgements")
  let chapter-style=get("section_numbers")=="numbered"
  let by-chapter=get("figure_numbers")=="chapter" and chapter-style
  let appendix-mode=state("tufts-appendix",false)
  let db=15.6pt
  let sg=1.8pt
  let title-gap=29.4pt
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let number(n)=if by-chapter{
    if appendix-mode.get(){[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}
    else{[#calc.max(1,counter(heading).get().first()).#n]}
  }else{str(n)}
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #number(counter(figure.where(kind:table)).get().first()) (continued)]))
  })
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
  let folio-format=state("tufts-folio","i")
  let folio()=context counter(page).display(folio-format.get())
  let top-no=get("folio",default:"top")=="top"
  let next()=pagebreak(weak:true)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt)
    align(center,{
      if full or filled(program) or filled(date){
        v(1fr)
        if filled(meta.title){meta.title;parbreak()}
        if filled(name){[A #if doctoral{[dissertation]}else{[thesis]} submitted by];parbreak();name;parbreak()}
        [in partial fulfillment of the requirements for the degree of]
        parbreak()
        degree
        if filled(program){parbreak();[in];parbreak();program}
        parbreak()
        [Tufts University]
        if filled(date){parbreak();date}
        if filled(get("copyright_year")) and filled(name){parbreak();[© #get("copyright_year"), #name]}
        if filled(adviser){parbreak();[Adviser: #adviser]}
        if committee.len()>0{parbreak();[Committee Members:];for a in committee{parbreak();a}}
        v(1fr)
      }else{
        if filled(meta.title){meta.title;parbreak()}
        if filled(name){name;parbreak()}
        [Tufts University]
      }
    })
  }
  if full{
    next()
    set page(numbering:"i",header:if top-no{align(right,folio())}else{none},footer:if top-no{none}else{align(center,folio())},header-ascent:6pt,footer-descent:6pt)
    next()
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:db)
    show heading:set block(above:0pt,below:db,sticky:true)
    show heading:set align(center)
    let front(c,outlined:true)=heading(level:1,numbering:none,outlined:outlined,bookmarked:true,c)
    if has("abstract"){front([Abstract]);slot("abstract");next()}
    if not meta.is_blind and has("acknowledgements"){front([Acknowledgments]);slot("acknowledgements");next()}
    let listing(c,sel,depth:none,outlined:true)={
      front(c,outlined:outlined)
      set par(first-line-indent:0pt,leading:db,spacing:db)
      show outline.entry:it=>block(width:100%,above:if it.element.func()==heading and it.level==1{title-gap}else{db},below:db,it)
      outline(title:none,target:sel,depth:depth,indent:18pt)
      next()
    }
    if main{listing([Table of Contents],heading.where(outlined:true),depth:5,outlined:false)}
    context if query(figure.where(kind:table,outlined:true)).len()>0{listing([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{listing([List of Figures],figure.where(kind:image,outlined:true))}
    if main{
      folio-format.update("1")
      set page(numbering:"1")
      counter(page).update(1)
      next()
      counter(heading).update(0)
      if filled(meta.title){block(width:100%,above:0pt,below:db,sticky:true,align(center,{set par(first-line-indent:0pt);strong(meta.title)}))}
      set heading(numbering:if chapter-style{"1.1"}else{none},supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:set block(above:title-gap,below:db,sticky:true)
      show heading.where(level:2):set align(left)
      show heading.where(level:3):set align(left)
      show heading.where(level:3):set text(style:"italic")
      show heading.where(level:4):set align(left)
      show heading.where(level:4):set text(style:"italic")
      show heading.where(level:5):set align(left)
      show heading.where(level:5):set text(style:"italic",weight:"regular")
      show figure.where(kind:table):set figure(numbering:number)
      show figure.where(kind:image):set figure(numbering:number)
      set math.equation(numbering:n=>[(#number(n))])
      set table(align:left+top)
      show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:db,below:db)
      show: oni-figures.with(layout:p=>{
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        if p.above{
          p.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
          v(4pt)
          p.body
        }else{
          p.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(left,p.captions))
        }
        if p.note!=none{block(width:100%,above:4pt,text(size:10pt,p.note))}
        p.footnotes
      })
      set footnote.entry(indent:0pt,gap:8pt,clearance:12pt,separator:line(length:1.5in,stroke:.5pt))
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in),above:db,below:db)
      show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
      let first=state("tufts-first-section",true)
      let start()=context {
        if not first.get() and chapter-style{next()}
        first.update(false)
        if by-chapter{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      }
      let content(c)=for x in seq(c){if major(x){start()};x}
      for (k,title) in (("introduction",[Introduction]),("body",[Body]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and k!="body"{start();heading(level:1,title)}
          if k=="body" and not has("introduction") and not seq(slot(k)).any(major) and by-chapter{counter(heading).update(1)}
          content(slot(k))
        }
      }
      if has("appendix"){
        next()
        appendix-mode.update(true)
        counter(heading).update(0)
        first.update(true)
        let count=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if count>1 and chapter-style{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:db,align(center,{
          if count>1{[Appendix #context numbering(it.numbering,..counter(heading).at(it.location()))];parbreak()}else{[Appendix];parbreak()}
          it.body
        }))
        if count==0{heading(level:1)[Supplementary material]}
        content(slot("appendix"))
      }
      if has("notes"){
        next()
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:db,align(center,it.body))
        heading(level:1,numbering:none)[Endnotes]
        set par(leading:sg,spacing:db,first-line-indent:0pt)
        slot("notes")
      }
      if has("bibliography"){
        next()
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:db,align(center,it.body))
        heading(level:1,numbering:none)[Bibliography]
        render-bib(slot("bibliography"),size:12pt,leading:sg,entry-spacing:db,hanging-indent:36pt)
      }
    }
  }
}
