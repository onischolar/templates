#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let english=meta.lang.starts-with("en")
  let paper=(paper:"a4",margin:(top:35mm,bottom:35mm,x:30mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let centered(t,size:16pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))#(if english{" (continued)"}else{"（续）"})],size:10.5pt)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:7pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:7pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let under(t)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:4pt),align(left,t))
  page(..paper,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    v(15mm)
    centered([山东协和学院],size:24pt,font:zh-sans,bold:true)
    v(13mm)
    centered([本科毕业论文（设计）],size:24pt,bold:true)
    v(23mm)
    centered(meta.title,size:20pt,font:zh-sans,bold:true)
    v(18mm)
    if not meta.is_blind{
      grid(columns:(33mm,1fr),row-gutter:9pt,align:left+top,
        [学生姓名：],under(candidate),[学　　号：],under(g("student_id")),[学　　院：],under(g("department")),[专　　业：],under(g("major")),[班　　级：],under(g("class_name")),[指导教师：],under(g("supervisor")),
        ..if g("co_supervisor")!=""{([校外导师：],under(g("co_supervisor")))}else{()})
    }
    v(1fr)
    centered(g("date"),size:16pt)
  })
  if not meta.is_blind and has("declaration"){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([毕业论文诚信声明书],size:16pt,font:zh-sans,bold:true)
      v(18pt)
      s("declaration")
      v(24pt)
      align(left,[作者签名：　　　　　　　　　日期：　　　　　])
      align(left,[指导教师签名：　　　　　　　日期：　　　　　])
    })
  }
  if not meta.is_blind and has("authorization"){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([毕业论文版权使用授权声明书],size:16pt,font:zh-sans,bold:true)
      v(18pt)
      s("authorization")
      v(24pt)
      align(left,[作者签名：　　　　　　　　　日期：　　　　　])
      align(left,[指导教师签名：　　　　　　　日期：　　　　　])
    })
  }
  let running(t)={centered(t,size:10.5pt);v(2pt);line(length:100%,stroke:.5pt)}
  let folio(fmt)=context centered(numbering(fmt,counter(page).get().first()),size:10.5pt)
  let section(t,listed:true,font:zh-sans)={
    show heading:it=>block(sticky:true,above:6pt,below:18pt,centered(it.body,size:16pt,font:font,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract") or has("abstract-en"){
    set page(..paper,header:running(if has("abstract"){[摘要]}else{[Abstract]}),header-ascent:20mm,footer:folio("I"),footer-descent:17.5mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      section([摘　要],listed:false)
      s("abstract")
      if meta.keywords_list.len()>0{v(6pt);block({set par(first-line-indent:0pt);strong([关键词：]);meta.keywords_list.join("；")})}
      if has("abstract-en"){pagebreak(weak:true)}
    }
    if has("abstract-en"){
      set page(..paper,header:running([Abstract]),header-ascent:20mm,footer:folio("I"),footer-descent:17.5mm,numbering:"I")
      set text(font:latin-serif,lang:"en")
      if g("title_en")!=""{centered(g("title_en"),size:15pt,font:latin-serif,bold:true)}
      section([Abstract],listed:false,font:latin-serif)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(6pt);block({set par(first-line-indent:0pt);strong([Keywords: ]);meta.keywords_en_list.join("; ")})}
    }
  }
  if heads{
    pagebreak(weak:true)
    set page(..paper,header:running([目录]),header-ascent:20mm,footer:folio("I"),footer-descent:17.5mm,numbering:"I")
    counter(page).update(1)
    section(if english{[Contents]}else{[目　录]},listed:false)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:1em)
  }
  if work{pagebreak(weak:true)}
  set page(..paper,header:if work{running([山东协和学院本科毕业论文（设计）])}else{none},header-ascent:20mm,footer:if work{folio("1")}else{none},footer-descent:17.5mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:12pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:14pt)
  let n(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[图]},numbering:n,gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:n,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:x=>[(#n(x))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{reset()}
    x
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("notes"){end([注释]);s("notes")}
  if has("bibliography"){
    end(if english{[References]}else{[参考文献]})
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    set page(..paper,header:none,footer:none,numbering:none)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#(if english{"Appendix"}else{"附录"}) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:x=>[(#app-num(x))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end(if english{[Acknowledgements]}else{[致谢]});s("acknowledgements")}
}
