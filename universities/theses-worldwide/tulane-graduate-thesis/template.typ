#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let get(key,default:"")={
    let value=meta.at(key,default:default)
    if filled(value){value}else{default}
  }
  let slot(key)=slots.at(key,default:[])
  let has(key)=filled(slot(key))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let school=if get("school",default:"sla")=="sse"{[SCHOOL OF SCIENCE AND ENGINEERING]}else{[SCHOOL OF LIBERAL ARTS]}
  let degree=get("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let members=get("members").split(regex("\\s*[;\\n]+\\s*")).filter(filled)
  let gap=15.6pt
  let line-height=27.6pt
  let single=1.8pt
  let folio(f)=context counter(page).display(f)
  let next()=pagebreak(weak:true)
  let chapters(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","appendix","endnotes","glossary","biography").any(has) or bib
  let full=main or ("abstract","acknowledgements","preface").any(has)
  let abstract=has("abstract") or (full and (doctoral or get("abstract_required")=="yes"))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  let cover(is-abstract:false)={
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    align(center,{
      if filled(meta.title){upper(meta.title)}
      if full or filled(get("department")) or filled(get("submission_date")){
        v(12pt)
        if is-abstract{[AN ABSTRACT]}else if doctoral{[A DISSERTATION]}else{[A THESIS]}
        parbreak()
        if filled(get("submission_date")){[SUBMITTED ON #upper(get("submission_date"))];parbreak()}
        if filled(get("department")){
          let department=upper(get("department"))
          if department.starts-with("DEPARTMENT OF "){[TO THE #department]}else{[TO THE DEPARTMENT OF #department]}
          parbreak()
        }
        [IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]
        parbreak()
        [OF THE #school]
        parbreak()
        [OF TULANE UNIVERSITY]
        parbreak()
        [FOR THE DEGREE]
        parbreak()
        [OF]
        parbreak()
        upper(degree)
        parbreak()
        [BY]
        if filled(author){
          v(10pt)
          line(length:2.4in,stroke:.5pt)
          parbreak()
          set par(leading:single,spacing:single)
          author
        }
      }else{
        if filled(author){parbreak();author}
        parbreak()
        [TULANE UNIVERSITY]
      }
    })
    if not meta.is_blind and (filled(get("chair")) or members.len()>0){
      v(12pt)
      block(width:100%,align(right,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        block(width:3.8in,{
          grid(columns:(.95in,1fr),column-gutter:3.6pt,align:(left+top,left+top),[APPROVED:],{
            if filled(get("chair")){
              line(length:100%,stroke:.5pt)
              get("chair")
              parbreak()
              [Director]
            }
          })
          for member in members{
            v(15pt)
            align(right,block(width:2.8in,align(left,{
              line(length:100%,stroke:.5pt)
              member
            })))
          }
        })
      }))
    }
  }
  if abstract{
    cover(is-abstract:true)
    next()
    if has("abstract"){slot("abstract")}else{[ ]}
    next()
  }
  cover()
  if full{
    next()
    if get("copyright")=="yes" and filled(author){
      align(center+horizon,{
        set par(first-line-indent:0pt)
        [© Copyright by #author #get("copyright_year")]
        parbreak()
        [All Rights Reserved]
      })
      next()
    }else{
      block(width:1pt,height:1pt,[])
      next()
    }
    set page(numbering:"i",margin:(left:1.5in,right:1in,top:1in,bottom:1.4in),footer:align(center,move(dy:-12pt,folio("i"))),footer-descent:.4in)
    counter(page).update(2)
    next()
    show heading:set text(size:12pt,weight:"regular")
    show heading:it=>block(width:100%,sticky:true,above:gap,below:gap,align(center,{
      set par(first-line-indent:0pt)
      it.body
    }))
    let title(c,listed:true)={
      v(1in)
      heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    }
    let front(key,c)=if has(key){title(c);slot(key);next()}
    if not meta.is_blind{front("acknowledgements",[ACKNOWLEDGMENTS])}
    front("preface",[FOREWORD])
    let listing(sel,depth:5)={
      set par(first-line-indent:0pt,leading:single,spacing:gap)
      show outline.entry:set block(above:gap)
      show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let number=numbering(it.element.numbering,..counter(heading).at(it.element.location()))
        let prefix=if it.element.supplement==[Appendix]{[APPENDIX #number:]}else{[#number.]}
        link(it.element.location(),it.indented(prefix,[#upper(it.element.body) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      }else{it}
      outline(target:sel,title:none,depth:depth,indent:24pt)
    }
    if main{title([TABLE OF CONTENTS],listed:false);listing(heading.where(outlined:true));next()}
    let illustrations(c,sel)=context if query(sel).len()>0{
      title(c)
      listing(sel)
      next()
    }
    illustrations([LIST OF TABLES],figure.where(kind:table,outlined:true))
    illustrations([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    if main{
      set page(numbering:"1",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:align(right,folio("1")),footer:none,header-ascent:18pt)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,sticky:true,above:if it.level==1{gap}else{gap+12pt},below:gap,align(if it.level==1{center}else{left},{
        set par(first-line-indent:0pt,leading:single,spacing:gap)
        if it.numbering!=none{
          context numbering(it.numbering,..counter(heading).at(it.location()))
          [ ]
        }
        if it.level==1{upper(it.body)}else{it.body}
      }))
      let start()={
        next()
        counter(footnote).update(0)
        v(1in)
      }
      let body(c)=for item in chapters(c){
        if major(item){start()}
        item
      }
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure(gap:5pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:3*line-height,below:3*line-height)
      set footnote.entry(indent:36pt,gap:gap,clearance:line-height,separator:line(length:33%,stroke:.5pt))
      show footnote.entry:set par(leading:single,spacing:gap,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:24pt,right:0pt),above:gap,below:gap)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:24pt)
      if has("introduction"){
        if not chapters(slot("introduction")).any(major){start();heading(level:1)[Introduction]}
        body(slot("introduction"))
      }
      if has("body"){
        if not has("introduction") and not chapters(slot("body")).any(major){start()}
        body(slot("body"))
      }
      if has("conclusion"){
        if not chapters(slot("conclusion")).any(major){start();heading(level:1)[Conclusion]}
        body(slot("conclusion"))
      }
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Appendix section])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,[APPENDIX #context numbering(it.numbering,..counter(heading).at(it.location())): #upper(it.body)]))
        if not chapters(slot("appendix")).any(major){start();heading(level:1)[Supplementary material]}
        body(slot("appendix"))
      }
      let end(key,c,listed:true)=if has(key){start();heading(level:1,numbering:none,outlined:listed,c);slot(key)}
      end("endnotes",[ENDNOTES])
      end("glossary",[GLOSSARY])
      if bib{
        start()
        let heading-name=if get("references_title")=="bibliography"{[BIBLIOGRAPHY]}else if get("references_title")=="list"{[LIST OF REFERENCES]}else{[REFERENCES]}
        heading(level:1,numbering:none,heading-name)
        render-bib(bib-content,size:12pt,leading:single,entry-spacing:gap,hanging-indent:36pt)
      }
      if not meta.is_blind{end("biography",[BIOGRAPHY],listed:false)}
    }
  }
}
