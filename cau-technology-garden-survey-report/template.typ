#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let blind=meta.is_blind==true
  let people=if blind {()}else{meta.authors}
  let names=people.map(p=>p.name).join("、")
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x!=none and x!="" and x!=[]
  let year=field("year")
  let project=if filled(field("project")) {field("project")}else{meta.title}
  let school=if blind {""}else{field("school")}
  let team=if blind {""}else{field("team")}
  let photos=if blind {[]}else{slot("cover-photos")}
  let latin=latin-serif.slice(0,2)
  let song=latin+zh-serif
  let hei=latin+zh-sans
  let caption-gap=18pt
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:10.5pt,spacing:10.5pt,justify:true,first-line-indent:(amount:2em,all:true))
  let cover-field(label,value,size:18pt)={
    align(center,block(width:292pt,breakable:false,{
      set text(font:hei,size:18pt)
      set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:false)
      grid(columns:(102pt,1fr),align:left+top,strong(label),
        block(inset:(bottom:7pt),above:0pt,below:0pt,stroke:(bottom:.5pt),width:100%,
          if filled(value) {text(size:size,value)}else{box(height:size)}))
    }))
  }
  v(42pt)
  align(center,{
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
    text(font:hei,size:20pt,[#year 年“科技小院行”])
    v(14pt)
    text(font:hei,size:20pt,[大学生暑期联合社会实践活动])
    v(48pt)
    for (i,k) in ("调","研","报","告").enumerate() {
      if i>0 {v(19pt)}
      text(font:hei,size:26pt,k);parbreak()
    }
  })
  v(20pt)
  cover-field([项目名称：],project)
  v(8pt)
  cover-field([所在学校：],school)
  v(8pt)
  cover-field([作　　者：],names,size:14pt)
  v(14pt)
  align(center,text(font:hei,size:18pt,[#year 年 #field("month") 月]))
  pagebreak(weak:true)
  v(33pt)
  if filled(photos) {
    {
      show figure.where(kind:image):set figure(numbering:none)
      block(width:100%,stroke:.5pt,inset:6pt,align(center,photos))
    }
  } else {block(width:100%,height:305.65pt,stroke:.5pt,align(center+horizon,if blind {[]}else{[请插入实践小队合照 1–2 张]}))}
  pagebreak(weak:true)

  block(width:100%,stroke:(bottom:.5pt),inset:(bottom:8pt),above:0pt,
    text(font:hei,size:18pt,weight:"bold",meta.title))
  if filled(slot("abstract")) {v(12pt);slot("abstract")}
  if meta.keywords_list.len()>0 {parbreak();[关键词：#meta.keywords_list.join("；")]}
  v(1fr)
  if not blind {
    block(breakable:false,{
      [实践学校：#school];parbreak()
      [实践小队名称：#team];parbreak()
      [小队成员：#names]
    })
    v(1.65fr)
  }
  pagebreak(weak:true)

  counter(figure.where(kind:image)).update(0)
  set heading(numbering:"1.1")
  show heading:it=>{
    let size=(15pt,14pt,12pt,12pt).at(calc.min(it.level,4)-1)
    let label=if it.numbering!=none {[#counter(heading).display(it.numbering)#h(.3em)]}else{[]}
    block(width:100%,sticky:true,above:10.5pt,below:10.5pt,{
      set par(leading:.875*size,spacing:.875*size,first-line-indent:0pt)
      text(font:hei,size:size,label+it.body)
    })
  }
  set figure.caption(separator:h(.45em))
  show figure.caption: cap=>{
    // Style the caption element, not the note appended by the manuscript engine.
    show text:set text(font:hei,size:10.5pt)
    set par(leading:9.2pt,spacing:9.2pt,first-line-indent:0pt)
    cap
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table.cell:set align(center)
  show table:set text(font:song,size:12pt)
  show table:set par(leading:10.5pt,spacing:10.5pt,first-line-indent:0pt)
  show figure:it=>{
    // The prelude builds a note in an explicitly aligned block.
    show align:a=>{
      if a.alignment==left {
        align(center,{
          show text:set text(font:song,size:9pt)
          set par(leading:7.9pt,spacing:7.9pt,first-line-indent:0pt)
          a.body
        })
      } else {a}
    }
    it
  }
  show figure.where(kind:image):it=>block(above:caption-gap,below:caption-gap,it)
  show figure.where(kind:table):it=>context {
    let native=measure(it,width:210mm - 180pt)
    block(above:9pt,below:9pt,breakable:native.height+18pt>297mm - 144pt,it)
  }
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:1,numbering:none,[参考文献])
    render-bib(slots.bibliography)
  }
  if filled(slot("appendix")) {heading(level:1,numbering:none,[附录]);slot("appendix")}
}
