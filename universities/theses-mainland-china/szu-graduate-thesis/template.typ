#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(none,[续],[续]),repeat-caption:true,mark-first:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let kind=m("degree")
  let doctor=kind in ("academic-doctor","professional-doctor")
  let professional=kind in ("professional-master","professional-doctor")
  let degree=if doctor{"博士"}else{"硕士"}
  let arts=m("heading_style")=="humanities"
  let title=m("title")
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let sheet=(paper:"a4",margin:(x:3.17cm,y:2.54cm))
  set footnote(numbering:page-footnotes("①"))
  set footnote.entry(indent:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt)
  let centerline(c,size:16pt,font:zh-sans,weight:"bold",leading:6pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:font,size:size,weight:weight,c))
  })
  page(..sheet,numbering:none,header:none,footer:none,{
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:0pt)
    let field(v)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1.5pt),align(left,[#v]))
    {
      set text(font:zh-sans,size:12pt)
      grid(columns:(1fr,1fr),column-gutter:52pt,row-gutter:7pt,align:left+top,
        grid(columns:(auto,1fr),column-gutter:5pt,[分类号],field(m("classification"))),
        grid(columns:(auto,1fr),column-gutter:5pt,[学校代码],field([10590])),
        grid(columns:(auto,1fr),column-gutter:5pt,[U D C],field(m("udc"))),
        grid(columns:(auto,1fr),column-gutter:5pt,[密　级],field(m("confidentiality"))),
      )
    }
    v(100pt)
    centerline(degree+"学位论文",size:36pt)
    v(48pt)
    centerline(title,size:18pt,leading:12pt)
    v(1fr)
    align(center,block(width:84%,{
      set text(font:zh-serif,size:16pt)
      grid(columns:(144pt,1fr),column-gutter:12pt,row-gutter:20pt,align:left+top,
        [学位申请人姓名],field(candidate),
        [学位申请人学号],field(private("student_id")),
        if professional{[专业（领域）名称]}else{[专业名称]},field(m("major")),
        if professional{[学位类别]}else{[学科门类]},field(m("discipline")),
        [学院（部、研究院）],field(m("department")),
        [导师姓名],field(if professional{[#private("supervisor")　　#private("co_supervisor")]}else{private("supervisor")}),
      )
    }))
    v(1fr)
    centerline(m("date"),size:16pt,font:zh-serif,weight:"regular")
  })
  let front(t,listed:true,en:false)={
    show heading:it=>block(width:100%,above:24pt,below:18pt,sticky:true,centerline(it.body,size:16pt,font:if en{("Arial",)+latin-sans}else{zh-sans}))
    heading(t,numbering:none,outlined:listed)
  }
  if not meta.is_blind and (has("declaration") or has("authorization")){
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("declaration"){
        centerline([深圳大学],size:16pt)
        front([学位论文原创性声明],listed:false)
        s("declaration")
      }
      if has("authorization"){
        if has("declaration"){v(28pt)}
        centerline([深圳大学],size:16pt)
        front([学位论文使用授权说明],listed:false)
        s("authorization")
      }
    })
  }
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let work=slots.body not in (none,[],[ ])
  let chapters=seq(slots.body).any(x=>x.func()==heading)
  let hdr(c,en:false)=block(width:100%,{
    set text(font:if en{latin-serif}else{zh-serif},size:10.5pt)
    set par(justify:false,first-line-indent:0pt,leading:3.5pt,spacing:0pt)
    align(center,c)
    v(2pt)
    line(length:100%,stroke:1pt)
    v(1.5pt)
    line(length:100%,stroke:.5pt)
  })
  let folio(style)=context align(center,text(font:latin-serif,size:10.5pt,counter(page).display(style)))
  if has("abstract") or has("abstract-en") or chapters or has("symbols"){
    set page(..sheet,numbering:"I",footer:folio("I"),footer-descent:1.04cm,header-ascent:3mm)
    counter(page).update(1)
    if has("abstract"){
      set page(header:hdr(title))
      front([摘　要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(11pt);[#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("，")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(header:hdr(m("title_en"),en:true))
      front([ABSTRACT],en:true)
      {
        set text(font:latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{parbreak();v(11pt);[#strong[Key words:] #meta.keywords_en_list.join(", ")]}
      }
      pagebreak(weak:true)
    }
    if chapters{
      set page(header:none)
      front([目　录],listed:false)
      show outline.entry:it=>{
        set text(font:zh-serif,size:12pt,weight:if it.level==1{"bold"}else{"regular"})
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        block(width:100%,above:0pt,below:8pt,it)
      }
      outline(title:none,depth:3,indent:1em)
      if not meta.is_blind and (has("supervisor_review") or has("defense_decision")){
        set text(font:zh-serif,size:12pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if has("supervisor_review"){block(width:100%,above:0pt,below:8pt,[附：指导教师对研究生学位论文的学术评语])}
        if has("defense_decision"){block(width:100%,above:0pt,below:8pt,[#if has("supervisor_review"){h(2em)}else{[附：]}答辩委员会决议书])}
      }
      pagebreak(weak:true)
    }
    if has("symbols"){
      set page(header:hdr([符号和缩略语说明]))
      front([符号和缩略语说明])
      s("symbols")
      pagebreak(weak:true)
    }
  }
  let heading-num(..ns)={
    let n=ns.pos()
    if n.len()==1{[第#numbering("一",n.first())章#h(1em)]}else if arts{
      if n.len()==2{[第#numbering("一",n.last())节#h(1em)]}
      else if n.len()==3{[#numbering("一",n.last())、]}
      else if n.len()==4{[（#numbering("一",n.last())）]}
      else if n.len()==5{[#n.last().]}
      else{[(#n.last())]}
    }else{numbering("1.1",..n)}
  }
  let body-hdr=context{
    let p=here().page()
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=p).last(default:none)
    if h!=none{
      let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
      hdr([#n #h.body])
    }
  }
  let num(n)=numbering("1-1",counter(heading).get().first(),n)
  let appnum(n)=numbering("A-1",counter(heading).get().first(),n)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let content(c)={
    for x in seq(c){
      if x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  set heading(numbering:heading-num)
  show heading:set text(font:("Arial",)+zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:16pt)
  show heading.where(level:1):set block(above:24pt,below:18pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>{pagebreak(weak:true);upper(it)}
  show heading.where(level:2):set text(font:zh-sans,size:15pt)
  show heading.where(level:2):set block(above:24pt,below:6pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:5):set text(font:zh-serif,weight:"regular")
  show heading.where(level:6):set text(font:zh-serif,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)},inset:4pt,align:center+horizon)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:1.5pt),it))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#num(n))],number-align:right)
  if work or has("bibliography") or has("bib_manual") or has("appendix") or has("acknowledgements") or has("publications"){
    set page(..sheet,numbering:"1",footer:folio("1"),footer-descent:1.04cm,header:body-hdr,header-ascent:3mm)
    counter(page).update(1)
    content(slots.body)
    if has("bibliography") or has("bib_manual"){
      pagebreak(weak:true)
      set page(header:hdr([参考文献]))
      front([参　考　文　献])
      {
        set text(size:10.5pt)
        set par(first-line-indent:0pt,leading:10.5pt*.25,spacing:10.5pt*.25,justify:false)
        if has("bibliography"){s("bibliography")}else{s("bib_manual")}
      }
    }
    if has("appendix"){
      pagebreak(weak:true)
      set page(header:body-hdr)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
      })
      show figure.where(kind:image):set figure(numbering:appnum)
      show figure.where(kind:table):set figure(numbering:appnum)
      set math.equation(numbering:n=>[(#appnum(n))])
      if not seq(s("appendix")).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none)}
      content(s("appendix"))
    }
    if not meta.is_blind and has("acknowledgements"){
      pagebreak(weak:true)
      set page(header:hdr([致谢]))
      front([致　谢])
      s("acknowledgements")
    }
    if not meta.is_blind and has("publications"){
      pagebreak(weak:true)
      let h=[攻读#degree 学位期间的科研成果]
      set page(header:hdr(h))
      front(h)
      s("publications")
    }
  }
  if not meta.is_blind {
    for (k,t) in (("ai_declaration",[人工智能使用声明]),("supervisor_review",[指导教师对研究生学位论文的学术评语]),("defense_decision",[答辩委员会决议书])){
      if has(k){
        page(..sheet,numbering:none,header:none,footer:none,{
          front(t,listed:false)
          s(k)
        })
      }
    }
  }
}
