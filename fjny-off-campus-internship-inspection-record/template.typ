#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,priv:false)={
  let v=meta.at(k,default:none)
  if v==none or (priv and not named) {""}else{str(v)}
 }
 let lines(k)=get(k).split("\n").map(x=>[#x]).join(parbreak())
 let fmt(x,sz:12pt,w:"regular")=text(font:(..latin-serif,..zh-serif).dedup(),lang:"zh",size:sz,top-edge:sz,bottom-edge:0pt,weight:w,[#x])
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(x:58pt,top:52pt,bottom:49pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
 set heading(numbering:"1.1")
 show heading:set block(above:4pt,below:3pt)
 show heading:set text(size:12pt,weight:"bold")
 set math.equation(numbering:"(1)")
 let line(x)=block(width:100%,above:0pt,below:0pt,x)
 let bar()=line(rect(width:100%,height:.45pt,fill:luma(46%),stroke:none))
 let head(x)=block(width:100%,sticky:true,above:7pt,below:5pt,fmt(x,sz:12pt,w:"bold"))
 let section(x)={v(5pt);bar();head(x)}
 let rule(x)=block(width:100%,above:0pt,below:0pt,inset:(bottom:1.5pt),stroke:(bottom:.5pt),x)
 let item(label,val,w)=grid(columns:(w,1fr),align:top+left,fmt(label,w:"bold"),rule(val))
 let a(k)=get(k,priv:true)
 let row(l,k,w,r,q,n)=line(grid(columns:(1fr,1fr),column-gutter:16pt,align:top,
   item(l,a(k),w),item(r,a(q),n)))
 let tick(k,v)={
  box(width:8.5pt,height:8.5pt,baseline:9%,stroke:.55pt,
   if get(k)==v {align(center+horizon,text(size:8pt,[✓]))})
  h(3pt)
  v
 }
 let prompt(k,l,vs)=block(width:100%,above:0pt,below:6pt,[#l#h(5pt)#(vs.map(v=>box(tick(k,v))).join(h(8pt)))])
 let date=(k, priv:false)=>if get(k,priv:priv)=="" {[　年　月　日]}else{[#{get(k,priv:priv)}]}
 let common=get("cohort")
 line([#text(font:zh-fangsong,size:14.25pt,[附件6])#h(7pt)#fmt([#common 级学生校外实习检查记录表],sz:15.75pt,w:"bold")])
 v(13pt)
 row([二级学院：],"secondary_school",58pt,[专业：],"major",34pt)
 v(6pt)
 line(grid(columns:(1fr,1fr),column-gutter:16pt,
   item([学生姓名：],authors.join("、"),58pt),item([学号：],a("student_id"),34pt)))
 v(6pt)
 row([联系电话：],"student_phone",58pt,[实习单位：],"host",62pt)
 v(6pt)
 row([单位地址：],"host_location",58pt,[单位联系人及电话：],"host_contact",108pt)
 v(6pt)
 line(item([实习岗位：],a("work_role"),58pt))
 v(6pt)
 line([实习时间：#date("from_date",priv:true) 至 #date("until_date",priv:true)])
 v(6pt)
 line(grid(columns:(1fr,1fr),column-gutter:16pt,
   item([校内指导教师：],a("advisor"),91pt),
   [检查日期：#date("inspection_date",priv:true)]))
 v(6pt)
 prompt("inspection_method",[检查方式：],("实地检查","电话检查","视频检查","线上检查"))
 section([一、实习基本情况])
 prompt("match",[1.实习内容与专业匹配度：],("高度匹配","基本匹配","部分匹配","不匹配"))
 prompt("duration",[2.实习时长达标情况：],("达标","基本达标","未达标"))
 prompt("attendance",[3.学生到岗出勤情况：],("全勤","偶尔缺勤","经常缺勤"))
 prompt("discipline",[4.实习纪律遵守情况：],("严格遵守","基本遵守","偶有违纪","纪律较差"))
 section([二、学生工作表现])
 prompt("attitude",[1.工作态度：],("认真负责","较认真","一般","散漫"))
 prompt("skill",[2.专业技能运用：],("熟练","基本掌握","有待提升"))
 prompt("cooperation",[3.沟通协作能力：],("良好","一般","较差"))
 prompt("independence",[4.独立工作能力：],("强","较强","一般","较弱"))
 prompt("safety",[5.安全意识与操作规范：],("强","较强","一般","薄弱"))
 section([三、学生实习自述（进展、收获、困难）])
 slots.body
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  head([参考文献])
  manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:4.6pt,entry-spacing:4.6pt)
 }
 if "appendix" in slots {slots.appendix}
 for _ in range(3) {v(9pt);bar()}
 head([四、存在问题与整改意见])
 [1.存在问题：]
 lines("problems")
 v(9pt)
 bar()
 [2.整改要求及时限：]
 lines("correction")
 for _ in range(2) {v(9pt);bar()}
 head([五、检查结论])
 grid(columns:(1.1fr,1fr),row-gutter:7pt,
  tick("conclusion","实习正常，继续开展"),[检查人签字：#h(6pt)#underline([　　　　　　])],
  tick("conclusion","需限期整改，整改后复查"),[二级学院（盖章）：#h(6pt)#underline([　　　　　　])],
  tick("conclusion","建议调整实习单位 / 岗位"),[日　期：#date("conclusion_date")])
}
