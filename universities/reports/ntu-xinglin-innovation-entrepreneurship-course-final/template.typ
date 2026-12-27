#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let lead=authors.at(0,default:(:))
 let n(a)=a.at("name",default:"")
 let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let g(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
 let p(k)=if blind{""}else{g(k)}
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").filter(y=>y!="").map(split)
 let at(x,i)=x.at(i,default:"")
 let team=rows(p("team"))
 let stats=split(g("hours"))
 let funds=rows(p("expenses"))
 let s(k)=slots.at(k,default:[])
 let safe(x,w)=context {
  let v=if x==none{""}else{str(x)}
  for k in v.matches(regex("[!-~]+|[^!-~]+")){
   let z=k.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let buf="";for c in z.clusters(){if buf!="" and measure(text(buf+c)).width>w{text(buf);linebreak();buf=c}else{buf+=c}};text(buf)}
  }
 }
 let dep=if p("department")==""{u(lead)}else{p("department")}
 let field(k,x)=grid(columns:(112pt,1fr),align:horizon,k,if x=="" {box(width:275pt,height:.5pt,fill:black)}else{block(width:275pt,above:0pt,below:0pt,stroke:(bottom:.5pt),safe(x,268pt))})
 let cover(q)={
  v(75pt*q)
  align(center,text(font:zh-sans,size:26pt,weight:"bold")[杏林学院创新创业课程建设项目])
  v(38pt*q)
  align(center,text(font:zh-sans,size:36pt,weight:"bold")[结项报告书])
  v(148pt*q)
  pad(left:66pt,right:15pt,{
   set text(font:zh-sans,size:15pt)
   for (a,x) in (([课程名称：],meta.title),([项目负责人：],n(lead)),([所在学部：],dep),([联系电话：],p("phone")),([申请日期：],p("date"))){
    field(a,x);v(16pt*q)
   }
  })
  v(125pt*q)
  align(center,text(font:zh-sans,size:16pt)[教务处])
  v(13pt*q)
  align(center,text(font:zh-sans,size:16pt)[二〇二六年十月制])
 }
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"a4",margin:(x:56.7pt,y:72pt))
 set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:9pt,spacing:9pt)
 context {
  let fit(l:0.0,r:1.0,n:8)={let b=(l+r)/2;if n==0{l}else if measure(block(width:481.9pt,cover(b))).height < 690pt{fit(l:b,r:r,n:n - 1)}else{fit(l:l,r:b,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 let cell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let pure(x)=table.cell(breakable:false,{set par(leading:5pt,spacing:5pt);x})
 let head(a,x)=block(sticky:true,above:12pt,below:6pt,text(font:zh-sans,size:15pt,[#a#h(1.55em)#x]))
 let frame(x)=block(width:100%,inset:6pt,stroke:.55pt,above:0pt,below:0pt,breakable:true,x)
 let room(h,x)=context {let z=measure(block(width:470pt,x)).height;x;if z < h{v(h - z)}}
 let major(x)=text(weight:"bold",x)
 head([一、],[课程基本信息])
 table(columns:(82.2pt,1fr),stroke:.55pt,align:(center+horizon,left+horizon),inset:(x:5pt,y:3pt),
  cell(21pt,major[中文名称]),safe(meta.title,375pt),
  cell(21pt,major[立项年月]),safe(p("started"),375pt),
  cell(42pt,major[学时]),stack(dir:ttb,spacing:8pt,[共　#safe(at(stats,0),50pt)　学时],[其中理论学时　#safe(at(stats,1),50pt)　学时，实验学时　#safe(at(stats,2),50pt)　学时，实践学时　#safe(at(stats,3),50pt)　学时]),
  cell(21pt,major[学分]),safe(at(stats,4),375pt))
 head([二、],[团队成员信息（含负责人）])
 let widths=(70pt,45pt,57pt,70pt,108pt,1fr)
 table(columns:widths,stroke:.55pt,align:center+horizon,inset:(x:5pt,y:3pt),
  table.header(..([姓名],[年龄],[学历],[职称],[所在单位],[学科及研究方向]).map(x=>cell(21pt,major(x)))),
  ..range(calc.max(if authors.len()==0 {5}else{0},authors.len())).map(i=>{
   let a=authors.at(i,default:(:))
   let d=at(team,i)
   let d=if d==""{()}else{d}
   (pure(cell(21pt,safe(n(a),59pt))),pure(safe(at(d,0),35pt)),pure(safe(at(d,1),46pt)),pure(safe(at(d,2),59pt)),pure(safe(u(a),97pt)),pure(safe(at(d,3),118pt)))
  }).flatten())
 let section(a,t,guide,key,height)={
  head(a,t)
  frame({
    block(sticky:true,below:8pt,major(guide))
    if s(key)==[]{cell(height,[])}else{room(height,s(key))}
    if key=="body" and (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
  })
 }
 section([三、],[课程建设概况],[（简要介绍课程目标、教学内容、教学方法等）],"body",190pt)
 section([四、],[建设目标完成情况],[（对照立项合同书，逐项说明完成情况，包括教学资源建设、教学改革、实践环节等）],"goals",455pt)
 head([五、],[教学实施与成效])
 frame({
  for (a,k) in (([（一）教学运行情况（授课周期、班级数、学生人数、教学反馈等）],"running"),([（二）学生成果清单（参赛情况、获奖情况、作品展示等，可附表）],"students"),([（三）教学成果与社会影响（如教材出版、媒体报道、校内外展示等）],"impact")){
   if s(k)==[]{
    block(breakable:false,above:6pt,below:0pt,{a;v(155pt)})
   }else{block(sticky:true,above:6pt,below:6pt,a);room(155pt,s(k))}
  }
  s("appendix")
 })
 head([五、],[经费使用情况])
 let whole(x)=table.cell(colspan:2,align:left+horizon,x)
 table(columns:(342pt,1fr),stroke:.55pt,inset:(x:6pt,y:4pt),align:center+horizon,
  table.header(whole(major[立项批准经费（万元）：#safe(p("approved"),154pt)]),major[经费支出项目],major[金额（万元）]),
  ..range(calc.max(6,funds.len())).map(i=>{
   let x=at(funds,i)
   let x=if x=="" {()}else{x}
   (pure(cell(19pt,safe(at(x,0),330pt))),pure(safe(at(x,1),127pt)))
  }).flatten(),major[已使用经费合计],safe(p("used"),128pt))
 head([六、],[项目验收意见])
 let signed(x)=block(width:100%,breakable:false,align(right,stack(dir:ttb,spacing:10pt,x,[年　　月　　日])))
 block(width:100%,breakable:false,frame({major[所在学部意见];v(117pt);signed(major[主管领导（签名）：])}))
 block(width:100%,breakable:false,frame({major[学院验收意见];v(145pt);signed([])}))
}
