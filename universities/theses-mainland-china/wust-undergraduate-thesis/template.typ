#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let arts=m("discipline")=="humanities"
  let medical=m("discipline")=="medicine"
  let design=m("document_type")=="design"
  let degree=if design{"本科毕业设计"}else{"本科毕业论文"}
  let title=m("title")
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let sheet=(paper:"a4",margin:25mm)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centerline(body,size:16pt,font:zh-strong,weight:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(center,text(font:font,size:size,weight:weight,body))
  })
  let hdr=centerline("武汉科技大学"+degree,size:16pt,font:zh-kai)
  let folio(style)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(style)))
  set footnote(numbering:if arts{page-footnotes("①")}else{"1"})
  set footnote.entry(indent:0pt) if arts
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  // The school specifies its own heavier three-line table weights.
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:.75pt)},inset:4pt,align:left+top)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:1.5pt),it))
  page(paper:"a4",margin:(top:25mm,bottom:25mm,x:17mm),header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    v(if design{2mm}else{8mm})
    align(center,image("assets/wordmark.jpg",width:186.15pt,alt:"武汉科技大学校名"))
    v(6mm)
    centerline(degree,size:40pt,font:zh-kai,weight:"bold")
    v(26mm)
    grid(columns:(26mm,1fr),column-gutter:4pt,align:left+horizon,
      text(font:zh-kai,size:26pt,[题目：]),
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),centerline(title,size:26pt,font:zh-kai)),
    )
    v(1fr)
    align(center,block(width:88mm,{
      set text(font:zh-serif,size:14pt)
      let field(val)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:2pt),align(left,val))
      grid(columns:(auto,1fr),column-gutter:4pt,row-gutter:16pt,align:left+top,
        [学　　院：],field(m("department")),
        [专　　业：],field(m("major")),
        [学　　号：],field(text(font:latin-serif,private("student_id"))),
        [学生姓名：],field(candidate),
        [指导教师：],field(private("supervisor")),
        [日　　期：],field(m("date")),
      )
    }))
    v(if design{18mm}else{10mm})
  })
  if has("abstract") or has("abstract-en") or chapters{
    set page(..sheet,header:hdr,header-ascent:2mm,numbering:"I",footer:folio("I"),footer-descent:5mm)
    counter(page).update(1)
    if has("abstract"){
      v(12pt)
      centerline([摘　　要],size:18pt)
      v(12pt)
      {
        set text(size:12pt,font:zh-serif)
        set par(first-line-indent:(amount:2em,all:true),leading:8.6pt,spacing:8.6pt)
        s("abstract")
        if meta.keywords_list.len()>0{
          v(12pt)
          block(width:100%,{
            set par(first-line-indent:0pt,leading:8.6pt,spacing:8.6pt)
            [#text(size:14pt,font:zh-strong)[关键词：]#meta.keywords_list.join("；")]
          })
        }
      }
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      v(12pt)
      centerline([Abstract],size:18pt,font:latin-serif,weight:"bold")
      v(12pt)
      {
        set text(size:12pt,font:latin-serif)
        set par(first-line-indent:(amount:2em,all:true),leading:8.6pt,spacing:8.6pt)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{
          v(12pt)
          block(width:100%,{
            set par(first-line-indent:0pt,leading:8.6pt,spacing:8.6pt)
            [#text(size:14pt,weight:"bold")[Key words: ]#meta.keywords_en_list.join(";  ")]
          })
        }
      }
      pagebreak(weak:true)
    }
    if chapters{
      v(6pt)
      centerline([目　录],size:16pt)
      v(12pt)
      show outline.entry:e=>{
        set text(font:zh-strong,size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        block(width:100%,above:if e.level==1{5pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:2em)
      pagebreak(weak:true)
    }
  }
  if has("symbols"){
    set page(..sheet,header:hdr,header-ascent:2mm,numbering:"I",footer:folio("I"),footer-descent:5mm)
    centerline([符号说明],size:16pt)
    s("symbols")
    pagebreak(weak:true)
  }
  if work or has("bibliography") or has("appendix") or has("acknowledgements") or (medical and (has("review") or has("review-bibliography"))){
    if m("print_sides")=="double"{pagebreak(to:"odd",weak:true)}
    set page(..sheet,header:hdr,header-ascent:2mm,numbering:"1",footer:folio("1"),footer-descent:5mm)
    counter(page).update(1)
    v(6pt)
    let hn(..ns)={
      let n=ns.pos()
      if not arts{numbering("1.1",..n)}
      else if n.len()==1{numbering("一、",n.last())}
      else if n.len()==2{numbering("（一）",n.last())}
      else if n.len()==3{numbering("1．",n.last())}
      else if n.len()==4{numbering("（1）",n.last())}
      else if n.len()==5{numbering("①",n.last())}
      else{numbering("(1)",n.last())}
    }
    set heading(numbering:hn)
    show heading:set text(font:zh-strong,size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:12pt,below:8pt)
    show heading.where(level:2):set text(size:15pt)
    show heading.where(level:3):set text(size:14pt)
    show heading:it=>block(width:100%,sticky:true,inset:(left:if arts{2em}else{0pt}),{
      if it.numbering!=none{
        counter(heading).display(it.numbering)
        if not arts{h(2em)}
      }
      it.body
    })
    let num(n)=numbering("1.1",counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(supplement:[图],numbering:num,gap:6pt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    show table.cell:set text(size:10.5pt)
    set math.equation(numbering:n=>[(#num(n))],number-align:right)
    show footnote.entry:set text(font:zh-serif,size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let head-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(head-text).join()}else if c.has("body"){head-text(c.body)}else{""}
    let intro=false
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        let name=head-text(x.body)
        intro=name in ("绪论","前言","序言")
        if intro or name in ("结论","结束语"){
          show heading.where(level:1):set heading(numbering:none)
          x
        }else{
          reset()
          x
        }
      }else if intro and x.func()==heading{
        show heading:set heading(numbering:none)
        x
      }else{x}
    }
    let endhead(t)={
      pagebreak(weak:true)
      show heading:it=>centerline(it.body,size:16pt)
      heading(t,numbering:none,outlined:true)
      v(12pt)
    }
    if has("bibliography"){
      endhead([参考文献])
      render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
    }
    if not meta.is_blind and has("acknowledgements"){
      endhead([致谢])
      s("acknowledgements")
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[附录 #numbering("A",n.first())]}else{[附#numbering("A1.1",..n)]}
      })
      let appnum(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
      show figure.where(kind:image):set figure(numbering:appnum)
      show figure.where(kind:table):set figure(numbering:appnum)
      set math.equation(numbering:n=>[(#appnum(n))])
      let ap=seq(s("appendix"))
      let first=true
      reset()
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附录],numbering:none,outlined:true)}
      for x in ap{
        if x.func()==heading and x.at("depth",default:1)==1{
          if not first{pagebreak(weak:true)}
          first=false
          reset()
        }
        x
      }
    }
    if medical and has("review"){
      endhead([综述])
      s("review")
    }
    if medical and has("review-bibliography"){
      endhead([综述参考文献])
      s("review-bibliography")
    }
  }

  if (not medical) and ("review", "review-bibliography",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "zh" { "综述及综述参考文献不在当前学科版式中，请切换“学科－医学”查看。" } else { "The review and its references are for the medical format. Choose Medicine under Discipline to review them." }))
  }
}
