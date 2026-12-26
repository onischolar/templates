#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let present(k)=s(k) not in (none,[],[ ])
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let title=m("title")
  let cont(page,last)=if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none{[续表 #numbering(t.numbering,..t.counter.at(t.location()))]}
  }}
  show: oni-academic-defaults.with(continued:cont)
  set document(title:title,author:names)
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))
  set page(..paper,numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3pt,spacing:3pt)
  let center-title(t,size:14pt,face:zh-sans,above:9pt,below:9pt)=block(width:100%,above:above,below:below,sticky:true,{
    set text(font:face,size:size,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:size*.25,spacing:size*.25)
    align(center,t)
  })
  if not meta.is_blind{
    {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      align(center,{
        v(26mm)
        text(font:zh-kai,size:28pt,weight:"bold")[江苏海洋大学]
        v(22mm)
        text(font:zh-sans,size:26pt,weight:"bold")[本 科 毕 业 设 计（论 文）]
        v(20mm)
        block(width:100%,{
          set text(font:zh-kai,size:22pt,weight:"bold")
          title
        })
        if m("title_en")!=""{
          v(5mm)
          block(width:100%,text(font:latin-serif,size:22pt,weight:"bold",m("title_en")))
        }
        v(1fr)
        block(width:132mm,{
          set text(font:zh-kai,size:14pt)
          let field(v)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),if v==""{box(height:14pt)}else{[#v]})
          grid(columns:(30mm,1fr,15mm,35mm),align:(left+top,left+top,left+top,left+top),
            row-gutter:9pt,column-gutter:2mm,
            [学　　院：],grid.cell(colspan:3,field(m("department"))),
            [专业班级：],grid.cell(colspan:3,field((m("major"),m("class_name")).filter(x=>x!="").join("　"))),
            [学生姓名：],field(names.join("、")),[学号：],field(m("student_id")),
            [指导教师：],grid.cell(colspan:3,field(m("supervisor"))),
          )
        })
        if m("date")!=""{v(18mm);text(font:zh-kai,size:14pt,m("date"))}
        v(16mm)
      })
    }
    pagebreak(weak:true)
    for (k,heading-name) in (("declaration",[原创性声明]),("authorization",[版权使用授权书])){
      if present(k){
        center-title(heading-name,size:16pt,above:18pt,below:18pt)
        s(k)
        v(28pt)
        align(right,[作者签名：#h(35mm) 日期：#h(25mm)])
        pagebreak(weak:true)
      }
    }
  }
  let abstract(lang)={
    let english=lang=="en"
    let k=if english{"abstract-en"}else{"abstract"}
    if present(k){
      if english and m("title_en")!=""{center-title(m("title_en"),face:latin-serif,above:14pt,below:14pt)}
      if not english and title!=""{center-title(title,above:14pt,below:14pt)}
      {
        set text(font:if english{latin-serif}else{zh-serif})
        set par(first-line-indent:0pt,justify:true)
        if english{[#strong[Abstract: ]#s(k)]}else{[#text(font:zh-sans,weight:"bold")[摘　要：]#s(k)]}
        let words=if english{meta.at("keywords_en_list",default:())}else{meta.keywords_list}
        if words.len()>0{
          v(12pt)
          if english{[#strong[Keywords: ]#words.join("; ")]}else{[#text(font:zh-sans,weight:"bold")[关键词：]#words.join("；")]}
        }
      }
      pagebreak(weak:true)
    }
  }
  for lang in (if m("foreign_major")=="foreign"{("en","zh")}else{("zh","en")}){abstract(lang)}
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if nodes(slots.body).any(x=>x.func()==heading) or present("bibliography") or present("appendix"){
    center-title([目　　录],above:28pt,below:14pt)
    {
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      outline(title:none,depth:2,indent:0pt)
    }
    pagebreak(weak:true)
  }
  set page(..paper,numbering:"1",number-align:center+bottom,
    header:align(center,text(font:zh-kai,size:10.5pt)[江苏海洋大学本科毕业设计（论文）]))
  counter(page).update(1)
  let number(..n)={
    let a=n.pos()
    if a.len()<=4{numbering("1.1.1.1",..a)}
    else if a.len()==5{if a.last()<=20{str.from-unicode(0x2474+a.last()-1)}else{numbering("（1）",a.last())}}
    else{numbering("①",a.last())}
  }
  set heading(numbering:number)
  show heading:h=>{
    if h.level==1{pagebreak(weak:true)}
    let fs=if h.level==1{15pt}else if h.level==2{14pt}else{12pt}
    set text(font:zh-sans,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:fs*.25,spacing:fs*.25)
    block(width:100%,sticky:true,above:if h.level==1{8pt}else{5pt},below:if h.level==1{8pt}else{5pt},
      if h.numbering==none{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:zh-kai,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if present("conclusion"){
    heading([结论与展望],numbering:none)
    s("conclusion")
  }
  if present("acknowledgements") and not meta.is_blind{
    heading([致　谢],numbering:none)
    s("acknowledgements")
  }
  if present("bibliography") or present("bib_manual"){
    heading([参考文献],numbering:none)
    {
      if slots.bib_entries.len()>0{
        if present("bib_manual"){s("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:3pt,entry-spacing:3pt)
      }else if present("bibliography"){
        render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt)
      }else if present("bib_manual"){s("bib_manual")}
    }
  }
  if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
}
