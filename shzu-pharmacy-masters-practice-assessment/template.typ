#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let p(k)=if blind{""}else{m(k)}
 let opinion(k)=if blind{[]}else{s(k)}
 let ns=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let zh=(..zh-fangsong,..latin-serif).dedup()
 let title=[全日制硕士专业学位研究生专业实践考核表]
 set document(title:m("title",d:title))
 set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:25.8mm,right:25.8mm),header:none,footer:none)
 set text(font:zh,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt,overhang:false)
 set par(justify:false,leading:17pt,spacing:17pt,first-line-indent:0pt)
 show raw.where(block:true):oni-raw-block
 let tx(n,b,bold:false)=text(size:n,top-edge:n,weight:if bold{"bold"}else{"regular"},stroke:if bold{0.24pt+black}else{none},b)
 let bold(b)=text(weight:"bold",stroke:0.24pt+black,b)
 let frame=(top:0.5pt,left:0.5pt,right:0.5pt,bottom:0.5pt)
 let pt(b,centered:false)=block(width:100%,above:0pt,below:0pt,inset:(left:16pt),sticky:true,if centered{align(center,tx(16pt,b,bold:true))}else{tx(16pt,b,bold:true)})
 let dated=[年#h(11pt)月#h(11pt)日]
 let sign(b)=block(width:100%,breakable:false,above:6pt,below:0pt)[
  #align(right)[#b#h(62pt)]
  #v(8pt)
  #align(right)[#dated#h(49pt)]
 ]
 let writing(content,empty)=context if measure(content,width:400pt).height < 1pt{rect(width:1pt,height:empty,stroke:none)}else{
   set text(font:zh,size:14pt)
   set par(justify:true,first-line-indent:(amount:28pt,all:true),leading:14pt,spacing:14pt)
   content
 }
 let item(label,content,empty,signature:[],stroke:frame)=block(width:100%,above:0pt,below:0pt,inset:(x:5pt,y:8pt),stroke:stroke,breakable:true)[
  #block(width:100%,above:0pt,below:5pt,sticky:true,label)
  #writing(content,empty)
  #signature
 ]
 {
  set page(margin:(top:26.4mm,bottom:18mm,left:31.75mm,right:31.75mm))
  tx(16pt,[附件 3：])
  v(0.6fr)
  align(center,tx(22pt,[石河子大学],bold:true))
  v(21pt)
  align(center,tx(22pt,[全日制硕士专业学位研究生专业实践]))
  v(21pt)
  align(center,tx(22pt,[考 核 表],bold:true))
  v(0.7fr)
  let fields=(
   ([学    号：],p("student_id")),([姓    名：],ns.join("、")),([专业学位名称：],p("degree_name")),([专业学位领域：],p("degree_field")),
   ([校内导师：],p("internal_supervisor")),([校外导师：],p("external_supervisor")),([所在学院：],p("college")),([填表时间：],p("report_date"))
  )
  let info(w,g)={
    for (i,row) in fields.enumerate(){
      grid(columns:(if w==200pt{158pt}else{140pt},w),inset:0pt,align:(center+top,left+top),gutter:8pt,tx(16pt,row.first(),bold:true),
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:0.8pt),above:0pt,below:0pt,tx(16pt,if row.last()==""{[ ]}else{row.last()})))
      if i < 7{v(g)}
    }
  }
  context{
    let normal=measure(block(width:415.27pt,info(200pt,10pt))).height
    if normal<=400pt{info(200pt,10pt)}else{info(267pt,7pt)}
  }
  v(0.6fr)
  align(center,tx(16pt,[石河子大学研究生院制],bold:true))
  v(10pt)
  align(center,tx(16pt,[二〇二一年三月],bold:true))
 }
 pt([全日制硕士专业学位研究生专业实践考核],centered:true)
 v(20pt)
 table(columns:(104pt,85pt,132pt,1fr),stroke:0.5pt,align:center,inset:(x:5pt,y:7pt),
  table.header(table.cell(colspan:4)[#bold[专业实践计划完成情况]],[实践单位],[时 间],[完成的主要工作],[负责人签字]),
  ..range(1,5).map(i=>(p("unit_"+str(i)),p("time_"+str(i)),p("work_"+str(i)),[])).flatten()
 )
 item([实践主要内容：实践单位及岗位简介（200 字），职业岗位训练和实践研究两部分内容（400 字）],s("practice-main"),352pt,stroke:(left:0.5pt,right:0.5pt,bottom:0.5pt))
 pagebreak()
 pt([个人总结])
 v(20pt)
 item([#bold[研究生专业实践总结]（包括全日制专业学位研究生实践计划内容完成情况，专业实践技能、职业素质等方面的提高，对职业岗位工作的认识、实践环节收获、存在的不足等方面进行总结，不少于 3500 字，附页说明）],s("body"),437pt,signature:sign([本人签名：]))
 pagebreak()
 pt([实践单位考核意见])
 v(20pt)
 item([#bold[校外导师评价（]主要包括研究生实践期间的出勤情况，完成实践工作内容、工作能力、沟通能力、工作主动性和积极性等方面的评价）],opinion("external-opinion"),360pt,signature:sign([#bold[校外导师签名：]]))
 item([#bold[实践单位意见：]],opinion("unit-opinion"),68pt,signature:sign([#bold[负责人签字（单位公章）：]]),stroke:(left:0.5pt,right:0.5pt,bottom:0.5pt))
 pagebreak()
 pt([学校考核意见])
 v(20pt)
 item([校内导师意见：],opinion("internal-opinion"),122pt)
 item([专业实践考核组意见：（考核方式：实践成果报告汇报答辩；须给出考核意见和建议；并给出结论，通过或不通过）],opinion("panel-opinion"),106pt,signature:block(width:100%,breakable:false)[
  考核小组组长（签名）：#box(line(length:44pt,stroke:0.8pt))
  #v(9pt)
  成员（签名）：#box(line(length:124pt,stroke:0.8pt))
  #v(11pt)
  #align(right,dated)
 ],stroke:(left:0.5pt,right:0.5pt,bottom:0.5pt))
 item([学院意见：],opinion("college-opinion"),36pt,signature:sign([负责人签名（公章）：]),stroke:(left:0.5pt,right:0.5pt,bottom:0.5pt))
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  block(sticky:true,[参考文献])
  slots.at("bib_manual", default: none)
  if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:10pt,entry-spacing:10pt)}
 }
 s("appendix")
}
