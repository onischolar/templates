#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if blind{""}else{g(k)}
  let tx(c,size:12pt,font:zh-kai,w:"regular")=text(c,size:size,font:font,weight:w)
  let paper=(paper:"a4",margin:(top:24mm,bottom:24mm,x:31.5mm))
  let plain(c)=page(..paper,header:none,footer:none,c)
  let pb()=pagebreak(weak:true)
  let field(c)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),align(center,tx(c)))
  let label(c)=block(sticky:true,below:10pt,tx(c,w:"bold"))
  let frame(c,min:0pt)=block(width:100%,stroke:.6pt,inset:9pt,breakable:true,{c;if min>0pt{v(1fr)}})
  let boxtext(k)=if has(k){s(k)}else{v(12mm)}
  set document(title:meta.title,author:names)
  set page(..paper,header:none,footer:none)
  set text(font:(..latin-serif,..zh-kai),size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  plain({
    v(15mm);align(center,image("wordmark.png",width:139mm));v(15mm)
    align(center,tx([研究生学位论文开题报告],size:26pt));v(38mm)
    align(center,block(width:118mm,grid(columns:(54mm,1fr),column-gutter:2mm,row-gutter:17pt,align:left+bottom,
      ..((([学位论文选题名称],meta.title),([学科专业、研究方向],g("major_field")),([研 究 生 学 号],safe("student_id")),
      ([研 究 生 姓 名],names.join("、")),([指 导 教 师 姓 名],safe("supervisor")),([攻 读 学 位 级 别],g("degree")),([论 文 起 止 年 限],g("duration")),([申 请 开 题 日 期],g("date")))
      .map(((a,b))=>(tx(a,size:15pt),field(b))).flatten()))))
  })
  plain({
    v(19mm);align(center,tx([开题报告填写事项],size:20pt));v(17mm)
    set text(size:15pt);set par(first-line-indent:(amount:2em,all:true),leading:17pt,spacing:17pt)
    [一、填写必须实事求是，字迹要端正、清楚。填写内容字体为：楷体小四号，行距为“固定值18”；签字必须用蓝、黑墨水笔，如篇幅不够可另附纸。]
    parbreak()
    [二、本报告的第一至第六部分由研究生本人填写（字数不少于2000字），其余部分由指导教师、开题报告评议小组、教研室（研究所）主任、学院（部）院长（主任）填写。]
    parbreak()
    [三、研究生开题报告日期规定为：研究生进校后第三学期完成。]
    parbreak()
    [四、开题报告评议小组由学院（部）统一集中组织，对开题报告不通过的要在1至2个月内补做，重新审核合格后，才允许正式进入论文阶段。]
  })
  if not blind{plain({
    v(36mm)
    set text(size:18pt);set par(first-line-indent:(amount:2em,all:true),leading:16pt,spacing:16pt)
    [本课题涉及的内容（包括实验数据、计算机程序、导师未公开发表的研究成果及心得等），除在毕业论文中所发表的之外，本人保证：未经导师正式同意，五年内不以任何形式向第三方公开。]
    v(32mm)
    align(right,stack(dir:ttb,spacing:14pt,[研究生（签字）：　　　　　　　　],[导　师（签字）：　　　　　　　　],[日期：　　　年　　月　　日]))
  })}
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(sticky:true,above:9pt,below:5pt,tx(p+h.body,w:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  frame({
    label([一、课题的来源及意义]);boxtext("rationale")
    if not has("rationale"){s("body")}
  },min:1pt)
  pb()
  frame({label([二、简述该领域目前的国内外研究现状]);boxtext("state-of-research")},min:1pt)
  pb()
  frame({label([三、课题所要研究的目标及内容]);boxtext("goals")})
  frame({label([四、课题的研究方法、实施方案及可行性分析]);boxtext("methods")})
  if has("rationale"){s("body")}
  pb()
  frame({
    label([五、研究进度及时间安排（包括文献阅读、方案设计与实现、论文书写等）])
    table(columns:(39mm,1fr),stroke:.5pt,inset:5pt,[起止日期],[课 题 阶 段 工 作 进 度],table.cell(colspan:2,boxtext("schedule")))
    v(11pt)
    label([六、主要参考文献（要求10篇以上，其中至少2篇国外资料）])
    if has("bibliography") and slots.at("bib_entries",default:()).len()>0{render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)}
    else{table(columns:(23mm,1fr),stroke:.5pt,inset:5pt,[序号],[参 考 文 献 名 称],table.cell(colspan:2,v(11mm)))}
  })
  if has("appendix"){pb();heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not blind{
    pb()
    frame({label([七、指导教师意见]);boxtext("advisor-review");v(14mm);align(right,[盖　章：　　　　　日期：　　 年　 月　 日])})
    frame({
      label([八、学位论文开题报告评议表])
      [报告时间及地点：#g("meeting_date")　#g("meeting_place")]
      parbreak();[评议小组成员姓名（职称）：#g("reviewers")]
      parbreak();[其他参加人数：教师 #g("teacher_count") 人，研究生 #g("student_count") 人。]
      parbreak();[报告时间：#g("report_time")　　讨论时间：#g("discussion_time")]
      parbreak();[参加者对开题报告的意见（包括选题意义、研究方案、时间进度安排、参考文献等扼要记录）：]
      boxtext("panel-opinion");v(8mm)
      align(right,[记录员签字：　　　　　　　　　])
      [评议小组签名：组长：　　　　　　组员：　　　　　　　　　　]
    })
    pb()
    frame({
      label([九、审核意见])
      [教研室（研究所）审核意见：];boxtext("department-review")
      align(right,[主任（所长）签名：　　　　　日期：　　　　　])
      v(8mm)
      [学院（部）审核意见：];boxtext("college-review")
      align(right,[院长（主任）签名：　　　　　日期：　　　　　])
    })
  }
}
