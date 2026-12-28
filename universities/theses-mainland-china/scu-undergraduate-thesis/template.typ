#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let children=seq(slots.body)
  let has-headings=children.any(x=>x!=none and x.func()==heading)
  let work=children.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let center-text(t,size:15pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{
    center-text(if last==1{[续表]}else{[续表#numbering("一",page)]},size:10.5pt,font:zh-sans,bold:true)
    v(6pt)
  }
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
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:zh-serif,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    [#text([表1],font:zh-fangsong,size:16pt)]
    v(12mm)
    align(center,image("assets/wordmark.jpg",width:73mm,alt:"四川大学"))
    v(18mm)
    center-text([本科生毕业论文（设计）],font:zh-serif,size:22pt,bold:true)
    v(12mm)
    align(center,image("assets/seal.png",width:38.1mm,alt:"四川大学校徽 Sichuan University 1896"))
    v(14mm)
    let field(val)=block(width:100%,inset:(x:3pt,bottom:3pt),stroke:(bottom:.5pt),align(left,val))
    set text(font:zh-fangsong,size:16pt)
    let rows=(([题　　目],meta.title),([学　　院],if meta.is_blind{""}else{g("department")}),([专　　业],g("major")),([学生姓名],names.join("，")),([学　　号],grid(columns:(1fr,auto,.7fr),column-gutter:5pt,align:(left+top,left+top,left+top),field(if meta.is_blind{""}else{g("student_id")}),[年级],field(g("cohort")))),([指导教师],if meta.is_blind{""}else{g("supervisor")}))
    align(center,block(width:139mm,grid(columns:(26mm,1fr),column-gutter:3mm,row-gutter:8pt,align:(left+top,left+top),..rows.map(((k,v))=>(k,if k==[学　　号]{v}else{field(v)})).flatten())))
    v(19mm)
    center-text([教务处制表],font:zh-fangsong,size:16pt)
    v(10mm)
    center-text(if g("date")!=""{g("date")}else{[年　　月　　日]},font:zh-fangsong,size:16pt)
  })
  let head=block(width:100%,{
    set text(size:10.5pt,font:zh-serif)
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:0pt,linebreaks:"optimized")
    let short=if g("running_title")==""{meta.title}else{g("running_title")}
    grid(columns:(auto,1fr),column-gutter:10pt,align:(left+top,right+top),if g("work_type")=="design"{[四川大学本科毕业设计]}else{[四川大学本科毕业论文]},short)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let footer(fmt)=context align(center,text(counter(page).display(fmt),size:10.5pt))
  if has-headings{
    set page(..sheet,header:head,header-ascent:7mm,footer:footer("I"),footer-descent:5mm,numbering:"I")
    counter(page).update(1)
    center-text([目　录],size:18pt,font:zh-sans,bold:true)
    v(20pt)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
    show outline.entry.where(level:2):set text(size:14pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:1em)
    next()
  }
  set page(..sheet,header:if work or has("abstract") or has("abstract-en"){head}else{none},header-ascent:7mm,footer:footer("1"),footer-descent:5mm,numbering:"1")
  if work or has("abstract") or has("abstract-en"){
    counter(page).update(1)
    center-text(meta.title,font:zh-sans,size:18pt,bold:true)
    v(20pt)
    if g("major")!=""{center-text([#g("major") 专业],font:zh-kai,size:14pt)}
    if not meta.is_blind and (names.len()>0 or g("supervisor")!=""){
      v(20pt)
      center-text([学生 #names.join("，") #h(1em) 指导教师 #g("supervisor")],font:zh-kai,size:14pt)
    }
    if has("abstract"){
      v(15pt)
      block(width:100%,inset:(right:21pt),{
        set text(font:zh-kai,size:10.5pt)
        set par(first-line-indent:(amount:4em,all:true),leading:9.5pt,spacing:9.5pt)
        [#text([摘要],weight:"bold") #s("abstract")]
        if meta.keywords_list.len()>0{
          parbreak()
          [#text([主题词],weight:"bold") #meta.keywords_list.join("；")]
        }
      })
    }
    if has("abstract-en"){
      v(20pt)
      center-text(g("title_en"),font:latin-serif,size:18pt,bold:true)
      if g("major_en")!=""{v(10pt);center-text(g("major_en"),font:latin-serif,size:14pt)}
      if not meta.is_blind and (g("author_en")!="" or g("supervisor_en")!=""){
        v(10pt)
        center-text([Student: #g("author_en") #h(1em) Supervisor: #g("supervisor_en")],font:latin-serif,size:14pt)
      }
      v(10pt)
      block(width:100%,inset:(right:21pt),{
        set text(font:latin-serif,size:10.5pt,lang:"en")
        set par(first-line-indent:(amount:4em,all:true),leading:9.5pt,spacing:9.5pt)
        [*Abstract* #s("abstract-en")]
        if meta.keywords_en_list.len()>0{parbreak();[*Keywords* #meta.keywords_en_list.join("; ")]}
      })
    }
    v(20pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-kai,weight:"regular",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,weight:"bold",size:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:20pt,below:20pt,sticky:true)
  show heading.where(level:2):set text(font:zh-serif,weight:"bold",size:14pt)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set block(above:20pt,below:8pt,sticky:true)
  show heading.where(level:4):set text(font:zh-serif,size:12pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,weight:"bold",size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  let numstyle=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric","china-national-standard-gb-t-7714-2025-numeric")
  let prev-heading=false
  for x in children{
    if x==none{continue}
    if x.func()==heading{
      if prev-heading{
        show heading:set block(above:0pt,below:8pt)
        x
      }else{x}
      prev-heading=true
    }else{
      x
      if x.func()==text and x.text.match(regex("\\S"))!=none{prev-heading=false}
    }
  }
  let end(t)={next();heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    show heading.where(level:1):set align(left)
    show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
    set text(font:zh-serif,size:10.5pt)
    set par(leading:9.5pt,spacing:9.5pt)
    let appnum(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>[(#appnum(n))])
    let parts=seq(s("appendix"))
    if not parts.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    let first=true
    for x in parts{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{if not first{next()};first=false;counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      x
    }
  }
  if not meta.is_blind{
    if has("acknowledgements"){
      end([致谢])
      set text(font:zh-kai,size:12pt)
      s("acknowledgements")
    }
    if has("declaration"){end([声明]);s("declaration")}
    if has("authorization"){end([学位论文使用授权书]);s("authorization")}
    if has("ai-disclosure"){end([人工智能工具使用声明]);s("ai-disclosure")}
  }
}
