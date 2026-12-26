#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let filled(x)=x not in (none,"",[],[ ],())
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let phd=get("degree_type",d:"doctoral")=="doctoral"
  let degree=if filled(get("degree")){get("degree")}else if phd{"Doctor of Philosophy"}else{"Master of Science"}
  let face=if get("font")=="georgia"{("Georgia",)+latin-serif}
    else if get("font")=="baskerville"{("Baskerville",)+latin-serif}
    else if get("font")=="garamond"{("Garamond",)+latin-serif}
    else if get("font")=="palatino"{("Palatino",)+latin-serif}
    else if get("font")=="verdana"{("Verdana",)+latin-sans}
    else{latin-serif}
  let main=("introduction","body","conclusion","appendix","bibliography","vita").any(has)
  let full=main or ("acknowledgements","dedication","epigraph","preface","abstract","glossary","abbreviations").any(has)
  let no-toc=not phd and get("short_thesis")==true
  let lg=15.6pt
  let sg=1.8pt
  let folio-state=state("loyola-folio","i")
  let show-folio=state("loyola-visible",true)
  let folio()=context if show-folio.get(){counter(page).display(folio-state.get())}
  let turn()=pagebreak(weak:true)
  let nodes(c)=c.at("children",default:(c,))
  let major(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let chapter-number(n)=if get("chapter_numbers")=="roman"{numbering("I",n)}else{str(n)}
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  set document(title:meta.title,author:people)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:face,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lg,spacing:lg,first-line-indent:(amount:36pt,all:true),justify:false)
  {
    set par(first-line-indent:0pt,leading:lg,spacing:lg)
    align(center,{
      if full or filled(get("program")) or filled(get("submission_date")){
        v(1fr)
        [LOYOLA UNIVERSITY CHICAGO]
        v(27.6pt)
        if filled(meta.title){upper(meta.title);parbreak()}
        v(55.2pt)
        if phd{[A DISSERTATION SUBMITTED TO]}else{[A THESIS SUBMITTED TO]}
        parbreak()
        [THE FACULTY OF THE GRADUATE SCHOOL]
        parbreak()
        [IN CANDIDACY FOR THE DEGREE OF]
        parbreak()
        upper(degree)
        v(41.4pt)
        if filled(get("program")){[PROGRAM IN #upper(get("program"))]}
        v(41.4pt)
        [BY]
        if filled(author){parbreak();upper(author)}
        parbreak()
        [CHICAGO, IL]
        if filled(get("submission_date")){parbreak();upper(get("submission_date"))}
        v(1fr)
      }else{if filled(meta.title){upper(meta.title)}}
    })
  }
  if full{
    turn()
    {
      set par(first-line-indent:0pt)
      align(center,{
        v(1fr)
        if not meta.is_blind and filled(author){
          let yr=if filled(get("copyright_year")){get("copyright_year")}else{get("submission_date").split(" ").last()}
          [Copyright by #author#if filled(yr){[, #yr]}]
          parbreak()
          [All rights reserved.]
        }
        v(1fr)
      })
    }
    turn()
    set page(margin:(left:1in,right:1in,top:1in,bottom:93.6pt),numbering:"i",header:none,footer:align(center,folio()),footer-descent:9.6pt)
    turn()
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lg,spacing:lg)
    show heading:set block(sticky:true,above:lg,below:lg)
    show heading.where(level:1):set align(center)
    let front(title,listed:true,deep:true)={
      if deep{v(72pt)}
      heading(level:1,numbering:none,outlined:listed,bookmarked:true,title)
    }
    if not meta.is_blind and has("acknowledgements"){front([ACKNOWLEDGMENTS]);slot("acknowledgements");turn()}
    for k in ("dedication","epigraph"){
      if not meta.is_blind and has(k){
        show-folio.update(false)
        {
          set par(first-line-indent:0pt)
          align(center,{v(21.6pt);v(1fr);slot(k);v(1fr)})
        }
        turn()
        show-folio.update(true)
      }
    }
    if has("preface"){front([PREFACE]);slot("preface");turn()}
    let toc-entry(it)={
      let e=it.element
      let main-entry=it.level==1
      let prefix=if e.numbering==none{[]}else{[#it.prefix(): ]}
      let c=if main-entry{upper(prefix+it.body())}else{[#it.prefix() #it.body()]}
      let ind=18pt*(it.level - 1)
      block(width:100%,above:if main-entry{lg}else{sg},below:sg,{
        set par(leading:sg,spacing:sg,first-line-indent:0pt,hanging-indent:18pt)
        link(e.location(),grid(columns:(1fr,32pt),column-gutter:6pt,align:(left+top,right+bottom),pad(left:ind,c),it.page()))
      })
    }
    if main and not no-toc{
      front([TABLE OF CONTENTS],listed:false,deep:false)
      {
        set par(leading:sg,spacing:sg,first-line-indent:0pt)
        show outline.entry:it=>toc-entry(it)
        outline(title:none,target:heading.where(outlined:true),depth:5,indent:0pt)
      }
      turn()
    }
    let listing(title,selector)={
      front(title)
      {
        set par(leading:sg,spacing:sg,first-line-indent:0pt)
        show outline.entry:it=>block(width:100%,above:lg,below:sg,link(it.element.location(),grid(columns:(1fr,32pt),align:(left+top,right+bottom),column-gutter:6pt,[#it.prefix(). #it.body()],it.page())))
        outline(title:none,target:selector,indent:0pt)
      }
      turn()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{listing([LIST OF TABLES],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{listing([LIST OF FIGURES],figure.where(kind:image,outlined:true))}
    if has("abbreviations"){front([LIST OF ABBREVIATIONS]);slot("abbreviations");turn()}
    if has("glossary"){front([GLOSSARY]);slot("glossary");turn()}
    if has("abstract"){front([ABSTRACT]);slot("abstract");turn()}
    if main{
      folio-state.update("1")
      set page(margin:(left:1in,right:1in,top:86.4pt,bottom:1in),numbering:"1",header:align(right,folio()),header-ascent:4.4pt,footer:none)
      counter(page).update(1)
      turn()
      counter(heading).update(0)
      set heading(numbering:(..n)=>{
        let a=n.pos()
        if a.len()==1{[CHAPTER #chapter-number(a.first())]}else{numbering("1.1",..a)}
      },supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lg,sticky:true,align(center,{
        if it.numbering!=none{context numbering(it.numbering,..counter(heading).at(it.location()));parbreak()}
        upper(it.body)
      }))
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set text(weight:"bold")
      show heading.where(level:3):set align(left)
      show heading.where(level:3):set text(style:"italic")
      show heading.where(level:4):set align(left)
      show heading.where(level:4):set text(style:"italic")
      show heading.where(level:5):set align(left)
      set figure(numbering:"1",gap:6pt)
      set math.equation(numbering:"(1)")
      set table(align:left+top)
      show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      set figure.caption(separator:[. ])
      show figure:set block(above:lg,below:lg)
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
        if p.note!=none{block(width:100%,above:4pt,p.note)}
        p.footnotes
      })
      set footnote(numbering:"1")
      set footnote.entry(indent:0pt,clearance:12pt,gap:13.8pt)
      show footnote.entry:set text(size:11pt)
      show footnote.entry:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in),above:lg,below:lg)
      let started=state("loyola-main",false)
      let chapter()=context{
        if started.get(){turn()}
        counter(footnote).update(0)
        started.update(true)
        v(57.6pt)
      }
      let content(c)=for x in nodes(c){
        if major(x){chapter()}
        x
      }
      for (k,title) in (("introduction",[Introduction]),("body",[Body]),("conclusion",[Conclusion])){
        if has(k){
          if not nodes(slot(k)).any(major){
            if k!="body"{chapter();heading(level:1,title)}
            else if not has("introduction"){chapter();if not no-toc{heading(level:1,meta.title)}}
          }
          content(slot(k))
        }
      }
      turn()
      set page(margin:(left:1in,right:1in,top:1in,bottom:93.6pt),header:none,footer:align(center,folio()),footer-descent:9.6pt)
      turn()
      if has("appendix"){
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let a=n.pos()
          if a.len()==1{[APPENDIX #numbering("A",a.first())]}else{numbering("A.1",..a)}
        })
        show heading.where(level:1):set heading(supplement:[Appendix])
        let app(c)={
          v(21.6pt)
          v(1fr)
          c
          v(1fr)
          turn()
        }
        if not nodes(slot("appendix")).any(major){app(heading(level:1)[Supplementary material])}
        for x in nodes(slot("appendix")){
          if major(x){turn();app(x)}else{x}
        }
        turn()
      }
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lg,sticky:true,align(center,upper(it.body)))
      if has("bibliography"){
        front(if get("reference_title")=="bibliography"{[BIBLIOGRAPHY]}else{[REFERENCE LIST]})
        render-bib(slot("bibliography"),size:12pt,leading:sg,entry-spacing:lg,hanging-indent:36pt)
        turn()
      }
      if not meta.is_blind and has("vita"){
        front([VITA])
        slot("vita")
      }
    }
  }
}
