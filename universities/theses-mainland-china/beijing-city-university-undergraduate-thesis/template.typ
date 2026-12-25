#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:35mm,right:25mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let science=g("discipline_style")=="science"
  let by-chapter=g("chapter_numbering")==true
  let intro-numbered=g("intro_numbering")==true
  let centered(t,size:16pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))（续）],size:10.5pt)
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
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let field(t)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),centered(t,size:14pt))
  page(paper:"a4",margin:(top:60mm,bottom:55mm,left:50mm,right:40mm),header:none,footer:none,numbering:none,{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(left,image("wordmark.jpeg",width:194.5pt,alt:"北京城市学院校徽及校名"))
    v(12mm)
    centered([毕业设计（论文）与综合训练],size:22pt,bold:true)
    v(23mm)
    centered(meta.title,size:16pt,bold:true)
    if not meta.is_blind{
      v(14mm)
      grid(columns:(30mm,1fr),row-gutter:9pt,align:left+top,
        [学生姓名：],field(candidate),
        [学　　号：],field(g("student_id")),
        [班　　级：],field(g("class_name")),
        [专　　业：],field(g("major")),
        [学　　部：],field(g("department")),
        [指导教师：],field(g("supervisor")))
    }
    v(1fr)
    centered(g("date"),size:16pt)
  })
  if work or has("abstract") or has("abstract-en") or g("title_en")!=""{
    page(paper:"a4",margin:(top:55mm,bottom:50mm,left:46mm,right:36mm),header:none,footer:none,numbering:none,{
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
      centered(meta.title,size:18pt)
      v(12mm)
      centered(g("title_en"),size:18pt,font:latin-serif)
      v(22mm)
      if not meta.is_blind{
        grid(columns:(16mm,1fr,15mm,1fr,15mm,1fr),row-gutter:9pt,align:left+top,
          [学生：],field(candidate),[班级：],field(g("class_name")),[学号：],field(g("student_id")))
        v(9pt)
        grid(columns:(16mm,1fr,16mm,1fr),row-gutter:9pt,align:left+top,
          [学部：],field(g("department")),[专业：],field(g("major")),
          [导师：],field(g("supervisor")),[职称：],field(g("supervisor_rank")))
        v(9pt)
        grid(columns:(29mm,1fr),align:left+top,[工作单位：],field(g("workplace")))
        v(10mm)
        centered([完成时间：自 #g("study_from")],size:14pt)
        centered([至 #g("study_to")],size:14pt)
      }
    })
  }
  if not meta.is_blind and has("declaration"){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([原创性声明],size:16pt,bold:true)
      v(20pt)
      s("declaration")
    })
  }
  let folio(fmt)=context centered(numbering(fmt,counter(page).get().first()),size:10.5pt,font:latin-serif)
  let sect(t,size:14pt,font:zh-serif,listed:false)={
    show heading:it=>block(sticky:true,above:20pt,below:20pt,centered(it.body,size:size,font:font,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract"){
    set page(..paper,header:none,footer:none,numbering:none)
    sect([摘　要])
    s("abstract")
    if meta.keywords_list.len()>0{v(28pt);block({set par(first-line-indent:0pt);text([关键词：],size:14pt,weight:"bold");meta.keywords_list.join("；")})}
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    set page(..paper,header:none,footer:none,numbering:none)
    set text(font:latin-serif,lang:"en")
    sect([Abstract],font:latin-serif)
    s("abstract-en")
    if meta.keywords_en_list.len()>0{v(28pt);block({set par(first-line-indent:0pt);text([Keywords: ],size:14pt,weight:"bold");meta.keywords_en_list.join("; ")})}
    pagebreak(weak:true)
  }
  if heads{
    set page(..paper,header:none,footer:folio("I"),numbering:"I")
    counter(page).update(1)
    sect([目　录],size:15pt,font:zh-sans)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:1em)
    pagebreak(weak:true)
  }
  set page(..paper,header:if work{centered([北京城市学院#(if g("cohort")!=""{str(g("cohort"))+"届"}else{""})毕业设计（论文）与综合训练],size:10.5pt)}else{none},footer:if work{folio("1")}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  let fmt(..ns)={
    let nums=ns.pos()
    let n=nums.last()
    if science{numbering("1.1",..nums)}
    else if nums.len()==1{numbering("一、",n)}
    else if nums.len()==2{numbering("（一）",n)}
    else if nums.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  }
  set heading(numbering:fmt)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:20pt,below:20pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  show heading.where(level:4):set block(inset:(left:2em))
  show heading.where(level:4):set text(weight:"regular")
  let num(n)=if by-chapter{[#counter(heading).get().first().#n]}else{str(n)}
  show figure.where(kind:image):set figure(supplement:[图],numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:x=>[（#num(x)）],number-align:right)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  let numeric=g("style") in (none,"","chinese-gb7714-2005-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let excluded=false
  for x in body{
    if x==none{continue}
    if x.func()==heading{
      if x.at("depth",default:1)==1{
        excluded=not intro-numbered and x.body in ([引言],[绪论],[结论],[结语])
        if by-chapter and not excluded{reset()}
      }
      if excluded{
        set heading(numbering:none)
        x
      }else{x}
    }else{x}
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if not meta.is_blind and has("acknowledgements"){end([致　谢]);s("acknowledgements")}
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:x=>[（#app-num(x)）])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
}
