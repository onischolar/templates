#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let school=[湖南工程职业技术学院]
  let major=[建筑经济信息化管理]
  let br()=pagebreak(weak:true)
  let zh=latin-serif+zh-serif
  let ts(x,size:12pt,face:zh,bold:false)=text(x,font:face,size:size,weight:if bold{"bold"}else{"regular"})
  let bk(x,size:16pt)=ts(x,size:size,face:zh-sans,bold:true)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let c-mid(x)=align(center,flat(x))
  let lead=9.6pt
  let edge=(top:25.4mm,bottom:25.4mm,left:31.7mm,right:25mm)
  set document(title:title,author:names)
  set text(font:zh,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:edge,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      #v(24mm)
      #c-mid(bk(school,size:24pt))
      #v(15mm)
      #c-mid(bk([毕业设计],size:28pt))
      #v(15mm)
      #pad(x:10mm)[
        #for (key,val) in (
          ([题　目],title),([毕业设计类型],[□产品设计　□工艺设计　☑方案设计]),
          ([专业名称],major),([所属班级],m("class_group")),([学生姓名],names.join("、")),
          ([学生学号],m("student_id")),([指导老师（学校）],m("supervisor")),
          ([指导老师（企业）],m("company_supervisor")),
        ){
          grid(columns:(105pt,1fr),align:(left+top,center+top),ts(key,size:14pt),
            if key==[毕业设计类型]{c-mid(ts(val))}else{
              block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2.5pt),c-mid(ts(val,size:14pt)))
            })
          v(12pt)
        }
      ]
      #v(16mm)
      #c-mid(ts([湖南工程职业技术学院教务处 制],size:12pt))
    ]
    {
      let tn(x)=flat(ts(x,size:10.5pt))
      let full(x)=table.cell(colspan:3,tn(x))
      let row(x,y)=(tn(x),full(y))
      context {
      let form(pad-y)={
      c-mid(bk(school))
      v(9pt)
      c-mid(bk([#m("cohort")届毕业生毕业设计任务书]))
      v(16pt)
      table(
        columns:(88pt,1.2fr,98pt,1fr),inset:(x:8pt,y:pad-y),stroke:.5pt,
        tn([姓 名]),tn(names.join("、")),tn([学 号]),tn(m("student_id")),
        tn([专 业]),tn(major),tn([指导教师（校内、校外）]),tn([#m("supervisor") #m("company_supervisor")]),
        ..row([毕业设计题目],title),..row([成果类型],[☑方案设计类　□产品设计类　□工艺设计类]),
        ..row([目的],m("task_purpose")),..row([任务],m("task_work")),..row([要求],m("task_requirements")),
        ..row([预期成果及表现形式],m("task_outputs")),
        table.cell(colspan:4,tn([进度初步安排：])),
        tn([序号]),tn([工作内容]),table.cell(colspan:2,tn([时间安排])),
        ..(
          ([选题，设计任务书和方案确定，通过第一次检查],"time_topic"),
          ([完成毕业设计初稿，通过第二次检查],"time_draft"),
          ([修改并完善毕业设计，资料上传，通过第三次检查],"time_publish"),
          ([毕业设计答辩，资料装订与检查],"time_defence"),
        ).enumerate().map(((i,(a,k)))=>(tn(str(i + 1)),tn(a),table.cell(colspan:2,tn(m(k))))).flatten(),
        tn([教研室意见]),block(height:65pt,align(bottom,tn([签名（章）：#linebreak()年　月　日]))),
        tn([二级学院审核]),block(height:65pt,align(bottom,tn([签章：#linebreak()年　月　日]))),
      )
      }
      let width=210mm - 31.7mm - 25mm
      let available=297mm - 2*25.4mm
      let normal=measure(block(width:width,form(8pt))).height
      let compact=measure(block(width:width,form(4pt))).height
      let pad-y=if normal>available and normal>compact{4pt+4pt*calc.clamp((available - compact)/(normal - compact),0,1)}else{8pt}
      form(pad-y)
      }
      br()
    }
  }
  let start=<design-main-start>
  let end=<design-main-end>
  let dest=<design-heading>
  let span=(..ar)=>"1."+ar.pos().map(str).join(".")
  let position(e)=query(dest).find(q=>q.value==e.location())
  let fol(q)=q.location().page() - query(start).first().location().page()+1
  set heading(numbering:span)
  if m("toc",d:true)!=false{
    c-mid(bk([目　　录]))
    v(18pt)
    {
      show outline.entry:e=>context {
        let a=position(e.element)
        if a!=none{
          let level=e.element.level
          block(width:100%,above:0pt,below:8pt,flat(link(a.location(),[
            #h((level - 1)*24pt)#if e.element.numbering!=none{[#numbering(span,..counter(heading).at(e.element.location()))#h(.6em)]}
            #e.element.body#h(.35em)#box(width:1fr,repeat([.],gap:1pt))#h(.35em)#fol(a)
          ])))
        }
      }
      outline(title:none,depth:2)
    }
    br()
  }
  let range(p)={
    let a=query(start).first().location().page()
    let z=query(end).first().location().page()
    p>=a and p<=z
  }
  let header=context{
    if range(here().page()){
      place(top,dy:34pt,block(width:100%,c-mid(ts([#school#m("cohort")届#major 专业毕业设计],size:10.5pt))))
    }
  }
  let footer=context{
    if range(here().page()){
      let p=here().page() - query(start).first().location().page()+1
      place(bottom,dy:-39pt,block(width:100%,align(right,flat(ts(str(p),size:10.5pt)))))
    }
  }
  set page(header:header,footer:footer,header-ascent:0pt,footer-descent:0pt)
  [#metadata(none)<design-main-start>]
  c-mid(bk(title))
  v(18pt)
  show heading:it=>block(width:100%,above:9.6pt,below:9.6pt,sticky:true,flat(ts([
    #metadata(it.location())<design-heading>
    #if it.numbering!=none{context [#numbering(span,..counter(heading).at(it.location()))#h(.6em)]}
    #it.body
  ],size:14pt,bold:it.level<=3)))
  show: oni-figures.with(layout: parts => {
    let translated = if parts.translated != none {
      block(above: 3pt, align(center, text(size: 9pt, weight: "bold", parts.translated)))
    }
    if parts.above {
      parts.words
      parts.caption
      translated
      parts.body
    } else {
      parts.body
      parts.caption
      translated
    }
    if parts.note != none { block(above: 3pt, align(left, parts.note)) }
    parts.footnotes
  })
  let t=figure.where(kind:table)
  let p=figure.where(kind:image)
  show figure:set align(center)
  show t:set figure.caption(position:top)
  show t:set figure(supplement:[表])
  show p:set figure(supplement:[图])
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:9pt,weight:"bold")
  show p:f=>{
    show figure.caption:c=>flat(ts([图#context counter(p).at(f.location()).first()#c.body],size:9pt,bold:true))
    f
  }
  show t:f=>{
    show figure.caption:c=>{
      set text(font:zh,size:10.5pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false)
      let k=context [表#counter(t).at(f.location()).first()]
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),k,c.body,[])
    }
    f
  }
  set table(align:center+horizon,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  let body-rules=(x,y)=>.5pt
  show table:it=>{
    if it.stroke==body-rules{it}else{
      table(columns:it.columns,inset:it.inset,align:it.align,stroke:body-rules,
        table.hline(stroke:1.5pt),..it.children,table.hline(stroke:1.5pt),
      )
    }
  }
  s("body")
  [#metadata(none)<design-main-end>]
  set page(header:none,footer:none)
  if has(s("bibliography")){
    br()
    block(width:100%,sticky:true,flat(bk([参 考 文 献])))
    v(10pt)
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)
  }
  if has(s("appendix")){
    set heading(numbering:none,outlined:false)
    br()
    heading([附录],numbering:none)
    s("appendix")
  }
}
