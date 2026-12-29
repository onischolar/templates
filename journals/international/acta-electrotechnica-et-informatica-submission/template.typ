#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let sans=("Calibri",)+latin-sans
  let short=if has(g("running_title")){g("running_title")}else{
    let w=meta.title.split(" ")
    w.slice(0,calc.min(w.len(),8)).join(" ")+(if w.len()>8{" …"}else{""})
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(inside:20mm,outside:15mm,top:25mm,bottom:18mm),columns:2,
    header-ascent:22.3pt,footer-descent:22pt,
    header:context{
      set text(font:sans,size:9pt)
      set par(first-line-indent:0pt,justify:false)
      let pn=counter(page).get().first()
      if calc.rem(pn,2)==1{[Acta Electrotechnica et Informatica #h(1fr) #pn]}else{[#pn #h(1fr) #short]}
      line(length:100%,stroke:.5pt)
    },footer:{
      set text(font:sans,size:9pt)
      [ISSN 1335-8243 (print) #h(1fr) ISSN 1338-3957 (online)]
    })
  set columns(gutter:4mm)
  set text(font:sans,size:11pt,lang:"en",region:"GB",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:5.45pt,spacing:5.45pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold",hyphenate:false)
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading:set block(width:100%,above:17pt,below:12pt,sticky:true)
  show heading.where(level:1):upper
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[  ])
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let layout(p)={
    let caption=block(width:100%,sticky:p.above,above:5pt,below:5pt,align(center,text(size:10pt,[
      #if p.number!=none{strong(p.number)}#h(3pt)#p.title#if plain(p.title)!="" and plain(p.title).last() not in (".","?","!"){[.]}
      #if p.translated!=none{linebreak();p.translated}
    ])))
    if p.above{p.words;caption;p.body}else{p.body;caption}
    if p.note!=none{block(width:100%,above:4pt,text(size:10pt,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:layout)
  set table(align:left+top,inset:4pt,stroke:(left:none,right:none,top:.3pt+rgb("#BBBBBB"),bottom:.3pt+rgb("#BBBBBB")))
  show table.cell.where(y:0):set table.cell(stroke:(left:none,right:none,top:.7pt,bottom:.7pt))
  show table:set text(size:10pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[Eq.])
  show math.equation.where(block:true):set align(left)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let author-name(n)={
    let w=n.split(" ")
    if w.len()>1{w.slice(0,-1).join(" ")+" "+upper(w.last())}else{n}
  }
  place(top,scope:"parent",float:true,{
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    v(3.3pt)
    block(width:100%,below:17pt,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
    if au.len()>0{
      let aff=au.map(a=>a.at("affiliation",default:"")).filter(x=>has(x)).dedup()
      block(width:100%,below:3pt,align(center,text(size:11pt,au.map(a=>{
        let af=a.at("affiliation",default:"")
        [#author-name(a.name)#if has(af){super(numbering("a",aff.position(x=>x==af)+1))}]
      }).join(", "))))
      for (i,x) in aff.enumerate(){
        align(center,text(size:10pt,[#super(numbering("a",i+1)) #x]))
        parbreak()
      }
      for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
        align(center,text(size:10pt,link("mailto:"+a.email,a.email)))
        parbreak()
      }
    }
    if has(s("abstract")){
      block(width:100%,above:17pt,below:3pt,align(center,strong[ABSTRACT]))
      block(width:100%,text(size:10pt,style:"italic",s("abstract")))
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:8pt,below:12pt,text(size:10pt,style:"italic",[*Keywords:* #meta.keywords_list.join(", ")]))
    }
  })
  // The current guide forbids ordinary hyphenation. Only a solid token
  // wider than a complete column gains invisible wrap opportunities.
  show regex("[A-Za-z0-9]{30,}"): token => context {
    if measure(token).width > 85.5mm {
      token.text.clusters().chunks(10).map(c=>c.join()).join(sym.zws)
    } else {token}
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  if named and (has(s("funding")) or has(s("acknowledgements"))){
    heading(numbering:none,[Acknowledgement])
    s("acknowledgements")
    s("funding")
  }
  if has(s("competing-interests")){heading(numbering:none,[Competing interests]);s("competing-interests")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",..n.pos()).]}else{numbering("A.1.",..n.pos())})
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
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[References])
    set text(size:10pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:3pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",hanging-indent:4mm,leading:2pt,entry-spacing:3pt)
  }
  if named and has(s("author-biography")){
    heading(numbering:none,[Biographies])
    s("author-biography")
  }
}
