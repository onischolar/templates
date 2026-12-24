#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let g(k,default:"")=meta.at(k,default:default)
  let person(k)=if blind {""} else {g(k)}
  let abs=slots.at("abstract",default:[])
  let page-style=(paper:"a4",margin:(left:30mm,right:20mm,top:20mm,bottom:25mm),numbering:none)
  let ser=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set text(font:ser,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:18.5pt,spacing:18.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
  page(..page-style,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    v(20.2pt)
    align(center,image("wordmark.jpeg",width:359.95pt))
    v(22pt)
    align(center,text(font:sans,size:26pt,weight:"bold")[文献综述报告])
    v(25pt)
    align(center,text(font:sans,size:14pt,weight:"bold")[（#g("cohort",default:"2027") 届本科）])
    v(107pt)
    for (label,value) in (
      ([学 院：],g("college",default:"工程学院")),([专 业：],g("major")),([班 级：],person("student_class")),
      ([姓 名：],names.join("　")),([学 号：],person("student_id")),([指导教师：],person("advisor")),
    ) {
      block(above:0pt,below:0pt,text(font:sans,size:16pt,weight:"bold")[#label#value])
      v(30.4pt)
    }
    v(60pt)
    align(center,text(font:sans,size:15pt,weight:"bold",g("date",default:"　　年　月")))
  })
  set page(..page-style,
    header:align(center,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center,text(font:ser,size:9pt)[上海海洋大学本科生毕业论文（设计）文献综述]))),
    header-ascent:6%,footer-descent:20%,footer:context align(center,text(font:ser,size:9pt)[第 #counter(page).display("1") 页 共 #counter(page).final().first() 页]))
  counter(page).update(1)
  set heading(numbering:(..c)=>{
    let n=c.pos()
    if n.len()==5 {numbering("A",n.last())} else if n.len()>=6 {numbering("a",n.last())} else {numbering("1.1",..n)}
  })
  show heading:it=>{
    let size=(14pt,12pt,10.5pt).at(calc.min(2,it.level - 1))
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(.5em)]}
    block(width:100%,sticky:true,above:if it.level==1{6.2pt}else{5pt},below:if it.level==1{6.2pt}else{3pt},
      text(font:sans,size:size,weight:if it.level==1{"bold"}else{"regular"})[#num#it.body])
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1-1")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1-1")
  show figure.caption:set text(font:sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:18.5pt,spacing:18.5pt)
  show figure.caption:set align(center)
  show table:set text(font:ser,size:9pt)
  v(16pt)
  align(center,text(font:sans,size:16pt,weight:"bold",meta.title))
  if abs!=[] or meta.keywords.len()>0 {
    v(30pt)
    block(above:0pt,below:12pt,{
      set text(size:9pt)
      set par(leading:5.3pt,spacing:5.3pt,first-line-indent:0pt)
      if abs!=[] {text(font:sans,weight:"bold",size:10.5pt)[摘要：];abs}
      if meta.keywords.len()>0 {parbreak();text(font:sans,weight:"bold",size:10.5pt)[关键词：];meta.keywords_list.join("；")}
    })
  }
  slots.body
  if slots.bibliography not in (none,[]) {
    block(sticky:true,above:12pt,below:5pt,text(font:sans,weight:"bold",size:10.5pt)[参考文献：])
    set text(font:ser,size:9pt)
    {set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt);slots.at("bib_manual",default:none)}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.3pt,entry-spacing:5.3pt)
  }
}
