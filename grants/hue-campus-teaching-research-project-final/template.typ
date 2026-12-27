#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let main=authors.at(0,default:(:))
 let n(a)=a.at("name",default:"")
 let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let p(k)={let z=meta.at(k,default:"");if z==none or blind{""}else{str(z)}}
 let raw(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
 let split(x)=x.replace("｜","|").split("|")
 let records(x)=x.replace("；",";").split(";").filter(y=>y!="").map(split)
 let a(l,i)=l.at(i,default:"")
 let people=records(p("team"))
 let works=records(p("publications"))
 let dates=split(p("dates"))
 let s(k)=slots.at(k,default:[])
 let safe(x,w)=context {
   let z=if x==none{""}else{str(x)}
   for m in z.matches(regex("[!-~]+|[^!-~]+")){
     let v=m.text
     if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w{text(v)}
     else{let t="";for c in v.clusters(){if t!="" and measure(text(t+c)).width>w{text(t);linebreak();t=c}else{t+=c}};text(t)}
   }
 }
 let cov(k,x)=grid(columns:(87pt,1fr),column-gutter:6pt,align:horizon,align(right,k),if x==""{box(width:187pt,height:.5pt,fill:black)}else{block(width:187pt,above:0pt,below:0pt,stroke:(bottom:.5pt),safe(x,181pt))})
 let cover(q)={
   move(dy:5.7pt,text(font:zh-sans,size:12pt)[附件1：])
   v(182pt*q)
   align(center,text(font:zh-sans,size:24pt,weight:"bold")[湖北第二师范学院教学研究项目])
   v(16pt*q)
   align(center,text(font:zh-sans,size:28pt,weight:"bold")[结#h(12.65pt)题#h(12.65pt)报#h(12.65pt)告#h(12.65pt)书])
   v(88pt*q)
   pad(left:69.9pt,{
     set text(size:14pt)
     for (k,x) in (([立项编号],p("number")),([项目名称],meta.title),([项目负责人],n(main)),([所在单位],if p("unit")==""{u(main)}else{p("unit")}),([项目起止时间],a(dates,0))){
       cov(k,x);v(29.9pt*q)
     }
   })
   v(23.4pt*q)
   align(center,move(dx:16pt,text(size:16pt)[湖北第二师范学院教务处制]))
   v(11pt*q)
   align(center,text(size:14pt,if a(dates,4)==""{[年　　 月　　 日]}else{a(dates,4)}))
 }
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"us-letter",margin:(x:90pt,y:72pt))
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
 set par(leading:10pt,spacing:10pt)
 context {
   let fit(l:0.0,r:1.0,n:8)={let q=(l+r)/2;if n==0{l}else if measure(block(width:432pt,cover(q))).height < 643pt{fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
   block(width:432pt,breakable:false,cover(fit()))
 }
 pagebreak(weak:true)
 let head(x)=block(sticky:true,above:13pt,below:6pt,text(font:zh-sans,size:14pt,weight:"bold",x))
 let boxx(x)=block(width:100%,inset:5pt,stroke:.5pt,above:0pt,below:0pt,breakable:true,x)
 let mincell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let room(h,x)=context {let d=measure(block(width:421pt,x)).height;x;if d < h{v(h - d)}}
 let c(n,x)=table.cell(colspan:n,x)
 let dt(i)=if a(dates,i)==""{[年　月　日]}else{safe(a(dates,i),109pt)}
 let tc(k)=table.cell(breakable:false,{set par(leading:4pt,spacing:4pt);k})
 head([一、项目基本情况])
 {set block(spacing:0pt)
 table(columns:(82pt,140pt,82pt,1fr),stroke:.5pt,inset:(x:4pt,y:4pt),align:center+horizon,
   mincell(56pt,[项目名称]),c(3,safe(meta.title,340pt)),
   mincell(56pt,[成果形式]),safe(raw("result_form"),130pt),[立项时间],dt(1),
   mincell(56pt,[项目完成时间]),dt(2),[结题时间],dt(3),
   mincell(56pt,[是否同意结题]),c(3,[]))
 let dims=(36pt,31pt,62pt,34pt,52pt,58pt,100pt,1fr)
 let labels=([序号],[姓 名],[年龄],[职称职务],[工作部门],[在项目研究中从事的具体工作],[签 名])
 let per(i)={
   let d=people.at(i,default:())
   let x=authors.at(i,default:(:))
   (mincell(43pt,str(i+1)),tc(safe(n(x),52pt)),tc(safe(a(d,0),24pt)),tc(safe(a(d,1),42pt)),tc(safe(if a(d,2)==""{u(x)}else{a(d,2)},48pt)),tc(safe(a(d,3),90pt)),[])
 }
 let perbody=if authors.len()==0{
   let count=5
   let out=(table.cell(rowspan:count+1,[项目负责人及主要研究人员]),..labels)
   for i in range(count){out+=per(i)}
   out
 }else{(table.header([项目负责人及主要研究人员],..labels),)+range(calc.max(5,authors.len())).map(i=>([],)+per(i)).flatten()}
 table(columns:dims,stroke:.5pt,inset:(x:4pt,y:3pt),align:center+horizon,..perbody)
 }
 head([二、研究成果简介])
 let phrases=(
   ([（一）项目研究的目的、意义],"body"),
   ([（二）研究成果的主要内容、重要观点或对策建议],"content"),
   ([（三）成果的学术价值、实践意义和社会影响],"value"),
   ([（四）研究成果和研究方法的特色和重要建树等],"contribution"),
   ([（五）研究工作有哪些不足，有哪些问题尚需深入研究],"limits"),
   ([（六）研究工作中的困难、问题和建议],"advice"),
 )
 boxx({
   for (title,k) in phrases {
     if s(k)==[] {
       block(breakable:false,above:8pt,below:0pt,{text(font:zh-sans,title);v(117pt)})
     }else{
       block(sticky:true,above:12pt,below:8pt,text(font:zh-sans,title))
       room(119pt,s(k))
     }
   }
   if (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
 })
 head([三、项目研究成果目录])
 let cw=(34pt,57pt,177pt,46pt,47pt,71pt)
 table(columns:cw,stroke:.5pt,align:center+horizon,inset:(x:4pt,y:4pt),
   table.header(..([序号],[作者],[成果名称],[成果形式],[发表时间],[出版社]).map(x=>mincell(35pt,x))),
   ..range(calc.max(8,works.len())).map(i=>{
     let z=works.at(i,default:())
     (mincell(23pt,if z.len()>0{str(i+1)}else{[]}),..range(5).map(j=>tc(safe(a(z,j),cw.at(j+1)-9pt))))
   }).flatten())
 s("appendix")
 let sign(h,ttl,hint,who)={
   head(ttl)
   block(breakable:false,width:100%,above:0pt,below:0pt,boxx({
     if hint!=[] {hint}
     v(h)
     block(width:100%,breakable:false,align(right,stack(dir:ttb,spacing:8pt,who,[年　 月　 日])))
   }))
 }
 sign(150pt,[四、院、系审核意见],[内容提示：项目主持人所在部门对结题的意见，包括对项目研究工作和研究成果的评价等。],[部门负责人签章])
 sign(155pt,[五、专家结题审核意见],[内容提示：专家组对项目研究的任务、目标、方法和研究成果等进行评价，是否同意结题。],[专家组组长签名：])
 sign(126pt,[六、教务处对结题的备案意见],[],[教务处（盖章）])
}
