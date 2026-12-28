#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let roman=("Latin Modern Roman",)+latin-serif
  let sans=("Latin Modern Sans",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:40.3mm,right:39.7mm,top:29.5mm,bottom:31.4mm),footer:context align(right,text(size:9pt,font:("Latin Modern Mono",)+mono-stack,[str. #counter(page).display("1")/#counter(page).final().first()])))
  set text(font:roman,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:7mm,leading:2.55pt,spacing:7pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1.",..n.pos())})
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:2.55pt)
  show heading:set block(width:100%,above:18pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  show heading.where(level:6):set text(size:10pt,style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.where(kind:image):set figure.caption(separator:[. ])
  let layout(p)={
    let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt,align(center,text(size:9pt,[
      #if p.number!=none{text(font:sans,weight:"bold",p.number)}
      #if p.kind==table{linebreak()}else{[. ]}
      #p.title
      #if p.translated!=none{linebreak();p.translated}
    ])))
    if p.above{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:4pt,text(size:9pt,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:layout)
  set table(align:left+top,inset:3pt,stroke:none)
  show table:set text(size:9pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  let front()={
    set par(justify:false,first-line-indent:0pt,leading:2.55pt,spacing:3pt)
    v(22pt)
    if au.len()>0{
      block(width:100%,inset:(left:51pt),below:28pt,{
        set text(size:12pt)
        for a in au {smallcaps(a.name);parbreak()}
      })
    }
    block(width:100%,inset:(left:51pt),below:14pt,text(font:sans,size:14.4pt,weight:"bold",upper(meta.title)))
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(1fr)
      if has(s("abstract")){
        grid(columns:(45pt,1fr),gutter:6pt,align:(right+top,left+top),text(font:sans,size:9pt,weight:"bold",[Abstract]),text(size:9pt,style:"italic",s("abstract")))
        v(18pt)
      }
      if meta.keywords_list.len()>0{
        grid(columns:(45pt,1fr),gutter:6pt,align:(right+top,left+top),text(font:sans,size:9pt,weight:"bold",[Keywords]),align(left,text(size:9pt,meta.keywords_list.join(", "))))
      }
      v(120pt)
    }
  }
  front()
  if has(s("body")) or has(s("introduction")) or has(s("conclusion")) or has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{pagebreak(weak:true)}
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgements])
    emph(s("acknowledgements"))
    emph(s("funding"))
  }
  if has(s("competing-interests")){heading(numbering:none,[Competing interests]);s("competing-interests")}
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[References])
    set par(justify:false,first-line-indent:0pt,leading:2.55pt,spacing:2.55pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",hanging-indent:14pt,leading:2.55pt,entry-spacing:2.55pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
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
  if au.len()>0{
    heading(numbering:none,[Affiliations])
    set text(size:8pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:4pt)
    for a in au{
      block(width:100%,sticky:true,strong(a.name))
      block(width:100%,inset:(left:20pt),[
        #a.at("affiliation",default:"")#if has(a.at("email",default:"")){[, #a.email]}
      ])
    }
  }
}
