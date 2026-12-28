#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  let degree=g("degree",d:"Doctor of Philosophy")
  let phd=degree in ("Doctor of Philosophy","Doctor of Musical Arts")
  let doc=if phd{"dissertation"}else{"thesis"}
  let committee=if phd{"Dissertation Committee:"}else{"Thesis Committee:"}
  let program=g("program")
  let advisor=if blind{""}else{g("supervisor")}
  let peers=if blind{()}else{g("committee").split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(ok)}
  let year=g("year")
  let date=[#g("month") #year]
  let gap=if g("spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  let parts(c)=if c.has("children"){c.children.map(parts).flatten()}else{(c,)}
  let chapter(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let one(c,a:center,after:0pt)=block(width:100%,above:0pt,below:after,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(a,c)
  })
  set document(title:meta.title,author:names,description:g("subject"),keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    one(text(size:14pt,meta.title),after:13.3pt)
    one([by],after:25.8pt)
    if ok(who){one(who,after:61.8pt)}else{v(73.8pt)}
    one([A #doc submitted in partial fulfillment\
      of the requirements for the #degree\
      degree in #if ok(program){program}else{[the program]} in the\
      Graduate College of\
      The University of Iowa],after:41.8pt)
    if ok(year) or ok(g("month")){one(date,after:41.8pt)}else{v(53.8pt)}
    if not blind and (ok(advisor) or peers.len()>0){
      one(committee,a:left,after:1.8pt)
      if ok(advisor){one([#advisor, Thesis Supervisor],a:left,after:1.8pt)}
      for n in peers{one(n,a:left,after:1.8pt)}
    }
  })
  set page(numbering:"1",footer-descent:20.8pt,footer:context align(center,counter(page).display("1")))
  counter(page).update(2)
  if not blind and g("copyright",d:false) and ok(who){
    v(199.2pt)
    one([Copyright by\
      #who\
      #year\
      All Rights Reserved],a:left)
    pagebreak(weak:true)
  }
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:none)
  show heading: x=>{
    if x.level==1 and x.numbering!=none{pagebreak(weak:true)}
    block(width:100%,above:gap,below:gap,sticky:true,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      align(if x.level<=2{center}else{left},text(size:12pt,weight:if x.level==1{"regular"}else{"bold"},x))
    })
  }
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let prelim(k,t)={
    if ok(s(k)){h(t);s(k);pagebreak(weak:true)}
  }
  if not blind{prelim("dedication",[DEDICATION]);prelim("acknowledgements",[ACKNOWLEDGMENTS])}
  if degree not in ("Master of Fine Arts","Doctor of Musical Arts"){prelim("abstract",[ABSTRACT])}
  prelim("public_abstract",[PUBLIC ABSTRACT])
  let main=ok(s("body")) or ok(s("appendix")) or ok(s("bibliography"))
  let entries(el)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:false)
    show outline.entry:set text(weight:"regular",style:"normal")
    el
  }
  let tbl=figure.where(kind:table,outlined:true)
  let fig=figure.where(kind:image,outlined:true)
  if main or ok(s("abstract")) or ok(s("public_abstract")){
    h([TABLE OF CONTENTS])
    entries(outline(title:none,target:heading.where(outlined:true),depth:3,indent:18pt))
    pagebreak(weak:true)
    context{
      if query(tbl).len()>1{
        h([LIST OF TABLES])
        entries(outline(title:none,target:tbl))
        pagebreak(weak:true)
      }
      if query(fig).len()>1{
        h([LIST OF FIGURES])
        entries(outline(title:none,target:fig))
        pagebreak(weak:true)
      }
    }
  }
  prelim("abbreviations",[LIST OF ABBREVIATIONS])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image): f=>context{
    let delta=text.size+par.leading
    if f.placement==none{block(above:delta,below:delta,f)}
    else{set place(clearance:calc.max(delta.to-absolute(),place.clearance.to-absolute()));f}
  }
  show figure.caption: x=>block(width:100%,sticky:x.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(left,[#x.supplement #x.counter.display(x.numbering). #x.body])
  })
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:10.2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:gap*10.2/12,spacing:gap*10.2/12)
  if ok(s("body")){
    show heading.where(level:2):set heading(numbering:none) if not g("number_subheads",d:false)
    show heading.where(level:3):set heading(numbering:none) if not g("number_subheads",d:false)
    show heading.where(level:4):set heading(numbering:none) if not g("number_subheads",d:false)
    show heading.where(level:5):set heading(numbering:none) if not g("number_subheads",d:false)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[CHAPTER #a.first():]}else if g("number_subheads",d:false){numbering("1.1:",..a)}else{[]}
    })
    counter(heading).update(0)
    show heading.where(level:1):upper
    s("body")
  }
  if ok(s("bibliography")){
    pagebreak(weak:true)
    h(upper(g("references_title",d:"References")))
    render-bib(s("bibliography"),size:12pt,leading:gap,hanging-indent:36pt,entry-spacing:gap)
  }
  if ok(s("appendix")){
    pagebreak(weak:true)
    let seq=parts(s("appendix"))
    let first=seq.position(chapter)
    if first!=none and first>0{
      let intro=seq.slice(0,first)
      let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
      seq=anchor+(seq.at(first),)+intro+seq.slice(first+1)
    }
    let count=seq.filter(chapter).len()
    let i=0
    if count==0{h([APPENDIX])}
    for x in seq{
      if chapter(x){
        if i>0{pagebreak(weak:true)}
        i+=1
        original-heading(x,if count==1{[APPENDIX: #upper(x.body)]}else{[APPENDIX #numbering("A",i): #upper(x.body)]})
      }else{x}
    }
  }
}
