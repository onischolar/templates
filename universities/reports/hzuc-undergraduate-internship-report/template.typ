#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let n=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let f=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let p=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  let t(c,size:12pt,b:false,font:f)=text(c,size:size,font:font,weight:if b{"bold"}else{"regular"})
  let ctr(c,size:20pt)=align(center,t(c,size:size,b:true,font:hf))
  let date=if g("cover_date")==""{[年　　月　　日]}else{g("cover_date")}
  let field(label,val)=grid(columns:(150pt,1fr),column-gutter:2pt,align:left+bottom,t(label,size:15pt),
    block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),align(left,t(val,size:15pt))))
  let sig(c)=block(width:100%,breakable:false,align(right,[
    #c 签名：　　　　　　#v(13pt)
    年　　月　　日　　　
  ]))
  let blocktitle(c)=block(width:100%,sticky:true,below:29pt,ctr(c))
  set document(title:meta.title,author:n)
  set page(..p)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:11pt,spacing:11pt,justify:true,first-line-indent:0pt)
  page(..p,margin:(x:90pt,top:72pt,bottom:33pt),context{
    set par(leading:7pt,spacing:7pt,justify:false)
    let info(w)=align(center,block(width:w,grid(columns:(1fr,),row-gutter:13pt,
      field([院　　系：],g("department")),field([专　　业：],g("major")),
      field([年　　级：],g("grade")),field([学　　号：],safe("student_id")),field([姓　　名：],n.join("、")),
      field([实习单位（盖章）：],safe("placement")),field([实习时间：],if safe("intern_period")==""{[年 月 日至 年 月 日]}else{safe("intern_period")}))))
    let cover(w,factor)={
      v(46pt*factor);align(center,image("official-wordmark.png",width:324.1pt))
      v(106pt*factor);ctr([本科生毕业实习报告],size:36pt)
      v(114pt*factor);info(w)
      v(14pt*factor);align(center,t(date,size:14pt))
    }
    let width=415.27pt
    let available=736.89pt
    let normal=measure(block(width:width,cover(308pt,1))).height
    let w=if normal>available{width}else{308pt}
    let current=measure(block(width:width,cover(w,1))).height
    let fixed=measure(block(width:width,cover(w,0))).height
    let factor=if current>available and current>fixed{calc.clamp((available-fixed)/(current-fixed),0,1)}else{1}
    cover(w,factor)
  })
  if not meta.is_blind{
    blocktitle([毕业实习报告评分细则])
    table(columns:(108pt,1fr),stroke:.55pt,inset:9pt,align:left+horizon,
      align(center,[分　类]),align(center,[细 项 分 类]),
      table.cell(rowspan:6,align:center+horizon,[报告内容]),
      [实习单位与专业相关性],[实习计划安排合理，实习内容明确，实习目的明显],
      [实习记录详细，有对特定工作进行描述，工作完成后有做总结],
      [实习总结详细合理，对实习有一定的体会和总结],[实习收获明显，有附相关的实习成果],[校外指导教师评价],
      table.cell(rowspan:2,align:center+horizon,[其　他]),[报告规范与撰写，格式正确，字数合理],[汇报条理清楚，实习情况真实],
      align(center,[成　绩  （五级制）]),v(36pt))
    v(19pt);sig([指导教师])
    pagebreak(weak:true)
  }
  blocktitle([湖州学院学生毕业实习计划])
  if has("week-plan"){s("week-plan")}else{
    for ord in ("一","二","三"){[第#ord 周计划：];v(51pt)}
  }
  if not meta.is_blind{
    v(13pt);sig([实习学生])
    pagebreak(weak:true);blocktitle([湖州学院学生毕业实习证明])
    if has("certificate"){s("certificate")}else{
      set text(size:14pt)
      set par(leading:17pt,spacing:17pt,first-line-indent:(amount:2em,all:true))
      [兹证明，#underline([　　　　　　])（学校）#underline([　　　　　　])（专业）#underline([　　　　])同学（学号#underline([　　　　　])），于#underline([　　　])年#underline([　　])月#underline([　　])日至#underline([　　　])年#underline([　　])月#underline([　　])日，在#underline([　　　　　　　　　])单位实习，实习期间担任#underline([　　　　　　　　　])。]
      [该学生在实习期间能够严格遵守并执行公司的各项规章制度，与同事相处融洽，虚心好学，工作积极主动，认真负责，能较好地完成上级分配的各项工作任务，整体表现良好。]
      [特此证明！]
    }
    v(25pt);align(right,[单位（盖章）]);v(8pt);align(right,[年　　月　　日])
  }
  pagebreak(weak:true)
  blocktitle([实习记录]);[周次：#g("week")];v(14pt)
  table(columns:(77pt,1fr),stroke:.6pt,inset:8pt,align:left+top,
    align(center,[日　期]),v(10pt),
    align(center,[本  周  实  习  小  结]),if has("weekly-record"){s("weekly-record")}else{v(245pt)},
    ..if meta.is_blind{()}else{(align(center,[指导教师评语]),{v(58pt);align(right,[指导教师签名：])},align(center,[成　绩]),v(16pt))})
  pagebreak(weak:true)
  blocktitle([实习报告])
  block(width:100%,stroke:.55pt,inset:6pt,breakable:true,{
  [题目：#meta.title];v(26pt);[内容：];v(23pt)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let q=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.45em)]}
    block(sticky:true,width:100%,above:9pt,below:7pt,t(q+it.body,b:true))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  let part(l,k)={
    block(sticky:true,above:13pt,below:15pt,strong(l))
    if has(k){set par(first-line-indent:(amount:2em,all:true));s(k)}else{v(15pt)}
  }
  part([一、实习目的],"purpose");part([二、实习单位],"unit");part([三、实习过程],"body")
  part([四、实习感悟和收获],"reflection");part([五、总结],"conclusion")
  })
  if not meta.is_blind{v(26pt);sig([实习学生])}
  if has("bibliography"){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:10pt,entry-spacing:10pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
