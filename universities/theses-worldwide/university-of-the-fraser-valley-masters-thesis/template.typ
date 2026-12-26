#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if filled(x){x}else{default}
  }
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let elements(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let named=not meta.is_blind
  let degree=get("degree",default:"Master of Arts")
  let year=get("year")
  let gap=if get("line_spacing",default:"double")=="double"{15.6pt}else{8.7pt}
  let single=1.8pt
  let font=if get("body_font",default:"serif")=="sans"{latin-sans}else{latin-serif}
  let b=slot("bibliography")
  let bib=filled(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","appendix","endnotes","index").any(has) or bib
  let full=main or ("abstract","acknowledgements","dedication","glossary","abbreviations","symbols").any(has)
  let next()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  let section(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  let fields(s,separator)=s.split(separator).filter(filled)
  let member(value,role:none)=if filled(value){
    let parts=fields(value,regex("\\s*\\|\\s*"))
    if parts.len()>0{
      block(inset:(left:36pt),{
        strong(parts.first())
        parbreak()
        if role!=none{role;parbreak()}
        for part in parts.slice(1){part;parbreak()}
      })
      v(22pt)
    }
  }
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none)
  {
    set text(font:("Cambria",) + latin-serif,size:11pt)
    set par(leading:2.9pt,spacing:2.9pt,first-line-indent:0pt)
    align(center,{
      v(116pt)
      if filled(meta.title){
        text(size:14pt,weight:"bold",upper(meta.title))
      }
      if filled(author){
        v(10pt);[by];v(9pt);author
      }
      if named and filled(get("previous_degrees")){
        for val in fields(get("previous_degrees"),regex(";\\s*")){parbreak();val}
      }
      if full or filled(get("degree")){
        v(35pt)
        [GRADUATE THESIS SUBMITTED IN PARTIAL\ FULFILLMENT OF\ THE REQUIREMENTS FOR THE DEGREE OF]
        v(9pt);upper(degree)
        if filled(get("department")){v(9pt);[in the];parbreak();get("department")}
        if filled(author) and filled(year){v(9pt);[© #author #year]}
      }else if filled(meta.title){v(18pt)}
      v(9pt)
      [UNIVERSITY OF THE FRASER VALLEY]
      if filled(year){v(9pt);[#get("term",default:"Fall") #year]}
      if filled(author) and full{
        v(9pt)
        [All rights reserved. This work may not be\ reproduced in whole or in part, by photocopy\ or other means, without permission of the author.]
      }
    })
  }
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:20pt)
    counter(page).update(2)
    next()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,{
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      it
    }))
    {
      set text(font:("Calibri",) + latin-sans,size:11pt)
      set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
      show heading:it=>block(width:100%,below:10pt,sticky:true,align(left,text(size:11pt,weight:"bold",it.body)))
      section([Approval],listed:false)
      grid(columns:(54pt,1fr),align:(left+top,left+top),row-gutter:2.5pt,
        strong[Name:],strong(author),
        strong[Degree:],strong(degree),
        strong[Title:],strong(upper(meta.title))
      )
      if named{
        v(11pt)
        strong[Examining Committee:]
        v(10pt)
        member(get("chair"),role:[Graduate Program Committee Chair (or designate)])
        member(get("supervisor"),role:[Senior Supervisor])
        member(get("examiner"),role:[Second Reader / External Examiner])
        if filled(get("additional_committee")){
          for val in fields(get("additional_committee"),regex(";\\s*")){member(val)}
        }
        if filled(get("defence_date")){strong[Date Defended/Approved:];[ #get("defence_date")]}
      }
    }
    next()
    let front(k,title)=if has(k){section(title);slot(k);next()}
    front("abstract",[Abstract])
    if named{
      front("acknowledgements",[Acknowledgements])
      front("dedication",[Dedication])
    }
    let list(sel)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:4pt)
      outline(title:none,target:sel,depth:5,indent:16pt)
    }
    if main{
      section([Table of Contents],listed:false)
      list(heading.where(outlined:true))
      next()
    }
    let fig-list(c,sel)=context if query(sel).len()>0{
      section(c)
      list(sel)
      next()
    }
    fig-list([List of Tables],figure.where(kind:table,outlined:true))
    fig-list([List of Figures],figure.where(kind:image,outlined:true))
    front("glossary",[Glossary])
    if has("abbreviations") or has("symbols"){
      section([Acronyms and Symbols])
      if has("abbreviations"){slot("abbreviations")}
      if has("abbreviations") and has("symbols"){parbreak()}
      if has("symbols"){slot("symbols")}
      next()
    }
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:20pt)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:gap,below:gap,sticky:true,align(left,{
        set par(leading:gap,spacing:gap,first-line-indent:0pt)
        if it.numbering!=none{
          context numbering(it.numbering,..counter(heading).at(it.location()))
          [ ]
        }
        it.body
      }))
      set table(align:left+top)
      set figure(gap:8pt)
      show figure:set block(above:gap,below:gap)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set text(size:11pt)
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for item in elements(c){
        if major(item){next()}
        item
      }
      if has("introduction"){
        if not elements(slot("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        next()
        if not elements(slot("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("appendix"){
        {
          next()
          counter(heading).update(0)
          set heading(numbering:"A.1",supplement:[Appendix])
          show heading.where(level:1):set heading(supplement:[Appendix])
          show heading.where(level:2):set heading(supplement:[Section])
          show heading.where(level:1):it=>block(width:100%,above:gap,below:gap,sticky:true,align(left,[
            Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
          ]))
          if not elements(slot("appendix")).any(major){heading(level:1)[Supplementary Material]}
          chapters(slot("appendix"))
        }
      }
      if has("endnotes"){next();section([Notes]);slot("endnotes")}
      if bib{
        next();section([Bibliography])
        render-bib(b,size:12pt,leading:single,entry-spacing:gap,hanging-indent:36pt)
      }
      if has("index"){next();section([Index]);slot("index")}
    }
  }
}
