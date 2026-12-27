#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 let blind=meta.is_blind
 let a=if blind{()}else{meta.authors}
 let lead=a.at(0,default:(:))
 let names=a.slice(calc.min(1,a.len()))
 let n(x)={let v=x.at("name",default:"");if v==none{""}else{v}}
 let g(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
 let p(k)=if blind{""}else{g(k)}
 let s(k)=slots.at(k,default:[])
 let unit=lead.at("affiliation_list",default:()).map(x=>x.name).join("；")
 show: oni-academic-defaults
  show std.heading: set text(size:14pt)
 set document(title:meta.title,author:a.map(n))
 set page(paper:"a4",margin:(left:72.5pt,right:69.5pt,top:72pt,bottom:72pt))
 set text(font:zh-kai,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:9.4pt,spacing:9.4pt)
 let wrap(x,w)=context{
  let y=if x==none{""}else{str(x)}
  for m in y.matches(regex("[!-~]+|[^!-~]+")){
   let z=m.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let b="";for c in z.clusters(){if b!="" and measure(text(b+c)).width>w{text(b);linebreak();b=c}else{b+=c}};text(b)}
  }
 }
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let room(h,w,x)=context {let y=measure(block(width:w,x)).height;x;if y < h{v(h - y)}}
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.5pt,y:8pt),breakable:true,x)
 let H(x)=block(sticky:true,above:0pt,below:5pt,x)
 let B(t,k,h)=F({H(t);room(h,442pt,s(k))})
 v(9pt)
 align(center,text(font:zh-serif,size:16pt,weight:"bold")[河南师范大学研究生科研与实践创新项目中期进度报告表])
 v(23pt)
 pad(left:28pt,grid(columns:(1fr,1fr),align:horizon,
  [项目编号：#wrap(p("code"),140pt)],
  [填表时间：#if p("date")==""{[　年　 月　 日]}else{wrap(p("date"),130pt)}]))
 v(7pt)
 {
  set text(size:12pt)
  set par(leading:10pt,spacing:10pt)
  table(columns:(80.6pt,121.4pt,68.4pt,102.8pt,1fr),stroke:.5pt,inset:(x:5pt,y:3pt),align:center+horizon,
   hc(34.5pt,[课题名称]),table.cell(colspan:2,wrap(meta.title,179pt)),
   stack(dir:ttb,spacing:4pt,text(size:10.5pt)[学生类别],text(size:10.5pt)[（博士/学硕/专硕）]),wrap(p("student_type"),69pt),
   hc(38.5pt,[负责人]),wrap(n(lead),110pt),[所在\培养单位],
   table.cell(colspan:2,wrap(if p("school")==""{unit}else{p("school")},172pt)),
   hc(60.5pt,[项目经费\（单位：\元）]),wrap(p("fund"),110pt),[主要成员],
   table.cell(colspan:2,wrap(names.map(n).join("、"),172pt)))
 }
 F({H[一、项目进展情况：];room(211pt,442pt,s("body"));if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography)}})
 pagebreak(weak:true)
 B([二、已取得的成果情况：],"results",213pt)
 B([三、经费开支情况：],"expenses",85pt)
 B([四、存在的问题和困难：],"issues",97pt)
 B([五、有何建议和要求：],"suggestions",113pt)
 pagebreak(weak:true)
 block(breakable:false,above:0pt,below:0pt,F({
  H[六、指导教师意见：]
  v(34pt)
  pad(left:220pt,[签字：])
  v(13pt)
  pad(left:358pt,[年　 月　 日])
 }))
 block(breakable:false,above:0pt,below:0pt,F({
  H[七、培养单位意见：]
  v(40pt)
  pad(left:168pt,[主管领导签字（公章）：])
  v(13pt)
  pad(left:358pt,[年　 月　 日])
 }))
 context{let t=s("appendix");if measure(block(width:442pt,t)).height>0pt{pagebreak(weak:true);t}}
}
