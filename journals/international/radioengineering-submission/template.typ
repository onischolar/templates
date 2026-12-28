#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let name-cap(n)={
    let a=n.split(" ")
    if a.len()>1{a.slice(0,-1).join(" ")+" "+upper(a.last())}else{n}
  }
  let short-name(n)={
    let a=n.split(" ")
    if a.len()>1{a.slice(0,-1).filter(x=>x!="").map(x=>x.first()+".").join(" ")+" "+upper(a.last())}else{upper(n)}
  }
  let running=if has(g("running_title")){g("running_title")}else{
    let words=meta.title.split(" ")
    let take=words.slice(0,calc.min(words.len(),7)).join(" ")
    if words.len()>7{take+" …"}else{take}
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(inside:20mm,outside:15mm,top:25mm,bottom:25mm),columns:2,numbering:"1",
    header:context{
      set text(font:sans,size:8pt)
      let pn=counter(page).get().first()
      if calc.rem(pn,2)==1{
        [RADIOENGINEERING #h(1fr) #counter(page).display("1")]
      }else{
        [#counter(page).display("1") #h(1fr) #if au.len()>0{au.slice(0,calc.min(au.len(),3)).map(a=>short-name(a.name)).join(", ");if au.len()>3{[, ET AL.]};[, ]}#upper(running)]
      }
    },footer:context {
      if counter(page).get().first()==1 and has(g("category")){align(right,text(font:sans,size:8pt,upper(g("category"))))}
    })
  set columns(gutter:6mm)
  set text(font:serif,size:10pt,lang:"en",region:"GB",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.5pt,spacing:6pt,first-line-indent:(amount:7.5mm,all:true))
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())},supplement:[Sec.])
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading:set block(width:100%,above:24pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:2):set block(above:18pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:3):set block(above:12pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  show heading.where(level:6):set text(size:10pt,style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.2pt)
  show figure.caption:set block(width:100%,above:5pt,below:6pt)
  show figure.caption:set align(left)
  set table(stroke:1pt,inset:3pt,align:left+top)
  show table:set text(size:8pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  place(top,scope:"parent",float:true,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    v(10pt)
    block(width:100%,above:12pt,below:12pt,align(center,text(size:20pt,weight:"bold",meta.title)))
    if au.len()>0{
      let aff=au.map(a=>a.at("affiliation",default:"")).filter(x=>has(x)).dedup()
      block(width:100%,below:12pt,align(center,text(size:12pt,style:"italic",au.map(a=>{
        let af=a.at("affiliation",default:"")
        [#name-cap(a.name)#if aff.len()>1 and has(af){super(str(aff.position(x=>x==af)+1))}]
      }).join(", "))))
      for (i,x) in aff.enumerate(){
        align(center,[#if aff.len()>1{super(str(i+1))} #x])
        parbreak()
      }
      let emails=au.map(a=>a.at("email",default:"")).filter(x=>has(x)).dedup()
      if emails.len()>0{block(width:100%,above:8pt,align(center,emails.join(", ")))}
    }
    v(10pt)
  })
  if has(s("abstract")){
    set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:6pt)
    emph([*Abstract.* #s("abstract")])
  }
  if meta.keywords_list.len()>0{
    heading(numbering:none,[Keywords])
    emph(meta.keywords_list.join(", "))
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgments])
    s("acknowledgements")
    s("funding")
  }
  if has(s("competing-interests")){heading(numbering:none,[Competing interests]);s("competing-interests")}
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[References])
    set text(size:8pt)
    set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:6pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",hanging-indent:21pt,leading:1.2pt,entry-spacing:6pt)
  }
  if named and has(s("author-biography")){
    heading(numbering:none,[About the Authors ...])
    s("author-biography")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos()):])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1))#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
}
