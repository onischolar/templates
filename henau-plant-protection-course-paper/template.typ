#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let field(key) = meta.at(key, default:"")
  let personal(key) = if blind { "" } else { field(key) }
  let names = if blind { () } else { meta.authors.map(a=>a.name) }
  let centered(t,n) = block(width:100%,above:0pt,below:0pt,sticky:true,align(center,text(font:zh-serif,size:n,weight:"bold",t)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:2.54cm,y:3cm))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
  {
    set par(first-line-indent:0pt,justify:false)
    v(110pt)
    centered(meta.title,16pt)
    v(36pt)
    centered([#field("academic_year") 学年　第#field("semester")学期],14pt)
    v(55pt)
    for (label,value) in (([课程名称],field("course_name")),([班级],personal("student_class")),([学号],personal("student_id")),([学生姓名],names.join("、"))) {
      centered([#label：#value],12pt)
      v(20pt)
    }
  }
  pagebreak(weak:true)
  let abstract=slots.at("abstract",default:[])
  if abstract != [] {
    {
      set text(font:zh-fangsong,size:10.5pt)
      set par(first-line-indent:0pt)
      [摘　要：#abstract]
      if meta.keywords_list.len()>0 {
        parbreak()
        [关键词：#meta.keywords_list.join("；")]
      }
    }
    v(12pt)
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    let n=a.last()
    if a.len()==1 {numbering("一、",n)}
    else if a.len()==2 {numbering("1.",n)}
    else if a.len()==3 {numbering("（1）",n)}
    else {numbering("(a)",n)}
  })
  show heading: h1 => context {
    let n=if h1.numbering==none {[]} else {
      [#numbering(h1.numbering,..counter(heading).at(h1.location()))#h(.4em)]
    }
    set par(first-line-indent:0pt)
    block(width:100%,above:if h1.level==1{12pt}else{8pt},below:6pt,sticky:true,
      text(size:12pt,weight:if h1.level<=3 {"bold"}else{"regular"},n+h1.body))
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set block(above:18pt,below:18pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
