#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let b=meta.is_blind
  let a=if b {()} else {meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(y=>y.name).join("；")
  let g(k)={let v=meta.at(k,default:"");if v==none {""}else{v}}
  let p(k)=if b {""}else{g(k)}
  let part(s)=s.replace("｜","|").split("|")
  let rows(s)=s.split("\n").filter(x=>x!="").map(part)
  let at(s,i)=s.at(i,default:"")
  let w(s,width)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let x=m.text
      if x.match(regex("^[!-~]+$"))==none or measure(text(x)).width<=width {text(x)}
      else {let l="";for c in x.clusters(){if l!="" and measure(text(l+c)).width>width {text(l);linebreak();l=c}else{l+=c}};text(l)}
    }
  }
  let docslot(k)=slots.at(k,default:[])
  let h(x)=block(sticky:true,above:0pt,below:15pt,text(font:zh-sans,size:12pt,x))
  let td(n,x)=table.cell(colspan:n,x)
  let hc(v,x)=grid(columns:(0pt,1fr),align:horizon,box(height:v),x)
  let br()=pagebreak(weak:true)
  let uni=if p("unit")!="" {p("unit")}else{aff(lead)}
  set document(title:meta.title,author:a.map(who))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:9pt,spacing:9pt)
  set page(paper:"a4",margin:(left:90pt,right:79pt,top:77pt,bottom:69pt))
  let cv(f)={
    text(font:zh-sans,size:16pt)[附件 1]
    v(93pt*f)
    align(center,pad(right:11pt,text(font:zh-serif,weight:"bold",size:22pt)[苏州大学立德树人机制综合改革专项课题]))
    v(19pt*f)
    align(center,pad(right:11pt,text(font:zh-serif,weight:"bold",size:22pt)[结项报告书]))
    v(70pt*f)
    pad(left:28pt,right:39pt,{
      set text(font:zh-fangsong,size:16pt,weight:"bold")
      for (label,value) in (([课 题 名 称：],meta.title),([所 在 单 位：],uni),([申　报　人：],who(lead)),([填 报 日 期：],p("cover_date"))){
        grid(columns:(128pt,1fr),align:left+bottom,label,block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),stroke:(bottom:.85pt),if value=="" or value==none {box(height:16pt)}else{text(size:14pt,w(value,228pt))}))
        v(24pt*f)
      }
    })
    v(95pt*f)
    align(center,pad(right:11pt,text(font:zh-kai,size:18pt)[党委学生工作部制]))
    v(9pt*f);align(center,pad(right:11pt,text(font:zh-kai,size:18pt)[2026 年 5 月]))
  }
  context {
    let fit(l:0.0,r:1.0,n:10)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:426pt,cv(q))).height < 695pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cv(fit())
  }
  br()
  align(center,pad(right:11pt,text(font:zh-kai,weight:"bold",size:18pt,tracking:3pt)[填 写 说 明]))
  v(42pt)
  {
    set text(font:zh-kai,size:14pt)
    set par(leading:17pt,spacing:17pt,first-line-indent:1.5em)
    [一、《结项报告书》由课题负责人逐项如实填写。填写前须仔细阅读结项通知，填写内容应简洁扼要，突出重点，经所在党委审核并签署意见后交党委学生工作部（学生工作处）。];parbreak()
    [二、《结项报告书》采用 A4 纸双面打印，于左侧装订成册。];parbreak()
    [三、所填内容可另附页，支撑材料请按照填写顺序装订作为附件附后。];parbreak()
    [四、《结项报告书》及其支撑材料提交后概不退还。]
  }
  br();h([一、课题基本情况])
  let dates=part(g("dates"))
  let fd(i)={let x=at(dates,i);if x=="" {[年　 月]}else{w(x,72pt)}}
  let pr=part(p("profile"))
  pad(left:-15pt,right:-4pt,{
    set text(size:10.5pt)
    table(columns:(78pt,85pt,61pt,80pt,57pt,84pt),stroke:.55pt,inset:4pt,align:center+horizon,
      hc(36.5pt,[课题名称]),td(5,w(meta.title,352pt)),
      hc(36.5pt,[批准时间]),fd(0),[计划完成#linebreak()时间],fd(1),[实际完成#linebreak()时间],fd(2))
    table(columns:(78pt,41pt,119pt,41pt,166pt),stroke:.55pt,inset:4pt,align:center+horizon,
      table.cell(rowspan:3,[课题负责人]),hc(36.5pt,[姓名]),w(who(lead),107pt),[电话],w(at(pr,0),154pt),
      hc(36.5pt,[职务]),w(at(pr,1),107pt),[职称],w(at(pr,2),154pt),
      td(2,hc(36.5pt,[电子邮箱])),td(2,w(at(pr,3),195pt)),
      hc(36.5pt,[课题组成员]),td(4,{set par(leading:5pt,spacing:5pt);w(a.slice(calc.min(1,a.len())).map(who).join("、"),352pt)}),
      hc(36.5pt,[课题成果形式]),td(4,w(g("result_type"),351pt)))
  })
  v(30pt)
  let rr=rows(p("results"))
  let cc=(25pt,99.5pt,49.5pt,49.5pt,59.5pt,118pt,45.5pt)
  block(width:100%,breakable:rr.len()>0,above:0pt,below:0pt,{
    h([二、主要研究成果])
    pad(left:-15.5pt,right:-4.5pt,{
    set text(size:10.5pt)
    table(columns:cc,stroke:.55pt,inset:(x:2pt,y:4pt),align:center+horizon,
      table.header(repeat:true,hc(54.5pt,[序号]),[成果名称],[成果形式],[第一作者],[参与完成人],[发表出版、收录情况、采纳批示及获奖情况],[备注]),
      ..range(if rr.len()==0 {5}else{rr.len()}).map(i=>{
        let x=rr.at(i,default:());(hc(35pt,if x.len()==0 {[]}else{str(i+1)}),..range(6).map(j=>w(at(x,j),cc.at(j+1)-9pt)))
      }).flatten())
    })
  })
  br();h([三、课题完成情况总结])
  block(width:100%,above:0pt,below:0pt,stroke:.55pt,inset:5pt,breakable:true,{
    set par(leading:3pt,spacing:3pt)
    [1.课题研究计划的执行情况；2.课题研究的主要成果（理论、实践或机制），以及形成的特色做法；3.课题对推进立德树人综合改革试点任务的积极作用，以及对学校相关工作的辐射推动价值。（1500 字以内，本表可加页）]
  })
  block(width:100%,above:0pt,below:0pt,stroke:.55pt,inset:5pt,breakable:true,context {
    let c={docslot("body");if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}}
    let z=measure(block(width:416pt,c)).height
    c
    if z < 583pt {v(583pt - z)}
  })
  br();h([四、课题经费使用情况])
  let bc=rows(p("expenses"))
  pad(left:5pt,right:1pt,{
    table(columns:(92pt,58pt,270pt),stroke:.55pt,inset:4pt,align:center+horizon,
      hc(25.5pt,[支出类别]),[合计],[主要支出内容说明],
      ..([合 计],[材料费],[差旅费],[版面费],[图书资料费],[印刷费]).enumerate().map(((i,label))=>{
        let x=bc.at(i,default:());let y=at(x,0);
        (hc(25.5pt,label),if i==0 {if y!="" {w(y,46pt);linebreak()};[(万元)]}else{w(y,46pt)},align(left,w(at(x,1),257pt)))
      }).flatten(),
      td(3,align(top+left,block(width:100%,above:0pt,below:0pt,breakable:true,context {
        [课题经费支出需要特别说明的问题：];parbreak()
        let c=if b {[]}else{docslot("expense_notes")}
        let z=measure(block(width:412pt,c)).height
        c
        if z < 97pt {v(97pt - z)}
      }))))
  })
  if not b {
    v(16pt);h([五、审核意见])
    pad(left:5pt,right:1pt,table(columns:(72pt,348pt),stroke:.55pt,align:center+horizon,inset:4pt,
      table.cell(breakable:false,hc(149pt,[所在单位#linebreak()党委意见])),table.cell(breakable:false,align(bottom+right,pad(right:29pt,{[盖章：];v(28pt);[年　 月　 日];v(4pt)}))),
      table.cell(breakable:false,hc(149pt,[学校意见])),table.cell(breakable:false,align(bottom+right,pad(right:29pt,{[盖章：];v(28pt);[年　 月　 日];v(4pt)})))))
  }
}
