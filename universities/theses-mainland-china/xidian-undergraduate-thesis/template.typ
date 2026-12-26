#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let en=m("language")=="en"
  let title=m("title")
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let face=if en{latin-serif}else{zh-serif}
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,inside:40mm,outside:20mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let main=chunks.any(h=>h.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:16pt,f:zh-strong,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    align(center,text(font:f,size:size,weight:weight,c))
  })
  let plain(c)={if c==[ ]{" "}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}}
  let trim(c)=context {
    let t=plain(c)
    let tokens=if t.contains(" "){t.split(" ")}else{t.clusters()}
    let sep=if t.contains(" "){" "}else{""}
    let width=measure(text(font:zh-serif,size:10.5pt,hyphenate:false,t)).width
    if width<=102mm{t}else{
      let keep=""
      for token in tokens{
        let next=if keep==""{token}else{keep+sep+token}
        if measure(text(font:zh-serif,size:10.5pt,hyphenate:false,next+"…")).width>102mm{break}
        keep=next
      }
      keep+"…"
    }
  }
  let front-header= context {
    let current=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let odd=calc.odd(here().page())
    let first=query(<xdu-body-start>).first(default:none)
    let folio=if first==none{1}else{here().page()-first.location().page()+1}
    let caption=if odd and current!=none{
      if current.numbering==none{current.body}else{[#numbering(current.numbering,..counter(heading).at(current.location())) #current.body]}
    }else{[#title]}
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    set text(font:zh-serif,size:10.5pt,hyphenate:false)
    grid(columns:(20mm,1fr,20mm),align:(left,center,right),
      if not odd{text(size:9pt,str(folio))}else{[]},trim(caption),if odd{text(size:9pt,str(folio))}else{[]})
    v(2pt)
    line(length:100%,stroke:.75pt)
  }
  let pre-header(c,numbered:false)=context {
    let blank=query(<xdu-front-end>).any(x=>calc.odd(x.location().page()) and here().page()==x.location().page()+1)
    if blank{return}
    let odd=calc.odd(here().page())
    let first=query(<xdu-toc-start>).first(default:none)
    let folio=if first==none{1}else{calc.max(1,here().page()-first.location().page()+1)}
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    set text(font:zh-serif,size:10.5pt)
    grid(columns:(15mm,1fr,15mm),align:(left,center,right),
      if numbered and not odd{text(size:9pt,numbering("i",folio))}else{[]},c,if numbered and odd{text(size:9pt,numbering("i",folio))}else{[]})
    v(2pt)
    line(length:100%,stroke:.75pt)
  }
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  page(paper:"a4",margin:(x:25mm,y:20mm),header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(right,grid(columns:(auto,40mm),row-gutter:6pt,column-gutter:6pt,align:(left,center),
      text(font:zh-serif,size:12pt,weight:"bold")[班级],block(stroke:(bottom:.5pt),width:100%,text(font:zh-serif,size:12pt,weight:"bold",private("class_id"))),
      text(font:zh-serif,size:12pt,weight:"bold")[学号],block(stroke:(bottom:.5pt),width:100%,text(font:zh-serif,size:12pt,weight:"bold",private("student_id")))))
    v(18pt)
    align(center,image("assets/wordmark.png",width:205pt,alt:"西安电子科技大学校名"))
    v(46pt)
    centered([本科毕业设计论文],size:40pt,f:zh-strong,weight:"regular")
    v(32pt)
    align(center,image("assets/logo.png",width:120pt,alt:"西安电子科技大学校徽"))
    v(28pt)
    let field(content,f:zh-serif,size:15pt,weight:"regular")=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),align(center,text(font:f,size:size,weight:weight,content)))
    set text(font:zh-serif,size:15pt,weight:"bold")
    grid(columns:(if private("campus_supervisor")!=""{35mm}else{29mm},1fr),column-gutter:8pt,row-gutter:14pt,align:left+bottom,
      [题　目],field(title,f:zh-strong,size:16pt,weight:"bold"),
      [学　院],field(m("college")),
      [专　业],field(m("major")),
      [学生姓名],field(name),
      [导师姓名],field(private("supervisor")),
      ..if private("campus_supervisor")!=""{([院内导师姓名],field(private("campus_supervisor")))}else{()})
  })
  if not meta.is_blind and (name!="" or has("declaration")){
    page(..sheet,header:none,footer:none,numbering:none,{
      centered([毕业设计（论文）诚信声明书],size:16pt)
      v(20pt)
      if has("declaration"){s("declaration")}else{
        [本人声明：本人所提交的毕业论文《#title》是在指导教师指导下独立研究、写作的成果，论文中所引用他人的无论以何种方式发布的文字、研究成果，均在论文中加以说明；有关教师、同学和其他人员对本文的写作、修订提出过并为我在论文中加以采纳的意见、建议，均已在我的致谢辞中加以说明并深致谢意。]
        parbreak()
        [本论文和资料若有不实之处，本人承担一切相关责任。]
        v(32pt)
        align(left,[论文作者：#h(25mm)（签字）　时间：　　年　月　日])
        v(20pt)
        align(left,[指导教师已阅：#h(20mm)（签字）　时间：　　年　月　日])
      }
    })
  }
  let front=has("abstract") or has("abstract-en") or main
  if front{
    pagebreak(weak:true)
    set page(..sheet,numbering:none,header:none,footer:none,header-ascent:5mm)
    counter(page).update(1)
    if has("abstract"){
      set page(header:pre-header([摘要]))
      centered([摘　要])
      v(12pt)
      {set text(font:zh-serif);s("abstract")}
      if meta.keywords_list.len()>0{v(12pt);set par(first-line-indent:0pt);text(font:zh-strong,weight:"bold")[关键词：#meta.keywords_list.join("　　")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(header:pre-header([ABSTRACT]))
      centered([ABSTRACT],f:latin-serif)
      v(12pt)
      {set text(font:latin-serif);s("abstract-en");if meta.keywords_en_list.len()>0{v(12pt);set par(first-line-indent:0pt);strong([Key words: #meta.keywords_en_list.join("    ")])}}
      pagebreak(weak:true)
    }
    if main{
      set page(numbering:"i",header:pre-header(if en{[Contents]}else{[目录]},numbered:true))
      counter(page).update(1)
      [#metadata(none)<xdu-toc-start>]
      centered(if en{[Contents]}else{[目　录]},f:if en{latin-serif}else{zh-strong})
      v(12pt)
      show outline.entry:set text(font:face,size:12pt,weight:"regular")
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      show outline.entry:e=>block(width:100%,above:if e.level==1{6pt}else{0pt},below:0pt,e)
      outline(title:none,depth:4,indent:12pt)
      [#metadata(none)<xdu-front-end>]
      pagebreak(to:"odd",weak:true)
    }
  }
  if work or has("acknowledgements") or has("bibliography") or has("appendix"){
    set page(..sheet,numbering:"1",header-ascent:5mm,header:front-header,footer:none)
    counter(page).update(1)
    [#metadata(none)<xdu-body-start>]
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{if en{[Chapter #n.first()]}else{[第#numbering("一",n.first())章]}}else{numbering("1.1",..n)}})
    show heading:set text(font:face,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(font:if en{latin-serif}else{zh-strong},size:16pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:18pt,below:12pt)
    show heading.where(level:2):set text(font:face,size:14pt,weight:"regular")
    show heading.where(level:2):set align(center)
    let chapter-num=n=>[#counter(heading).get().first().#n]
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[图]},numbering:chapter-num,gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:chapter-num,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],number-align:right)
    show math.equation:set block(above:6pt,below:6pt)
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{if not first{pagebreak(weak:true)};reset();first=false}
      x
    }
    let last(c)={pagebreak(weak:true);heading(c,numbering:none,outlined:true)}
    if not meta.is_blind and has("acknowledgements"){last(if en{[Acknowledgements]}else{[致谢]});s("acknowledgements")}
    if has("bibliography"){last(if en{[References]}else{[参考文献]});render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#if en{[Appendix]}else{[附录]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let app-num=n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n]
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))-#n)])
      reset()
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(if en{[Appendix]}else{[附录]},numbering:none);s("appendix")}else{
        let initial=true
        for x in ap{
          if x.func()==heading and x.at("depth",default:1)==1{if not initial{pagebreak(weak:true)};reset();initial=false}
          x
        }
      }
    }
  }
}
