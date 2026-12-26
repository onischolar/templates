#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let degree=if doc {"博士"}else{"碩士"}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let title=m("title")
  let private(k)=if meta.is_blind {""}else{m(k)}
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.7mm))
  let font=zh-kai
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(body,size:14pt,face:font,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,body))
  })
  let odd-break()={
    [#metadata(none) <ntou-odd-end>]
    pagebreak(to:"odd",weak:true)
  }
  let foot(style)=context {
    let current=here().page()
    let blank=query(<ntou-odd-end>).any(e=>calc.odd(e.location().page()) and current==e.location().page()+1)
    if not blank{align(center,counter(page).display(style))}
  }
  let mark=align(center+horizon,pdf.artifact(image("assets/watermark.jpg",width:415.5pt,alt:"國立臺灣海洋大學書名頁浮水印")))
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt)
  page(..sheet,numbering:none,header:none,footer:none,background:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    v(8mm)
    centered([國立臺灣海洋大學],size:37pt,weight:"regular")
    v(8mm)
    centered(m("department"),size:28pt,weight:"regular")
    v(7mm)
    centered(degree+"學位論文",size:28pt,weight:"regular")
    v(20mm)
    centered([指導教授：#private("supervisor")],size:24pt,weight:"regular")
    v(22mm)
    centered(title,size:24pt,weight:"regular")
    if m("title_en")!=""{
      v(9pt)
      centered(m("title_en"),size:24pt,face:latin-serif,weight:"regular")
    }
    v(1fr)
    centered([研究生：#candidate 撰],size:24pt,weight:"regular")
    v(8pt)
    centered([中華民國 #m("date")],size:24pt,weight:"regular")
    v(25mm)
  })
  if m("title_en")!="" or candidate!="" or chapters or has("abstract") or has("abstract-en"){
    page(..sheet,numbering:none,header:none,footer:none,background:none,[])
    page(..sheet,numbering:none,header:none,footer:none,background:mark,{
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
      centered(title,size:18pt,weight:"regular")
      if m("title_en")!=""{
        v(14mm)
        centered(m("title_en"),size:18pt,face:latin-serif,weight:"regular")
      }
      v(12mm)
      grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,row-gutter:9pt,align:left+top,
        [研 究 生：],candidate,[Student:],private("author_en"),
        [指導教授：],private("supervisor"),[Advisor:],private("supervisor_en"),
      )
      v(15mm)
      centered([國 立 臺 灣 海 洋 大 學],size:14pt,weight:"regular")
      centered(m("department"),size:14pt,weight:"regular")
      centered(degree+"論文",size:14pt,weight:"regular")
      v(10mm)
      {
        set text(font:latin-serif,size:12pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
        align(center,{
          if doc {[A Dissertation]}else{[A Thesis]}
          linebreak()
          if m("department_en")!=""{[Submitted to #m("department_en")];linebreak()}
          if m("college_en")!=""{m("college_en");linebreak()}
          [National Taiwan Ocean University]
          linebreak()
          [in partial fulfillment of the requirements]
          linebreak()
          [for the Degree of]
          linebreak()
          if m("degree_en")!=""{m("degree_en")}else{if doc {"Doctor"}else{"Master"}}
          if m("department_en")!=""{linebreak();[in];linebreak();m("department_en")}
          if m("date_en")!=""{linebreak();m("date_en")}
          linebreak()
          [Keelung, Taiwan, Republic of China]
        })
      }
      v(1fr)
      centered([中華民國 #m("date")],size:14pt,weight:"regular")
      v(10mm)
    })
  }
  if not meta.is_blind and (candidate!="" or has("approval")){
    page(..sheet,numbering:none,header:none,footer:none,background:none,{
      set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
      v(10mm)
      centered([國立臺灣海洋大學　#m("department")],size:24pt)
      v(9mm)
      centered([#candidate 君之#degree 學位論文],size:24pt)
      v(7mm)
      centered([經 考 試 及 格 特 此 證 明],size:24pt)
      v(20mm)
      if has("approval"){s("approval")}else{
        let members=m("committee").replace("；",";").split(";").filter(x=>x!="")
        let signature(n)=block(width:100%,{
          set text(size:14pt)
          n
          v(19pt)
          line(length:100%,stroke:.5pt)
        })
        set text(size:18pt)
        grid(columns:(auto,1fr,auto),column-gutter:6pt,row-gutter:10pt,align:left+bottom,
          [考試委員：],signature(members.first(default:"")),[教授],
          ..range(1,calc.max(9,members.len())).map(i=>([],signature(members.at(i,default:"")),[])).flatten(),
          [指導教授：],signature(private("supervisor")),[],
        )
        v(7mm)
        centered([中華民國 #m("defense_date")],size:18pt,weight:"regular")
      }
    })
  }
  if has("abstract") or has("abstract-en") or chapters or has("symbols"){
    pagebreak(to:"odd",weak:true)
    set page(..sheet,numbering:"I",number-align:center+bottom,footer:foot("I"),footer-descent:8mm,header:none,background:none)
    counter(page).update(1)
    let fronthead(t,listed:true)={
      show heading:it=>centered(it.body)
      heading(t,numbering:none,outlined:listed)
      v(12pt)
    }
    let next()=odd-break()
    if has("abstract"){
      fronthead([摘要])
      s("abstract")
      if meta.keywords_list.len()>0{
        parbreak()
        v(8pt)
        [關鍵詞：#meta.keywords_list.join("、")。]
      }
      next()
    }
    if has("abstract-en"){
      {
        show heading:it=>centered(it.body,face:latin-serif)
        heading([Abstract],numbering:none,outlined:true)
      }
      v(12pt)
      {
        set text(font:latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{
          parbreak()
          v(8pt)
          [Keywords: #meta.keywords_en_list.join(", ").]
        }
      }
      next()
    }
    if chapters{
      fronthead([目次])
      show outline.entry:e=>{
        set text(font:font,size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        block(width:100%,above:if e.level==1{5pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      next()
    }
    context {
      if query(figure.where(kind:image)).len()>0{
        fronthead([圖次])
        outline(title:none,target:figure.where(kind:image))
        next()
      }
      if query(figure.where(kind:table)).len()>0{
        fronthead([表次])
        outline(title:none,target:figure.where(kind:table))
        next()
      }
    }
    if has("symbols"){
      fronthead([詞彙或特殊符號說明])
      s("symbols")
      next()
    }
  }
  if work or has("bibliography") or has("appendix") or has("acknowledgements"){
    pagebreak(to:"odd",weak:true)
    set page(..sheet,numbering:"1",number-align:center+bottom,footer:foot("1"),footer-descent:8mm,header:none,background:none)
    counter(page).update(1)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
    })
    show heading:set text(font:font,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set align(center)
    show figure.where(kind:image):set figure(supplement:[圖],numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:font,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set text(font:zh-serif,size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first{odd-break()}
        first=false
      }
      x
    }
    let endhead(t)={
      odd-break()
      show heading:it=>centered(it.body)
      heading(t,numbering:none,outlined:true)
      v(12pt)
    }
    if has("bibliography"){
      endhead([參考文獻])
      render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:3pt)
    }
    if has("appendix"){
      odd-break()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[附錄 #numbering("A",n.first())]}else{numbering("A.1",..n)}
      })
      let ap=seq(s("appendix"))
      let first=true
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附錄],numbering:none,outlined:true)}
      for x in ap{
        if x.func()==heading and x.at("depth",default:1)==1{
          if not first{odd-break()}
          first=false
        }
        x
      }
    }
    if not meta.is_blind and has("acknowledgements"){
      endhead([謝誌])
      s("acknowledgements")
    }
  }
}
