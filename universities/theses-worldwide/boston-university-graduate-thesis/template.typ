#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,default:"")={
    let v=meta.at(k,default:default)
    if v in (none,""){default}else{v}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let present(k)=has(src(k))
  let names=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let author=names.join(", ")
  let phd=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let school=get("school")
  let year=get("year")
  let work=if phd{"Dissertation"}else{"Thesis"}
  let prior=if meta.is_blind{()}else{get("prior_degrees").split("\n").map(str.trim).filter(has)}
  let readers=if meta.is_blind{()}else{get("readers").split("\n").map(str.trim).filter(has).map(s=>s.split("|").map(str.trim).filter(has))}
  let font=if get("font_style")=="sans"{latin-sans}else{latin-serif}
  let position=get("folio",default:"top-center")
  let upper-folio=position.starts-with("top")
  let folio-align=(if upper-folio{top}else{bottom})+(if position.ends-with("right"){right}else{center})
  let margins=(left:1.5in,right:1in,top:1.5in,bottom:1in)
  let gap=15.6pt
  let baseline=27.6pt
  let leaf()=pagebreak(weak:true)
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let hasbib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("epigraph","dedication","acknowledgements","abstract","preface","illustrations","abbreviations","glossary","introduction","body","appendix","journal-abbreviations","biography").any(present) or hasbib
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
      [BOSTON UNIVERSITY]
      if has(school){linebreak();upper(school)}
      v(55.2pt)
      work
      v(55.2pt)
      strong(upper(meta.title))
      v(41.4pt)
      [by]
      if has(author){
        v(41.4pt)
        strong(upper(author))
      }
      if prior.len()>0{
        v(15.6pt)
        compact(prior.join(linebreak()))
      }
      v(1fr)
      [Submitted in partial fulfillment of the]
      linebreak()
      [requirements for the degree of]
      linebreak()
      degree
      if has(year){linebreak();year}
      v(7pt)
    })
  })
  if substantial or has(author) or has(year) or readers.len()>0 {
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      v(1fr)
      grid(columns:(1fr,1fr),align:(left+bottom,left+bottom),[],compact({
        [© #year#if has(author){[ by]}]
        if has(author){linebreak();upper(author)}
        linebreak()
        [All rights reserved#if has(get("copyright_note")){[ except #get("copyright_note")]}]
      }))
      v(7pt)
    })
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      align(center,[Approved by])
      if readers.len()>0{
        v(82.8pt)
        let labels=("First Reader","Second Reader","Third Reader","Fourth Reader","Fifth Reader","Sixth Reader","Seventh Reader")
        for (i,r) in readers.enumerate(){
          block(width:100%,{
            set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
            grid(columns:(90pt,1fr),gutter:0pt,align:(left+top,left+top),
              labels.at(i,default:"Reader "+str(i+1)),
              {
                line(length:100%,stroke:0.5pt)
                for item in r{item;linebreak()}
              })
          })
          if i < readers.len() - 1 {v(if readers.len() > 4{35pt}else{55pt})}
        }
      }
    })
  }
  let title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading: it=>block(width:100%,above:gap,below:gap,sticky:true,{
    set text(size:12pt,weight:"bold")
    set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
    if it.level==1{align(center,it)}else{align(left,it)}
  })
  let front(k,t)=if present(k){title(t);src(k);leaf()}
  let list-page(t,sel)=context if query(sel).len()>0{
    title(t)
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    outline(title:none,target:sel)
    leaf()
  }
  if substantial{
    set page(numbering:"i",footer:auto,number-align:bottom+center,footer-descent:6pt)
    counter(page).update(4)
    if present("epigraph"){align(center,emph(src("epigraph")));leaf()}
    if present("dedication"){
      title([DEDICATION])
      v(baseline)
      align(center,src("dedication"))
      leaf()
    }
    front("acknowledgements",[ACKNOWLEDGMENTS])
    if present("abstract"){
      align(center,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        strong(upper(meta.title))
        if has(author){linebreak();strong(upper(author))}
        if phd{
          if has(school) or has(year){
            linebreak()
            [Boston University #school#if has(year){[, #year]}]
          }
        }
      })
      if phd and readers.len()>0{
        let r=readers.first()
        block(width:100%,{
          set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
          grid(columns:(90pt,1fr),align:(left+top,left+top),
            [Major Professor:],r.join(", "))
        })
      }
      if has(get("md_phd_completed")){align(center,[Ph.D. degree requirements completed in #get("md_phd_completed")])}
      if has(get("md_phd_expected")){align(center,[Dual M.D./Ph.D. degrees expected in #get("md_phd_expected")])}
      title([ABSTRACT])
      src("abstract")
      leaf()
    }
    front("preface",[PREFACE])
    title([TABLE OF CONTENTS])
    {
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
    }
    leaf()
    list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    front("illustrations",[LIST OF ILLUSTRATIONS])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("glossary",[GLOSSARY])
    if present("introduction") or present("body") or present("appendix") or hasbib or present("biography"){
      set page(numbering:"1",number-align:folio-align,header:if upper-folio{auto}else{none},footer:if upper-folio{none}else{auto},header-ascent:24pt,footer-descent:6pt)
      counter(page).update(1)
      leaf()
      show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show footnote.entry:it=>compact(text(size:11pt,it))
      set figure(gap:4pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:bottom)
      show figure.where(kind:image):set figure.caption(position:bottom)
      set figure.caption(separator:[. ])
      show figure.caption:it=>block(width:100%,align(left,compact(text(size:11pt,weight:"bold",it))))
      show table:set table(stroke:0.5pt)
      set table(align:left+top)
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
      let chapters(c)={
        for x in seq(c){
          if major(x){leaf()}
          x
        }
      }
      if present("introduction"){
        set heading(numbering:none)
        if not seq(src("introduction")).any(major){title([INTRODUCTION])}
        src("introduction")
        leaf()
      }
      if present("body"){
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1{[CHAPTER #ns.first():]}else{numbering("1.1",..ns)}
        },supplement:[Chapter])
        show heading.where(level:1): it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,text(size:12pt,weight:"bold",upper(it))))
        chapters(src("body"))
      }
      if present("appendix"){
        leaf()
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1{[APPENDIX #numbering("A",ns.first()):]}else{numbering("A.1",..ns)}
        },supplement:[Appendix])
        chapters(src("appendix"))
      }
      if hasbib or present("journal-abbreviations"){
        leaf()
        title([BIBLIOGRAPHY])
        if present("journal-abbreviations"){
          heading(level:2,numbering:none,outlined:false,[LIST OF ABBREVIATED JOURNAL TITLES])
          src("journal-abbreviations")
          v(baseline)
        }
        if hasbib{render-bib(src("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)}
      }
      if present("biography"){
        leaf()
        title(if get("vita_title")=="vita"{[VITA]}else{[CURRICULUM VITAE]})
        src("biography")
      }
    }
  }
}
