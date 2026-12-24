#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let blank(k)=s(k) in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let cf=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm))
  let cap(c,size:12pt)=text(c,font:cf,size:size)
  let row=([姓　　名],names.join("、"),[学　　号],safe("student_id"),[指导教师],safe("supervisor"),
    [院 系 所],meta.at("school",default:"数学学院"),[专　　业],g("major"),[培养层次],
    if g("degree")=="doctor"{[博士研究生]}else{[硕士研究生]})
  set document(title:meta.title,author:names)
  set text(font:cf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.7pt,spacing:6.7pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    v(34mm);align(center,cap([上海财经大学],size:22pt))
    v(3pt);align(center,cap([研究生学位论文开题报告书],size:22pt))
    v(20mm)
    grid(columns:(31mm,1fr),align:(left,center),[ #cap([论文题目：],size:16pt) ],cap(meta.title,size:18pt))
    v(62mm)
    align(center,grid(columns:(34mm,60mm),row-gutter:0pt,align:center+horizon,
      ..row.enumerate().map(((i,x))=>block(width:100%,height:12.55mm,
        align(center+horizon,if calc.odd(i){block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),cap(x,size:14pt))}
          else{cap(x,size:14pt)})))))
  })
  set page(..paper,header:none,footer:context{v(10mm);align(center,counter(page).display("1"))},numbering:"1")
  counter(page).update(1)
  let cn=("一","二","三","四","五","六","七","八")
  let appendix-mode=state("sufe-appendix",false)
  let section=counter(heading)
  let part-no=counter("sufe-part")
  let refno(n)={
    let lead=if appendix-mode.get(){numbering("A",calc.max(1,section.get().first()))}else{str(part-no.get().first())}
    [#(lead)-#n]
  }
  set heading(numbering:"1.1")
  let sub(c,major:false)=block(sticky:true,above:14pt,below:4.7pt,
    text(c,font:sans,size:if major{14pt}else{12pt},weight:if major{"bold"}else{"regular"}))
  show heading:h=>context{
    let p=section.at(h.location())
    let x=if h.numbering==none{[]}else if appendix-mode.get(){
      if h.level==1{[附录#numbering("A",p.first())#box(width:1em)]}
      else if h.level==2{[#numbering("A.1",..p)#box(width:1em)]}else{[]}
    }else if h.level==1{[#part-no.get().first().#p.first()#box(width:1em)]}else{[]}
    sub(x+h.body,major:appendix-mode.get() and h.level==1)
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:refno)
  show figure.where(kind:table):set figure(supplement:[表],numbering:refno)
  show figure.caption:set text(font:(..latin-serif,..zh-kai),size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6.7pt,spacing:6.7pt)
  set math.equation(numbering:n=>[(#refno(n))])
  set enum(indent:1em,spacing:0pt,numbering:"1.")
  set list(indent:1em,spacing:0pt)
  let sections=(("body",[选题的背景、研究问题、理论意义、实用价值]),("literature-review",[国内外研究现状与发展趋势]),
    ("methods",[研究的基本思路与方法]),("innovation",[论文的创新性尝试]),("expected-results",[研究难点与预期成果]),
    ("scope",[研究范围与目前进展情况（章节目安排）]),("schedule",[论文写作进度时间安排]))
  for (i,(k,label)) in sections.enumerate(){
    part-no.update(i+1);section.update(0)
    sub([#cn.at(i)、#label],major:true)
    if not blank(k){s(k)}
  }
  if not blank("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    pagebreak(weak:true);sub([八、查阅主要文献],major:true)
    render-bib(s("bibliography"),size:12pt,leading:6.7pt,entry-spacing:6.7pt)
  }
  if not blank("appendix"){
    appendix-mode.update(true);section.update(0);s("appendix")
  }
}
