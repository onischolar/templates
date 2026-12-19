#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let lead=6pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,y:25mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:lead,leading:lead,justify:true)
  let first(body,size:14pt,weight:"bold",font:hei)=align(center,{
    set par(first-line-indent:0pt,spacing:lead,leading:lead,justify:false)
    text(body,size:size,font:font,weight:weight)
  })
  let line(k,v)=grid(columns:(33mm,1fr),column-gutter:1mm,k,
    block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),v))
  if not meta.is_blind {
    align(center,image("wordmark.png",width:136mm))
    v(23mm)
    first([经济管理学院],size:36pt,weight:"regular")
    v(10mm)
    first([学生岗位实习报告],size:36pt,weight:"regular")
    v(24mm)
    {
      set text(size:16pt)
      set par(first-line-indent:0pt,spacing:11pt,leading:7pt,justify:false)
      line([二级学院：],[经济管理学院])
      line([专　　业：],m("major"))
      line([班　　级：],m("class_info"))
      line([实习周期：],m("period"))
      line([姓　　名：],[#names.map(x=>box(x)).join([、])　学号：#m("studentid")])
      line([指导教师：],[#m("advisor")　职称：#m("rank")])
    }
    if m("place_date")!="" {v(1fr);first(m("place_date"),size:16pt,font:song,weight:"regular")}
    pagebreak()
  }
  let body-box(c)=block(width:100%,inset:8pt,stroke:.5pt,breakable:true,c)
  if not meta.is_blind and (m("firm")!="" or "business-profile" in slots or "business-organization" in slots) {
    first([一、企业资料]);v(10pt)
    {
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      table(columns:(35mm,1fr),stroke:.5pt,inset:7pt,
        [企业名称],m("firm"),[统一社会信用代码],m("registry"),
        [联系人], [#m("liaison")　电话：#m("phone")],
        [经营地址],m("address"),[所属行业],[#m("industry")　成立日期：#m("established")],
        [经营范围],m("scope"))
      if "business-profile" in slots {body-box([企业发展简介 #parbreak() #slots.at("business-profile")])}
      if "business-organization" in slots {body-box([主要组织架构 #parbreak() #slots.at("business-organization")])}
    }
    pagebreak(weak:true)
  }
  if not meta.is_blind and m("records_pdf")!="" {
    oni-embed-pdf-pages(m("records_pdf"))
    pagebreak(weak:true)
  }
  if m("placement")!="" or m("role")!="" or ("task-list" in slots and not meta.is_blind) {
    first([三、实习概况]);v(10pt)
    table(columns:(35mm,1fr),stroke:.5pt,inset:7pt,[实习岗位],m("placement"),[岗位职责内容],m("role"))
    if not meta.is_blind and "task-list" in slots {slots.at("task-list")}
    pagebreak(weak:true)
  }
  if not meta.is_blind and "work-log" in slots {
    first([四、实习报告]);v(10pt)
    body-box(slots.at("work-log"))
    pagebreak(weak:true)
  }
  first([五、专题报告]);v(10pt)
  first(meta.title,size:14pt,font:song)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold",size:12pt)
  show heading: set block(above:lead,below:lead)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
  body-box(slots.body)
  if "reflections" in slots {
    pagebreak(weak:true);first([六、实习感想]);v(10pt);slots.reflections
  }
  if slots.bibliography not in (none,[]) {
    first([参考文献]);render-bib(slots.bibliography)
  }
  if not meta.is_blind {
    for field in ("enterprise_pdf","school_pdf") {
      if m(field)!="" {pagebreak(weak:true);oni-embed-pdf-pages(m(field))}
    }
  }
}
