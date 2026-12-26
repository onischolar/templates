#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"phd")
  let award=if degree=="phd"{"Doctor of Philosophy"}else if degree=="resm"{"Research Masters"}else if degree=="mphil"{"Master of Philosophy"}else if degree=="md"{"Doctor of Medicine"}else{m("degree_title",d:"Professional Doctorate")}
  let pagination=m("pagination",d:"continuous")
  let bound=m("margins",d:"mirrored")
  let margins=if bound=="digital"{(x:25.4mm,y:25.4mm)}else if bound=="single"{(left:40mm,right:20mm,y:20mm)}else{(inside:40mm,outside:20mm,y:20mm)}
  let bychapter=m("figure_numbering",d:"sequential")=="chapter"
  let lead=15.6pt
  let jump()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let groups(c)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in seq(c){
      if major(x){
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let p=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if p.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=p
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margins,numbering:if pagination=="continuous"{"1"}else{none},number-align:center+bottom)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:0pt)
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,text(size:14pt,weight:"bold",it.body))
    heading(title)
    body
  }
  if has(s("copyright")) or has(m("copyright_statement")){
    front([Copyright Statement],{
      set par(leading:1.8pt,spacing:7pt)
      if has(s("copyright")){s("copyright")}else{m("copyright_statement")}
    },listed:pagination=="continuous")
  }
  jump()
  if pagination=="roman"{counter(page).update(1)}
  align(center,{
    if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"University of Plymouth mark supplied by the candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      box(s("cover-logo"))
    }else{text(size:18pt,weight:"bold",[UNIVERSITY OF PLYMOUTH])}
    v(.75fr)
    if has(m("title")){text(size:16pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:14pt,weight:"bold",m("subtitle"))}
    v(.4fr)
    if names.len()>0{[by];v(12pt);strong(names.join(", "))}
    v(.6fr)
    [A thesis submitted to the University of Plymouth]
    parbreak()
    [in partial fulfilment for the degree of]
    v(.4fr)
    strong(upper(award))
    if has(m("school")){v(.4fr);m("school")}
    if has(m("collaboration")){parbreak();m("collaboration")}
    if has(m("submission_date")){v(.4fr);strong(m("submission_date"))}
    v(.6fr)
  })
  jump()
  set page(numbering:if pagination=="roman"{"i"}else{"1"},number-align:center+bottom)
  if named and has(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if named and (has(s("declaration")) or has(m("declaration")) or has(m("word_count")) or has(s("contribution"))){
    front([Author’s Declaration],{
      if has(s("declaration")){s("declaration")}else if has(m("declaration")){m("declaration")}
      if has(s("contribution")){parbreak();s("contribution")}
      if has(m("word_count")){parbreak();[Word count of main body of thesis: #m("word_count")]}
      if has(m("signature_date")){parbreak();[Date: #m("signature_date")]}
      if has(s("signature")){
        show image:set image(alt:"Author signature supplied by candidate")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        parbreak()
        [Signed: #s("signature")]
      }
    })
  }
  if has(s("abstract")){
    front([Abstract],{
      if names.len()>0{strong(names.join(", "));parbreak()}
      if has(m("title")){emph(m("title"));parbreak()}
      s("abstract")
    })
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  jump()
  counter(figure.where(kind:image)).update(0)
  context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(title,{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if has(s("abbreviations")){front([List of Abbreviations and Symbols],s("abbreviations"))}
  if has(s("body")) or has(s("introduction")) or has(s("conclusion")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    if pagination=="roman"{
      counter(page).update(1)
    }
    set page(numbering:"1",number-align:center+bottom)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[])
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:lead+6pt,below:lead,sticky:true)
    show heading.where(level:1):set text(size:14pt,weight:"bold")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,it)
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:4):set text(size:12pt,style:"italic")
    show figure.where(kind:image):set figure(numbering:if bychapter{n=>numbering("1.1",counter(heading).get().first(default:0),n)}else{"1"})
    show figure.where(kind:table):set figure(numbering:if bychapter{n=>numbering("1.1",counter(heading).get().first(default:0),n)}else{"1"})
    set math.equation(numbering:if bychapter{n=>[(#numbering("1.1",counter(heading).get().first(default:0),n))]}else{"(1)"})
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    let unnumbered(title,content)={
      set heading(numbering:none)
      if not seq(content).any(major){heading(title)}
      content
    }
    if has(s("introduction")){unnumbered([Introduction],s("introduction"))}
    if has(s("body")){
      for (h,pre,tail) in groups(s("body")){
        if h!=none{
          jump()
          if lower(plain(h.body)) in ("introduction","conclusion","conclusions"){
            set heading(numbering:none)
            pre.join()
            h
            tail.join()
          }else{
            if bychapter{
              counter(figure.where(kind:image)).update(0)
              counter(figure.where(kind:table)).update(0)
              counter(math.equation).update(0)
            }
            pre.join()
            h
            tail.join()
          }
        }else{tail.join()}
      }
    }
    if has(s("conclusion")){jump();unnumbered([Conclusion],s("conclusion"))}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,if m("bib_heading",d:"bibliography")=="references"{[References]}else if m("bib_heading")=="sources"{[List of Sources]}else{[Bibliography]})
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
    }
    if named and has(s("publications")){jump();heading(numbering:none,[Publications]);s("publications")}
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      if bychapter{
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      show figure.where(kind:image):set figure(numbering:if bychapter{n=>numbering("A.1",counter(heading).get().first(default:1),n)}else{"1"})
      set math.equation(numbering:if bychapter{n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))]}else{"(1)"})
      for (h,pre,tail) in groups(s("appendix")){
        if h!=none{jump();pre.join();h;tail.join()}else{tail.join()}
      }
    }
  }
}
