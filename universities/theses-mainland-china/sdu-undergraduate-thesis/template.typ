#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let english=g("heading_style")=="english" or meta.lang.starts-with("en")
  let humanities=g("heading_style")=="humanities" and not english
  let by-chapter=g("figure_scope")!="whole"
  let sheet=(paper:"a4",margin:(x:30mm,y:25mm))
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let parts=seq(slots.body)
  let heads=parts.any(x=>x!=none and x.func()==heading)
  let work=parts.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let serif=if english{latin-serif}else{zh-serif}
  let heading-font=if english{latin-serif}else{zh-sans}
  let c(t,size:18pt,font:zh-sans,bold:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let folio(fmt)=context c(numbering(fmt,counter(page).get().first()),size:9pt,font:latin-serif,bold:false)
  let continued=(page,last)=>if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none{
      align(right,block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
        text(if english{[Table #numbering(t.numbering,..t.counter.at(t.location())) (continued)]}else{[续表#numbering(t.numbering,..t.counter.at(t.location()))]},size:10.5pt,font:serif,weight:"bold")
      }))
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:8pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:8pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:serif,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if name==""{()}else{(name,)})
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  show footnote.entry:set text(size:9pt,font:serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    v(16mm)
    align(center,image("assets/sdu-wordmark.jpg",width:86mm,alt:"山东大学 Shandong University"))
    v(16mm)
    c([毕业论文（设计）],size:33pt,font:zh-sans,bold:false)
    v(20mm)
    c([论文（设计）题目：#meta.title],size:18pt,font:zh-sans)
    if g("title_en")!=""{v(9pt);c([Title: #g("title_en")],font:latin-serif,size:16pt)}
    if not meta.is_blind{
      v(21mm)
      let fields=(([姓　名],name),([学　号],g("student_id")),([学　院],g("department")),([专　业],g("major")),([年　级],g("cohort")),([指导教师],g("supervisor")))
      align(center,block(width:130mm,grid(columns:(31mm,1fr),column-gutter:4pt,row-gutter:13pt,align:(left+top,left+top),..fields.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt,x:2pt),v))).flatten())))
      v(1fr)
      c(g("date"),size:14pt,font:zh-serif,bold:false)
    }
  })
  if not meta.is_blind and has("score-sheet"){
    page(..sheet,header:none,footer:none,numbering:none,s("score-sheet"))
  }
  if has("abstract"){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(font:zh-serif,size:12pt)
      c([摘　　要])
      v(18pt)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(12pt)
        block({set par(first-line-indent:0pt);text([关键词：],font:zh-sans,weight:"bold");meta.keywords_list.join("；")})
      }
    })
  }
  if has("abstract-en"){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(lang:"en",font:latin-serif,size:12pt)
      c([ABSTRACT],font:latin-serif)
      v(18pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        v(12pt)
        block({set par(first-line-indent:0pt);strong([Key Words: ]);meta.keywords_en_list.join(", ")})
      }
    })
  }
  if heads{
    set page(..sheet,header:none,footer:folio("I"),footer-descent:5mm,numbering:"I")
    counter(page).update(1)
    c(if english{[CONTENTS]}else{[目　　录]},font:heading-font)
    v(18pt)
    show outline.entry:set text(font:serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:1em)
    next()
  }
  let head=block(width:100%,{
    c([山东大学本科毕业论文（设计）],size:9pt,font:zh-serif,bold:false)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  set page(..sheet,header:if work{head}else{none},header-ascent:6mm,footer:if work{folio("1")}else{none},footer-descent:5mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1)}
  let heading-num(..ns)={
    let n=ns.pos()
    let k=n.last()
    if humanities{
      if n.len()==1{[第#numbering("一",k)章]}
      else if n.len()==2{[第#numbering("一",k)节]}
      else if n.len()==3{numbering("一、",k)}
      else{numbering("（一）",k)}
    }else if english and n.len()==1{[Chapter #k]}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:heading-num)
  show heading:set text(font:heading-font,size:if english{13pt}else{12pt},weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:if english{15pt}else{16pt})
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:14.4pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  let figure-num(n)=if by-chapter{[#counter(heading).get().first().#n]}else{str(n)}
  let table-num(n)=if by-chapter{[#counter(heading).get().first()-#n]}else{str(n)}
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[图]},numbering:figure-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:table-num,gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:n=>[(#table-num(n))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  for x in parts{
    if x!=none and by-chapter and x.func()==heading and x.at("depth",default:1)==1{reset()}
    x
  }
  let end(t)={
    next()
    show heading:set text(font:heading-font,size:18pt,weight:"bold")
    show heading:set block(above:14.4pt,below:12pt,sticky:true)
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end(if english{[References]}else{[参考文献]})
    render-bib(slots.bibliography,size:10.5pt,leading:2pt,entry-spacing:2pt)
  }
  if not meta.is_blind and has("acknowledgements"){
    end(if english{[Acknowledgements]}else{[致　　谢]})
    s("acknowledgements")
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#if english{[Appendix]}else{[附录]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    show heading.where(level:1):set text(size:18pt)
    let app-figure(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    let app-table(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-figure)
    show figure.where(kind:table):set figure(numbering:app-table)
    set math.equation(numbering:n=>[(#app-table(n))])
    let ap=seq(s("appendix"))
    reset()
    if not ap.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(if english{[Appendix A]}else{[附　录 A]},numbering:none,outlined:true);counter(heading).update(1)}
    for x in ap{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if has("translation"){
    page(..sheet,header:none,footer:none,numbering:none,{
      c([译　　文])
      v(18pt)
      s("translation")
    })
  }
  if has("original-text"){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(font:latin-serif,lang:"en")
      c([Original Text],font:latin-serif)
      v(18pt)
      s("original-text")
    })
  }
  if meta.at("back_cover",default:false){page(..sheet,header:none,footer:none,numbering:none,[])}
}
