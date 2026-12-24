
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let face=latin-serif+zh-serif
  let sec(mark,t)=block(above:13pt,below:9pt,text(font:face,size:12pt,weight:"bold",[#mark #t]))
  let s(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,first-line-indent:(amount:.5em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  v(20pt)
  align(center,text(size:14pt,weight:"bold",[Research Proposal]))
  v(20pt)
  if named {
    align(center,text(size:12pt,weight:"bold",[班级 #p("class_name")　 学号 #p("student_code")　 姓名 #names.join("、")]))
    v(21pt)
  }
  sec([Ⅰ],[Title of my thesis])
  {
    set par(first-line-indent:0pt)
    [英文标题：#g("title-en")]
    v(9pt)
    [中文标题：#meta.title]
  }
  sec([Ⅱ],[Literature review])
  s("literature-review")
  sec([Ⅲ],if g("proposal_kind")=="conceptual" {[Key points]} else {[Research design]})
  {set heading(numbering:"1.1");slots.body}
  sec([Ⅳ],[Outline])
  s("proposal-outline")
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    pagebreak(weak:true)
    sec([Ⅴ],[Bibliography])
    let refs=slots.bib_entries
    render-bib(slots.at("bib_manual", default: none),leading:9pt,entry-spacing:9pt)
    oni-bib-default(mode:"hanging",entries:refs.filter(e=>e.lang!="zh"),leading:9pt,entry-spacing:9pt)
    oni-bib-default(mode:"hanging",entries:refs.filter(e=>e.lang=="zh"),leading:9pt,entry-spacing:9pt)
  }
  sec([Ⅵ],[Schedule of writing])
  s("writing-schedule")
  if "appendix" in slots {slots.appendix}
}
