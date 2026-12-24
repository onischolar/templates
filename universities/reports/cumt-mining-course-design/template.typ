#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let docname=[课程设计说明书]
  let n(..parts)={
    let p=parts.pos();let i=p.last()
    numbering("1.1",..p)
  }
  let section(label,data)=if data!=none{heading(level:1)[#label];data}
  let named-value(k)=if named{g(k)}else{""}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:18mm,left:25mm,right:20mm))
  set text(font:cn,size:12pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  let lead=10pt
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:n)
  show heading: set text(font:cn,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading.where(level:1): set text(font:hei,size:15pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(above:22pt,below:22pt)
  show heading.where(level:2): set text(font:hei,size:14pt,weight:"bold")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table: set text(size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  align(center,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(1fr,auto),align:(left,right),image("school-mark.png",width:170pt),
      table(columns:(30mm,33mm),stroke:.4pt,inset:(x:3pt,y:5pt),align:center,
      [成　绩],named-value("grade"),[评阅教师],named-value("reviewer"),[评阅日期],named-value("review_date")))
    v(.7fr)
    block(text(font:hei,size:30pt,weight:"bold",docname))
    v(.65fr)
    let data=(([课程名称：],g("course")),([设计名称：],meta.title),
      ([学　　院：],[矿业工程学院]),([姓　　名：],names.join("、")),
      ([学　　号：],named-value("student_no")),([年级专业：],g("programme")),
      ([指导教师：],named-value("supervisor")),([日　　期：],g("date")))
    set text(size:14pt)
    block(width:130mm,grid(columns:(36mm,1fr),row-gutter:8pt,align:(left,left),..data.map(c=>(c.first(),
      block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),c.last()))).flatten()))
    v(.4fr)
  })
  pagebreak(weak:true)
  {
    if named and g("commission_pdf")!=""{oni-embed-pdf-pages(g("commission_pdf"));pagebreak(weak:true)}
    if s("abstract")!=none {
      heading(numbering:none,outlined:false)[摘　要]
      slots.abstract
      let k=meta.at("keywords_list",default:())
      if k.len()>0 {parbreak();strong[关键字：];k.join("；")}
      pagebreak(weak:true)
    }
    heading(numbering:none,outlined:false)[目　录]
    {
      set par(first-line-indent:0pt)
      show outline.entry.where(level:1): set text(weight:"bold")
      outline(title:none,depth:2,indent:1em)
    }
    pagebreak(weak:true)
    set page(numbering:"1",header-ascent:8mm,footer:none,
      header:context {
        let opening=query(<true-body-start>).first(default:none)
        let folio=if opening==none{1}else{here().page()-opening.location().page()+1}
        align(right,text(font:cn,size:9pt)[#if g("course") != "" [《#g("course")》课程设计] #h(2em) 第#folio 页])
      })
    counter(page).update(1)
    [#metadata(none) <true-body-start>]
    {
      let chapter(n)=numbering("1-1",calc.max(1,counter(heading).get().first()),n)
      show figure: set figure(numbering:chapter)
      show math.equation: set math.equation(numbering:chapter)
      show heading.where(level:1):h=>{
        if h.numbering!=none{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
        h
      }
      slots.body
    }
    if slots.at("bibliography",default:none) not in (none,[],[ ]){pagebreak(weak:true);heading(numbering:none)[参考文献];render-bib(slots.bibliography, size:12pt,leading:10pt,entry-spacing:10pt)}
    if s("reflection")!=none{pagebreak(weak:true);heading(numbering:none)[心得体会];slots.reflection}
    if s("appendix")!=none{pagebreak(weak:true);heading(numbering:none)[附　录];slots.appendix}
  }
}
