#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let field(k,private:false)={let x=meta.at(k,default:none); if x==none or (private and not named) {""}else{str(x)}}
 let fonts=(..latin-serif,..zh-serif).dedup()
 let t(x,s:12pt,b:false)=text(font:fonts,size:s,weight:if b { "bold" }else{ "regular" },top-edge:s,bottom-edge:0pt,[#x])
 let heading-row(x)=block(above:0pt,below:0pt,sticky:true,t(x,s:14pt,b:true))
 let cell(x,n:1,flush:false)=table.cell(colspan:n,align:if flush {left+horizon}else{center+horizon},x)
 let r(x,h:33.85pt)=grid(columns:(1fr,0pt),align:center+horizon,t(x),box(width:0pt,height:h))
 let mark(x)={
  let chosen=field("result_type")==x
  t(x); h(.16em)
  box(width:8.1pt,height:8.1pt,stroke:.5pt,if chosen {align(center+horizon,text(size:8pt,[×]))}else{[]})
 }
 let date()=align(right,t([年　　　月　　日]))
 let sign(x)=block(width:100%,breakable:false)[
  #t(x,s:14pt,b:true) #t([注：签名不能打印],s:10.5pt)
  #v(8.4pt)#date()
 ]
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:70.85pt,right:56.7pt,y:70.85pt),header:none,footer:none,numbering:none)
 set text(font:fonts,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
 v(9pt)
 align(center,text(font:zh-sans,size:18pt,weight:"regular",top-edge:18pt,bottom-edge:0pt,[昆明城市学院专科毕业设计任务书]))
 v(6.5pt)
 block(above:0pt,below:0pt,breakable:false,table(columns:(61.8pt,106.25pt,46.85pt,79.4pt,47.5pt,1fr),stroke:.7pt,inset:(x:0pt,top:0pt,bottom:6pt),align:center+horizon,
  r([选题]),cell(pad(x:5.5pt,t(meta.title)),n:5,flush:true),
  r([姓　名]),cell(t(names.join("、"))),t([学　号]),t(field("student_id",private:true)),t([班　级]),t(field("class_group",private:true)),
  r([指导教师]),t(field("advisor",private:true)),cell(t([指导教师职称]),n:2),cell(t(field("advisor_rank",private:true)),n:2),
  r([成果表现#linebreak()形式],h:95.8pt),
  cell(pad(x:5.4pt,block[
   #t([方案设计类：],b:true) #mark("计划方案")　#mark("教学方案")　#mark("活动方案")
   #v(6.5pt)#h(6em)#mark("管理方案")　#mark("训练方案")　#mark("比赛方案")
   #v(6.5pt)#mark("问题解决类")
   #v(6.5pt)#t([作品设计类：],b:true) #mark("推广视频")　#mark("音频")
  ]),n:5,flush:true),
 ))
 show raw.where(block:true):oni-raw-block
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(above:0pt,below:0pt,breakable:true,table(columns:(1fr,),inset:(x:5.5pt,y:6.8pt),align:left+top,stroke:.7pt,
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #heading-row([一、主要任务与目标：])#v(2.9pt)
   #if field("task_objectives")!="" {t(field("task_objectives"))}
   #v(196pt)
  ]),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #heading-row([二、主要内容与基本要求：])#v(2.9pt)#slots.body#v(1fr)
  ]),
 ))
 pagebreak(weak:true)
 block(above:0pt,below:0pt,breakable:true,table(columns:(1fr,),inset:(x:5.5pt,y:7.8pt),align:left+top,stroke:.7pt,
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #v(20pt)#heading-row([三、计划进度：])#v(3pt)
   #if field("schedule")!="" {for a in field("schedule").split("\n") {let p=a.split("　"); if p.len()>1 {let d=p.first(); let rest=p.slice(1).join("　"); block(above:0pt,below:0pt,context{let label=t(d+"　");let w=measure(label).width; grid(columns:(w,1fr),align:left+top,label,t(rest))})}else{t(a);parbreak()}}}
   #v(163pt)
  ]),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #heading-row([四、主要参考文献：])#v(3pt)
   #if slots.at("bibliography",default:none) not in (none,[]) {set text(size:10.5pt,top-edge:10.5pt);{ {set par(first-line-indent:0pt,leading:5.7pt,spacing:5.7pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.7pt,entry-spacing:5.7pt)}}}
   #if "appendix" in slots {slots.appendix}
   #v(1fr)
  ]),
 ))
 pagebreak(weak:true)
 block(above:0pt,below:0pt,breakable:true,table(columns:(1fr,),inset:(x:5.5pt,y:6.8pt),align:left+top,stroke:.7pt,
  table.cell(breakable:false,block(width:100%)[#v(199pt)#sign([指导教师（签名）：])]),
  table.cell(breakable:false,block(width:100%)[#v(128pt)#sign([专业负责人（签名）：])]),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #heading-row([学院审核意见：])#v(3pt)
   #if field("academy_opinion",private:true)!="" {t(field("academy_opinion",private:true))}
   #v(130pt)
   #block(width:100%,breakable:false)[#align(right,pad(right:87pt,t([签名：],s:14pt,b:true)))#v(9pt)#align(right,pad(right:40pt,t([年　　　月　　日])))]
  ]),
 ))
}
