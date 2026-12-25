#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join(", ")
  let thesis=g("degree_type",d:"Dissertation")=="Thesis"
  let degree=g("degree",d:if thesis{"Master of Arts"}else{"Doctor of Philosophy"})
  let school=g("school")
  let discipline=g("discipline")
  let year=g("year")
  let caps=upper(meta.title)
  let parts(c)=if c.has("children"){c.children.map(parts).flatten()}else{(c,)}
  let chapters(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let wrap(c,a:center,w:100%,gap:15.6pt,after:0pt,keep:false)=block(width:w,above:0pt,below:after,sticky:keep,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    align(a,c)
  })
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  let leaf(c)=page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,c)
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let prelim(k,t,listed:true)={
    if ok(s(k)){h0(t,listed:listed);s(k);pagebreak(weak:true)}
  }
  let folio(pattern)=context{
    align(center,text(counter(page).display(pattern)))
  }
  leaf({
    let peers=if blind{()}else{g("committee").split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"), "")).filter(ok)}
    let members=if not blind and ok(g("committee_chair")){(g("committee_chair"),)+peers}else{peers}
    let school-label=if ok(school){school}else{[School or College]}
    context{
      let title-height=measure(wrap(caps)).height
      let extra=calc.max(0pt,title-height - 39.6pt)
      let add=calc.max(0,members.len() - 3)
      let step=calc.max(17pt,27.6pt - (11pt*add+extra)/10)
      let small=calc.max(17pt,39.5pt - 4.2pt*add)
      let face(c)=wrap(c,after:step - 12pt,keep:true)
      let sig(w)=line(length:w,stroke:.55pt)
      wrap(caps,after:step - 12pt,keep:true)
      face([By])
      if ok(who){face(who)}
      face(if thesis{[A Thesis Submitted to the]}else{[A Dissertation Submitted to the]})
      face([Faculty of the #school-label])
      face([of American University])
      face([in Partial Fulfillment of])
      face([the Requirements for the Degree of])
      face(degree)
      if ok(discipline){face([In]);face(discipline)}
      if not blind and members.len()>0{
        for (i,n) in members.enumerate(){
          grid(columns:(216pt,1fr),row-gutter:2pt,align:left+top,
            if i==0 and ok(g("committee_chair")){align(right,pad(right:4pt,[Chair:]))}else{[]},
            block(width:100%,above:0pt,below:small - 15pt,{
              sig(100%)
              wrap(n,a:left,gap:1.8pt)
            }))
        }
        block(width:100%,above:3pt,below:0pt,{
          sig(100%)
          wrap([Dean of the #school-label],a:left,gap:1.8pt)
        })
        v(step)
        block(width:100%,above:0pt,below:0pt,{
          sig(100%)
          wrap([Date],a:left,gap:1.8pt)
        })
      }
      if ok(year){face(year)}
      face([American University])
      wrap([Washington, D.C. 20016])
    }
  })
  if not blind and g("copyright_page",d:true) and ok(who){
    leaf({
      for (i,x) in ([© COPYRIGHT],[by],who,year,[ALL RIGHTS RESERVED]).filter(ok).enumerate(){
        if i>0{v(39.7pt)}
        wrap(x)
      }
    })
  }
  if not blind and ok(s("dedication")){leaf(align(center+horizon,s("dedication")))}
  set page(footer-descent:6pt,footer:folio("i"),numbering:"i")
  counter(page).update(2)
  set heading(numbering:none)
  show heading.where(level:1): x=>{
    if x.numbering!=none{pagebreak(weak:true)}
    block(width:100%,above:0pt,below:15.6pt,sticky:true,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      align(center,text(size:if x.numbering == none{12pt}else{14pt},weight:if x.numbering==none{"regular"}else{"bold"},x))
    })
  }
  show heading.where(level:2): set text(weight:"bold",size:12pt)
  show heading.where(level:3): set text(style:"italic",size:12pt)
  show heading.where(level:4): set text(size:12pt)
  show heading.where(level:5): set text(weight:"bold",style:"italic",size:12pt)
  show heading.where(level:2): set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3): set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:4): set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:5): set block(above:15.6pt,below:15.6pt,sticky:true)
  if ok(s("abstract")){
    v(12.7pt)
    wrap(caps,after:15.6pt,keep:true)
    wrap([BY],after:13.9pt,keep:true)
    if ok(who){wrap(who,after:13.7pt,keep:true)}
    h0([ABSTRACT])
    s("abstract")
    pagebreak(weak:true)
  }
  prelim("preface",[PREFACE])
  prelim("foreword",[FOREWORD])
  if not blind{prelim("acknowledgements",[ACKNOWLEDGMENTS])}
  let main=ok(s("body")) or ok(s("appendix")) or ok(s("bibliography"))
  let entries(body)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:13.9pt)
    show outline.entry: set text(weight:"regular",style:"normal")
    body
  }
  if main or ok(s("abstract")){
    h0([TABLE OF CONTENTS],listed:false)
    entries(outline(title:none,target:heading.where(outlined:true),indent:36pt,depth:3))
    pagebreak(weak:true)
    context{
      if query(figure.where(kind:table)).any(x=>x.outlined){
        h0([LIST OF TABLES])
        entries(outline(title:none,target:figure.where(kind:table),indent:0pt))
        pagebreak(weak:true)
      }
      if query(figure.where(kind:image)).any(x=>x.outlined){
        h0([LIST OF ILLUSTRATIONS])
        entries(outline(title:none,target:figure.where(kind:image),indent:0pt))
        pagebreak(weak:true)
      }
    }
  }
  if main{
    set page(footer-descent:6pt,footer:folio("1"),numbering:"1")
    counter(page).update(1)
    set figure(gap:7pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set block(breakable:true)
    show figure.where(kind:image): f=>context{
      let gap=text.size+par.leading
      if f.placement==none{block(above:gap,below:gap,f)}
      else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
    }
    show figure.caption: x=>block(width:100%,sticky:x.kind==table,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      align(center,[#x.supplement #x.counter.display(x.numbering). #x.body])
    })
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show quote.where(block:true): x=>block(width:100%,inset:(left:36pt),above:15.6pt,below:15.6pt,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      x.body
    })
    if ok(s("body")){
      set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
      counter(heading).update(0)
      s("body")
    }
    if ok(s("appendix")){
      set heading(numbering:none)
      pagebreak(weak:true)
      let seq=parts(s("appendix"))
      let first=seq.position(chapters)
      if first!=none and first>0{
        let intro=seq.slice(0,first)
        let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
        seq=anchor+(seq.at(first),)+intro+seq.slice(first+1)
      }
      let n=0
      if not seq.any(chapters){h0([APPENDIX])}
      for x in seq{
        if chapters(x){
          if n>0{pagebreak(weak:true)}
          n+=1
          keep-label(x,h0([APPENDIX #numbering("A",n): #x.body]))
        }else{x}
      }
    }
    if ok(s("bibliography")){
      pagebreak(weak:true)
      h0(upper(g("bibliography_title",d:"References")))
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:36pt,entry-spacing:15.6pt)
    }
  }
}
