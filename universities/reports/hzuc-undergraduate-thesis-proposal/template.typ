#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let safe(k)=if blind{""}else{g(k)}
  let cw=(..latin-serif,..zh-serif)
  let tx(c,size:10.5pt,w:"regular")=text(c,size:size,font:cw,weight:w)
  let paper=(paper:"a4",margin:(top:24mm,bottom:24mm,left:30mm,right:23mm))
  let pb()=pagebreak(weak:true)
  let title(c)=align(center,tx(c,size:16pt,w:"bold"))
  let field(c)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),align(center,tx(c,size:16pt)))
  let frame(c)=block(width:100%,stroke:.5pt,inset:8pt,breakable:true,c)
  let label(c)=block(sticky:true,below:5pt,tx(c,w:"bold"))
  let boxtext(k)=if has(k){s(k)}else{v(19mm)}
  let mark(k,t)=[#if g(k)==t{[☑]}else{[□]} #t]
  set document(title:meta.title,author:names)
  set text(font:cw,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  set page(..paper,header:none,footer:none)
  page(..paper,header:none,footer:none,{
    let cover(compact:false)={
      v(29mm);align(center,image("wordmark.jpg",alt:"湖州学院校徽及中英文校名",width:114mm));v(if compact{12mm}else{24mm})
      title([本科毕业论文（设计）开题报告]);v(if compact{20mm}else{43mm})
      let long(x)=if x==none{false}else{str(x).len()>12}
      let pair(l,x,m,y)=if long(x) or long(y){(tx(l,size:14pt),field(x),tx(m,size:14pt),field(y))}
       else{(tx(l,size:14pt),grid(columns:(1fr,auto,1fr),align:left+bottom,field(x),tx(m,size:14pt),field(y)))}
      align(center,block(width:128mm,grid(columns:(38mm,1fr),column-gutter:3mm,row-gutter:if compact{10pt}else{21pt},align:left+bottom,
        tx([课 题 名 称：],size:14pt),field(meta.title),
        ..pair([学 生 姓 名：],who,[学号：],safe("student_id")),
        tx([专 业 名 称：],size:14pt),field(g("major")),
        ..pair([指 导 教 师：],safe("supervisor"),[职称：],safe("supervisor_title")),
        tx([所 在 学 院：],size:16pt),field(g("college"))
      )))
    }
    context if measure(cover()).height>249mm{cover(compact:true)}else{cover()}
  })
  page(..paper,header:none,footer:none,{
    v(28mm);title([说　　明]);v(15mm)
    set text(size:12pt);set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:true)
    [1．根据《湖州学院本科毕业论文（设计）工作管理办法》，学生必须撰写《毕业论文（设计）开题报告》，由指导教师签署意见、教研室审查，教研室主任（专业负责人）批准后实施。]
    parbreak()
    [2．开题报告是毕业论文（设计）答辩委员会对学生答辩资格审查的依据材料之一。学生应当在毕业论文（设计）工作前期内完成，开题报告不合格者不得参加答辩。]
    parbreak()
    [3．毕业论文（设计）开题报告各项内容要实事求是，逐条认真填写。其中的文字表达要明确、严谨，语言通顺，外来语要同时用原文和中文表达。第一次出现缩写词，须注出全称。]
    parbreak()
    [4．本报告中，由学生本人撰写的对课题和研究工作的分析及描述，应不少于2000字，没有经过整理归纳、缺乏个人见解，仅仅从网上下载材料拼凑而成的开题报告按不合格论。]
    parbreak()
    [5．各学院完成毕业论文（设计）开题检查后，应写一份开题情况总结报告。]
  })
  title([本科毕业论文（设计）开题报告]);v(8pt)
  table(columns:(26mm,1fr,13mm,1fr,16mm,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
    [学生姓名],who,[学号],safe("student_id"),[专业],g("major"),
    [校内指导教师],safe("supervisor"),[职称],safe("supervisor_title"),[所在学院],g("college"),
    [行业导师],safe("industry_supervisor"),[职称],safe("industry_rank"),[所在单位],safe("industry_company"),
    [课题类型],table.cell(colspan:5,align(left,[#mark("topic_type","理论研究")　#mark("topic_type","应用研究")　#mark("topic_type","设计开发")　#mark("topic_type","其他")])),
    [课题来源],table.cell(colspan:5,align(left,[#mark("topic_source","教师命题")　#mark("topic_source","学生自主命题")　#mark("topic_source","教师科研课题")])),
    [课题名称],table.cell(colspan:5,meta.title))
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(sticky:true,above:7pt,below:5pt,tx(n+h.body,w:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  frame({label([一、选题依据及意义]);if has("rationale"){s("rationale")}else{s("body")}})
  for (k,t) in (("goals",[二、研究目标与主要内容]),("methods",[三、研究方法和手段]),("literature-review",[四、文献综述])){
    frame({label(t);boxtext(k)})
  }
  frame({
    label([五、参考文献])
    if slots.bibliography not in (none,[]){render-bib(s("bibliography"),size:10.5pt,leading:3.5pt,entry-spacing:3.5pt)}else{v(15mm)}
  })
  for (k,t) in (("innovation",[六、特色与创新]),("schedule",[七、工作进度安排（时间、内容、步骤）])){
    frame({label(t);boxtext(k)})
  }
  if has("rationale"){s("body")}
  if has("appendix"){pb();heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not blind{
    pb()
    frame({label([校内指导教师意见]);boxtext("faculty-review");align(right,[校内指导教师签名：　　　　　年　月　日])})
    frame({label([行业导师意见]);boxtext("industry-review");align(right,[行业导师签名：　　　　　年　月　日])})
    table(columns:(1fr,1fr),stroke:.5pt,inset:8pt,
      strong[教研室或系部意见],strong[学院意见],
      [□ 同意 #v(10mm) 主任签名：　　　　　 #v(8pt) 年　月　日],
      [□ 同意 #v(10mm) 教学副院长签名：　　 #v(8pt) 年　月　日])
  }
}
