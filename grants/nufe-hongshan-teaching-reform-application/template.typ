#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 let blind=meta.is_blind
 let a=if blind{()}else{meta.authors}
 let g(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
 let p(k)=if blind{""}else{g(k)}
 let n(x)={let v=x.at("name",default:"");if v==none{""}else{v}}
 let unit(x)=x.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let s(k)=slots.at(k,default:[])
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").map(split)
 let c(t,j)=t.at(j,default:"")
 let k=g("lead_count");let lead-count=calc.min(a.len(),if k in ("1","2","3","4"){int(k)}else{1})
 let leads=a.slice(0,lead-count)
 let team=a.slice(lead-count)
 let lead=a.at(0,default:(:))
 let ld=rows(p("leaders"))
 let tm=rows(p("team"))
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:a.map(n))
 set page(paper:"a4",margin:(left:57pt,right:57pt,top:57pt,bottom:57pt))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:10pt,spacing:10pt)
 let safe(x,w)=context{
  let y=if x==none{""}else{str(x)}
  for m in y.matches(regex("[!-~]+|[^!-~]+")){
   let z=m.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let b="";for c in z.clusters(){if b!="" and measure(text(b+c)).width>w{text(b);linebreak();b=c}else{b+=c}};text(b)}
  }
 }
 let room(h,w,x)=context{let y=measure(block(width:w,x)).height;x;if y < h{v(h - y)}}
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:5.5pt,breakable:true,x)
 let H(x)=block(sticky:true,above:0pt,below:10pt,text(font:zh-sans,size:14pt,x))
 let B(t,k,h)=F({H(t);room(h,469pt,s(k))})
 let cover(q)={
  set text(font:zh-sans,size:15pt)
  v(12pt*q)
  text(size:24pt,weight:"bold")[附件 2：]
  v(8pt*q)
  grid(columns:(1fr,214pt),[],table(columns:(67.5pt,39pt,107.5pt),stroke:.5pt,inset:4pt,align:center+horizon,
   ..([项目类别],[级别],[项目编号],safe(g("category"),59pt),[校级],safe(p("topic_code"),99pt)).map(j=>hc(23pt,text(size:14pt,j)))))
  v(29pt*q)
  align(center,text(size:24pt)[南京财经大学红山学院])
  v(31pt*q)
  align(center,text(size:26pt,tracking:.14em)[教学改革课题])
  v(60pt*q)
  align(center,text(size:36pt)[申　报　书])
  v(66pt*q)
  let field(k,y)=grid(columns:(112pt,1fr),align:horizon,k,block(width:275pt,above:0pt,below:0pt,hc(20pt,safe(y,275pt))))
  pad(left:86pt,{
   field([课题名称：],meta.title);v(26pt*q)
   field([课题主持人：],leads.map(n).join("、"));v(26pt*q)
   field([部　　门：],if p("department")==""{unit(lead)}else{p("department")});v(26pt*q)
   field([联系电话：],p("phone"));v(26pt*q)
   field([申请日期：],p("date"))
  })
  v(45pt*q)
  align(center,[南京财经大学红山学院教务处制])
  v(15pt*q)
  align(center,[二○二六年十一月])
 }
 context{
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:481pt,cover(m))).height < 725pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 v(39pt)
 align(center,text(font:zh-sans,size:16pt)[填表说明])
 v(37pt)
 {
  set text(font:(latin-serif,zh-serif).flatten(),size:16pt)
  set par(leading:7pt,spacing:13.8pt,first-line-indent:(amount:1.3em,all:true))
  for t in ("1. 项目类别、项目编号务必填写完整，项目编号是附件1中编号，如：3-1。项目类别请填重点课题或一般课题。","2. 课题主持人不超过4人，课题项目组成员不超过10人。相关材料需经学院或部门审核，确属真实无误后签署意见，加盖部门公章。","3. 申报书正文用宋体小四号字体填写，各栏目空间填写时可根据实际需要调节。封面用黑体小三号字体填写。","4. “资金运用”栏目须填写具体使用项目及对应金额，资金使用分类列示，确保金额分配合理，金额单位统一为元。"){t;parbreak()}
 }
 pagebreak(weak:true)
 v(72pt)
 align(center,text(font:zh-sans,size:16pt)[项目主持人情况])
 v(7pt)
 {
  set text(size:14pt)
  table(columns:(26pt,70pt,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
   table.cell(rowspan:2,[项\目]),hc(23pt,[名 称]),safe(meta.title,375pt),
   hc(23pt,[经费申请]),safe(p("fund"),375pt))
  for i in range(calc.max(1,leads.len())){
   let a=leads.at(i,default:(:));let t=ld.at(i,default:())
   table(columns:(26pt,70pt,70pt,50pt,61pt,66pt,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
    table.cell(rowspan:2,[]),hc(23pt,[姓 名]),safe(n(a),62pt),[性别],safe(c(t,0),53pt),[出生年月],safe(c(t,1),128pt),
    hc(54pt,[专业技术\职务]),safe(c(t,2),62pt),[行政\职务],safe(c(t,3),53pt),[所从事\专业],safe(c(t,4),128pt))
   table(columns:(26pt,70pt,1fr),stroke:.5pt,inset:4pt,align:(center+horizon,center+horizon,left+top),
    table.cell(rowspan:2,[项\目\主\持\人]),[主要\教学\工作\简历],room(167pt,377pt,if blind{[]}else{s("leader-cv-"+str(i+1))}),
    [主要\教育\教学\研究\领域\及\成果],room(260pt,377pt,if blind{[]}else{s("leader-results-"+str(i+1))}))
   if i+1 < leads.len(){pagebreak(weak:true)}
  }
 }
 pagebreak(weak:true)
 v(40pt)
 align(center,text(font:zh-sans,size:16pt)[项目主要成员情况])
 v(7pt)
 {
  set text(size:14pt)
  set par(leading:6pt,spacing:6pt)
  let count=if team.len()==0{18}else{team.len()}
  table(columns:(26pt,58pt,47pt,49pt,45pt,45pt,81pt,72pt,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
   table.header([],..([姓 名],[年龄],[技术\职务],[行政\职务],[所在\部门],[主要研究\领域],[承担工作],[签章]).map(x=>hc(69pt,x))),
   ..range(count).map(i=>{
    let a=team.at(i,default:(:));let t=tm.at(i,default:())
    let chars="项目组主要成员情况".clusters()
    let t0=int(calc.floor(i * chars.len() / count))
    let t1=int(calc.floor((i+1) * chars.len() / count))
    let side=if i+1==count{table.cell(stroke:(top:none,bottom:.5pt,left:.5pt,right:.5pt),stack(dir:ttb,spacing:4pt,..chars.slice(t0,t1)))}else{table.cell(stroke:(top:none,bottom:none,left:.5pt,right:.5pt),stack(dir:ttb,spacing:4pt,..chars.slice(t0,t1)))}
    (side,hc(if team.len()==0 and i==count - 1{62.5pt}else{16.5pt},safe(n(a),50pt)),safe(c(t,0),39pt),safe(c(t,1),41pt),safe(c(t,2),37pt),safe(unit(a),37pt),safe(c(t,3),73pt),safe(c(t,4),64pt),[])
   }).flatten())
 }
 pagebreak(weak:true)
 v(30pt)
 F({H[一、立项依据及目标];H[1、现状与背景分析（包括已有研究实践基础）];room(550pt,469pt,s("body"));if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography)}})
 pagebreak(weak:true)
 v(15pt)
 B([2、研究内容、目标、要解决的问题和主要特色],"objectives",650pt)
 pagebreak(weak:true)
 B([3、研究的思路、过程与方法],"methods",323pt)
 B([4. 预期效果与具体成果],"outcomes",323pt)
 pagebreak(weak:true)
 B([二、具体安排及进度],"plan",337pt)
 v(16pt)
 F({
  H[三、经费概算]
  H[（一）资金来源：]
  for (t,k) in (([1. 校教改专项经费],"fund-school"),([2. 部门配套],"fund-dept"),([3. 其他],"fund-other")){
   grid(columns:(134pt,1fr),t,safe(g(k),334pt));v(9pt)
  }
  H[（二）资金运用：]
  for i in range(1,4){H([#i.]);room(20pt,469pt,s("expense-"+str(i)))}
 })
 pagebreak(weak:true)
 let sig={
  pad(left:15pt,grid(columns:(154pt,1fr),[单位（盖章）],[负责人（签章）]));
  v(17pt);pad(left:135pt,[年　 月　 日])
 }
 block(breakable:false,above:0pt,below:0pt,F({H[四、项目主持人所在部门意见及配套支持];v(253pt);sig}))
 block(breakable:false,above:0pt,below:0pt,F({H[五、校教学委员会意见];v(208pt);sig}))
 context{let t=s("appendix");if measure(block(width:469pt,t)).height>0pt{pagebreak(weak:true);t}}
}
