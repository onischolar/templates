#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=str(meta.at(k,default:""))
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:8pt,leading:8pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:12pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-strong))
  let sheet=(paper:"a4",margin:(x:90pt,y:72pt),numbering:none,header:none,footer:none)
  page(..sheet,{
    v(55pt);cent([四 川 大 学],36pt)
    v(58pt);cent([博（硕）士研究生学位论文开题报告],25pt)
    v(110pt)
    let rows=(
      ([姓　　　名],names.join("、")),
      ([学　　　号],field("student_id")),
      ([学　　　院],field("school")),
      ([专　　　业],get("major")),
      ([研 究 方 向],get("research")),
      ([指 导 教 师],field("mentor")),
      ([入 学 时 间],field("admission")),
    )
    align(center,grid(columns:(105pt,230pt),row-gutter:14pt,align:left+horizon,
      ..rows.map(((a,c))=>(
        text(a,size:16pt,weight:"bold",font:zh-strong),
        block(width:100%,text(c,size:16pt)),
      )).flatten()))
    v(1fr)
    align(right,block(width:210pt,align(center,text(
      if field("date")=="" {[年　　月　　日]} else {field("date")},size:16pt,
    ))))
    v(44pt)
  })
  set page(..sheet)
  let section(t,c,min:38pt)=block(width:100%,stroke:.6pt,inset:5pt,breakable:true,above:0pt,below:0pt,{
    block(sticky:true,t)
    c
    if c in (none,[]){v(min)}
  })
  table(columns:(110pt,1fr),stroke:.6pt,inset:5pt,align:(center+horizon, left+top),
    [论 文 题 目],text(meta.title,size:12pt))
  section([选题依据#text(size:9pt)[（课题的研究意义、国内外研究现状及发展趋势）]],slot("basis"),min:90pt)
  section([研究方案#text(size:9pt)[（拟采取的研究方法、研究方案及其可行性分析；题研究的特色与创新之处；前期预研工作基础；涉及实验项目的安全风险分析与防控（含危险源的辨识、风险评估及控制、个人防护、应急措施等）；）]],slots.body,min:130pt)
  section([写作进度安排和预期研究成果],slot("schedule"),min:85pt)
  section([论文目录#text(size:9pt)[(细化到三级目录的论文纲要)]],slot("thesis-outline"),min:70pt)
  section([主要参考文献],if slots.bibliography not in (none,[]){
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  } else {[]},min:112pt)
  pagebreak(weak:true)
  let check(k,i)=if str(get(k))==str(i){[√]}else{[]}
  table(columns:(62pt,1fr,1fr,1fr,1fr,1fr,.82fr,.88fr),stroke:.6pt,inset:5pt,align:center+horizon,
    table.cell(rowspan:2,[]),table.cell(colspan:5,[论文选题来源]),table.cell(colspan:2,[论文选题分类]),
    text(size:9pt)[国 家 级\ 科研项目],text(size:9pt)[省 部 级\ 科研项目],
    text(size:9pt)[地方政府\ 科研项目],text(size:9pt)[横　向\ 课　题],
    text(size:9pt)[自　选\ 课　题],text(size:9pt)[基　础\ 研　究],text(size:9pt)[应　用\ 研　究],
    [博（硕）士论文],..range(1,6).map(i=>check("subject_source",i)),..range(1,3).map(i=>check("subject_class",i)),
  )
  if not blind{
    section([指导教师意见：],{slot("mentor-review");v(125pt);align(right,[指导教师签名：\ 年　月　日])})
    section([学院意见：],{slot("school-review");v(70pt);align(right,[主管院长签名：\ 学院盖章：\ 年　月　日])})
  }
}
