#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let lead=authors.at(0,default:(:))
 let n(a)=a.at("name",default:"")
 let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let g(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
 let p(k)=if blind{""}else{g(k)}
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").filter(y=>y!="").map(split)
 let safe(x,w)=context {
  let v=if x==none{""}else{str(x)}
  for k in v.matches(regex("[!-~]+|[^!-~]+")){
   let z=k.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let buf="";for c in z.clusters(){if buf!="" and measure(text(buf+c)).width>w{text(buf);linebreak();buf=c}else{buf+=c}};text(buf)}
  }
 }
 let kind=g("kind")
 let dirs=("语言文字事业改革发展与国家语言能力建设（语言文字治理与语言能力建设）","红色语言文化与思政育人","中华优秀语言文化与齐鲁文脉传承发展（齐鲁文脉与地方语言文化传承）","语言数据基础设施、数字中文与人工智能赋能（语言数据、数字中文与人工智能应用）","全民语言文化素养提升与语言文字试点建设","齐鲁语言文化对外传播与关键领域语言服务")
 let kinds=("“十五五”中长期研究课题","2027年度研究课题","实践活动类项目")
 let forms=("研究报告","咨政报告","数据集或语料库","知识图谱","标准规范","课程资源","实施手册","软件工具","模型或智能体","实践案例","论文或专著","其他")
 let chosen(k)=g(k).replace("；",";").split(";")
 let ks=chosen("directions")
 let fs=chosen("forms")
 let slot(k)=slots.at(k,default:[])
 let c(x,i)=x.at(i,default:"")
 let lead-info=split(p("lead_info"))
 let members=rows(p("members"))
 let unit=if p("unit")==""{u(lead)}else{p("unit")}
 let mark(a,t)={box(width:9pt,height:9pt,stroke:.55pt,baseline:1pt,if a{align(center,text(font:zh-sans,size:7pt)[✓])});h(3pt);t}
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let C(x)=table.cell(breakable:false,x)
 let span(i,x)=table.cell(colspan:i,align:left+horizon,x)
 let heading(x)=block(sticky:true,above:0pt,below:10pt,pad(left:26pt,text(font:zh-sans,size:15.5pt,x)))
 let frame(x)=block(width:100%,stroke:.55pt,above:0pt,below:0pt,inset:9pt,breakable:true,x)
 let label-vertical(x)=stack(dir:ttb,spacing:10pt,..x.clusters())
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"a4",margin:(x:51pt,top:72pt,bottom:87pt))
 set text(font:zh-serif,size:11pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:7pt,spacing:7pt)
 let cover(q)={
  pad(left:27pt,text(font:zh-sans,size:15.5pt)[附件 2])
  v(111pt*q)
  align(center,text(size:21.5pt,weight:"bold")[山东省语言文字科研项目申报书])
  v(199pt*q)
  pad(left:97pt,right:35pt,{
   set text(size:14pt)
   for (k,x) in (([项 目 编 号],p("code")),([项 目 名 称],meta.title),([项 目 负 责 人],n(lead)),([负责人所在单位],unit),([填 表 日 期],p("fill_date"))){
    grid(columns:(108pt,1fr),align:horizon,k,block(width:226pt,above:0pt,below:0pt,stroke:(bottom:.45pt),hc(14pt,safe(x,221pt))))
    v(13pt*q)
   }
  })
  v(91pt*q)
  align(center,text(size:14pt)[2026年制])
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:493pt,cover(m))).height < 660pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 heading[一、数据表]
 {
 set block(spacing:0pt)
 table(columns:(72pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:5pt,top:2pt,bottom:6pt),
  hc(23pt,[课题名称]),table.cell(align:left+horizon,safe(meta.title,404pt)),
  hc(24pt,[项目类别]),table.cell(align:left+horizon,kinds.enumerate().map(((i,x))=>mark(kind=="k"+str(i+1),x)).join([　])),
  hc(113pt,[项目方向]),table.cell(align:left+horizon,stack(dir:ttb,spacing:2pt,..dirs.enumerate().map(((i,x))=>mark(str(i+1) in ks,x)))))
 let L(i,w)=safe(c(lead-info,i),w)
 table(columns:(45pt,88pt,41pt,49pt,41pt,51pt,63pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt),
  hc(29pt,[负责人姓名]),safe(n(lead),81pt),[性别],L(0,42pt),[民族],L(1,44pt),[出生日期],if c(lead-info,2)==""{[年 月 日]}else{L(2,105pt)})
 table(columns:(67pt,89pt,58pt,95pt,60pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt),
  hc(13pt,[行政职务]),L(3,82pt),[专业职务],L(4,88pt),[研究专长],L(5,114pt),
  hc(17pt,[最后学历]),L(6,82pt),[最后学位],L(7,88pt),[担任导师],L(8,114pt))
 table(columns:(67pt,1fr,75pt,128pt),stroke:.55pt,align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt),
  hc(29pt,[所在市]),L(9,215pt),[所属系统],L(10,121pt),
  hc(13pt,[工作单位]),safe(unit,215pt),[联系电话],L(11,121pt),
  hc(13pt,[通讯地址]),L(12,215pt),[邮政编码],L(13,121pt))
 let team-head=([姓名],[性别],[出生年月],[专业职务],[研究专长],[工作单位])
 let team-widths=(29pt,61pt,42pt,55pt,78pt,66pt,1fr)
 if authors.len() <= 1{
  table(columns:team-widths,stroke:.55pt,align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt),
    table.cell(rowspan:11,label-vertical("主要参加者")),hc(28pt,team-head.first()),..team-head.slice(1),
    ..range(10).map(_=>(hc(13pt,[]),[],[],[],[],[])).flatten())
 }else{
  table(columns:team-widths,stroke:.55pt,align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt),
   table.header(hc(28pt,[主要参加者]),..team-head),
   ..range(authors.len() - 1).map(i=>{
    let a=authors.at(i+1)
    let t=members.at(i,default:())
    (C(hc(13pt,[])),C(safe(n(a),54pt)),C(safe(c(t,0),35pt)),C(safe(c(t,1),48pt)),C(safe(c(t,2),71pt)),C(safe(c(t,3),59pt)),C(safe(u(a),151pt)))
   }).flatten())
 }
 block(breakable:false,{
  set block(spacing:0pt)
  table(columns:(72pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:5pt,top:2pt,bottom:6pt),
   hc(45pt,[预期成果]),table.cell(align:left+horizon,forms.enumerate().map(((i,x))=>mark(str(i+1) in fs,x)).join([　])))
  table(columns:(158pt,92pt,105pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:5pt,top:2pt,bottom:6pt),
   hc(34pt,[申请经费（单位：万元）]),safe(p("funds"),81pt),[预计完成时间],if g("finish_date")==""{[年 月 日]}else{safe(g("finish_date"),125pt)})
 })
 }
 pagebreak(weak:true)
 let design-lines=("本表参照以下提纲撰写，要求逻辑清晰，主题突出。",
   "1．[研究背景]  项目对接的国家战略、语言文字事业重点任务、山东经济社会发展需求以及拟解决的实际问题。",
   "2． [研究内容]  研究对象、山东样本、实施场景、主要任务及重点难点。",
   "3． [思路方法]  研究方法、数据来源、技术路线、实施步骤、协同机制及可行性。",
   "4．[研究基础]  项目负责人及团队已有研究成果、数据资源、实践经验、试点条件和合作基础。",
   "5．[创新之处]  在学术思想、学术观点、研究方法等方面的特色和创新，和同类研究相比所具优势和特点。",
   "6． [预期成果]  拟形成的成果类型、量化指标、服务对象、试点应用和复制推广安排。")
 let conditions-lines=("本表参照以下提纲撰写，要求填写内容真实准确。","1．[研究基础]  项目负责人及团队已有研究成果、数据资源、实践经验、试点条件和合作基础","2． [承担项目]  项目负责人及团队曾承担的科研项目情况，包括项目名称、资助机构、资助金额、结项情况、研究起止时间等。","3． [条件保障]  完成本课题的时间保证、资料设备、科研手段等科研条件。","4． [数据安全、知识产权和科研伦理说明] 涉及语料、数据库、大语言模型、智能体、未成年人或个人信息的项目，应说明数据来源、授权情况、知识产权、安全管理和伦理审查安排（不涉及的可填写“无”）。")
 let argument(name,lines,x,aux:false)={
  let argument-content={
   heading(name)
   set text(size:12pt)
   set par(leading:5pt,spacing:5pt)
   for (i,line) in lines.enumerate(){
    pad(left:1pt,block(above:0pt,below:1pt,{
     let mark=line.match(regex("^.*?\\]"))
     if i==0{text(weight:"bold",line)}
     else if mark==none{line}
     else{text(weight:"bold",mark.text);line.slice(mark.end)}
    }))
   }
   x
   if aux and slots.at("bibliography",default:none) not in (none,[]){render-bib(slots.bibliography)}
  }
  context {
   let z=measure(block(width:475pt,argument-content)).height
   if z < 618pt{block(width:100%,height:640pt,inset:9pt,stroke:.55pt,breakable:false,argument-content)}
   else{frame(argument-content)}
  }
 }
 argument([二、项目设计论证],design-lines,slot("body"),aux:true)
 pagebreak(weak:true)
 argument([三、完成项目的条件和保证],conditions-lines,slot("conditions"))
 pagebreak(weak:true)
 heading[四、预期研究成果]
 let results(k,shape,hs,header,widths)={
  let rs=rows(g(k))
  if rs.len()==0{
   table(columns:widths,stroke:.55pt,align:center+horizon,inset:(x:4pt,top:2pt,bottom:6pt),
    table.cell(rowspan:hs.len()+1,label-vertical(shape)),hc(27pt,header.first()),..header.slice(1),
    ..hs.map(h=>(hc(h,[]),..range(header.len()-1).map(_=>[]))).flatten())
  }else{
   table(columns:widths,stroke:.55pt,align:center+horizon,inset:(x:4pt,top:2pt,bottom:6pt),
    table.header(hc(27pt,shape),..header),
    ..rs.map(a=>{
      (C(hc(25pt,[])),..range(header.len()).map(j=>C(safe(if blind and j==header.len() - 1{""}else{c(a,j)},widths.at(j+1) - 11pt))))
    }).flatten())
  }
 }
 results("progress_rows","主要阶段性成果",(25pt,25pt,25pt,25pt,25pt,25pt,36pt),([序号],[研究阶段（起止时间）],[阶段成果名称],[成果形式],[承担者]),(28pt,50pt,132pt,125pt,70pt,88pt))
 results("final_rows","最终研究成果",(50pt,57pt,58pt,65pt,65pt),([序号],[完成时间],[最终成果名称],[成果形式],[预计字数],[参加者]),(28pt,50pt,85pt,128pt,65pt,61pt,76pt))
 slot("appendix")
 pagebreak(weak:true)
 heading[五、课题负责人承诺书]
 block(breakable:false,frame({
  set text(size:14pt)
  set par(leading:17pt,spacing:17pt,first-line-indent:2em)
  text("本人保证本申请书填报内容真实，不存在任何知识产权争议。如获准立项，本人将严格遵守省语委科研项目管理的各项规定，按计划认真开展研究工作，并按要求及时报送中期检查、结项等相关材料。同意项目成果可用于宣传、学术推广和相关活动。因填报内容失实、违反规定造成的一切后果均由本人承担。")
  v(10pt)
  pad(left:315pt,stack(dir:ttb,spacing:5pt,[课题负责人签字：],[年　月　日]))
  v(4pt)
 }))
 v(20pt)
 heading[六、课题负责人所在单位审核意见]
 block(breakable:false,frame({
  text("申请书所填写的内容是否属实；该课题负责人和参加者的政治业务素质是否适合承担本课题的研究工作；本单位能否提供完成本课题所需的时间和条件；本单位是否同意本课题的管理任务和信誉保证。")
  v(78pt)
  grid(columns:(1fr,1fr),align:center,[单位科研管理部门公章],[单位公章],[年　月　日],[年　月　日],row-gutter:13pt)
 }))
 v(15pt)
 heading[七、山东省教育厅语言文字管理部门审查意见]
 block(breakable:false,frame({
  [山东省教育厅语言文字管理部门审查意见：]
  v(18pt)
  pad(left:282pt,stack(dir:ttb,spacing:13pt,[公　章],[年　月　日]))
  v(17pt)
 }))
}
