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
 let a=if blind{()}else{meta.authors}
 let lead=a.at(0,default:(:))
 let n(x)={let z=x.at("name",default:"");if z==none{""}else{z}}
 let g(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
 let p(k)=if blind{""}else{g(k)}
 let u(x)=x.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let s(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 12pt)
   content
  }
 }
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").filter(v=>v!="").map(split)
 let c(x,i)=x.at(i,default:"")
 let l=split(p("leader"))
 let co=split(p("partner"))
 let m=rows(p("team"))
 let kx=rows(p("key_people"))
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:a.map(n))
 set page(paper:"a4",margin:(left:76.6pt,right:76.6pt,top:101pt,bottom:102pt))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt)
 show figure.where(kind:"proof"):set block(above:5pt,below:5pt)
 show figure.where(kind:"algorithm"): it=>block(above:6pt,below:6pt,{
  show line:rule=>block(above:3pt,below:3pt,rule)
  it
 })
 show raw.where(block:true):set block(above:5pt,below:5pt)
 let safe(x,w)=context{
  let y=if x==none{""}else{str(x)}
  for t in y.matches(regex("[!-~]+|[^!-~]+")){
   let z=t.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let b="";for k in z.clusters(){if b!="" and measure(text(b+k)).width>w{text(b);linebreak();b=k}else{b+=k}};text(b)}
  }
 }
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let room(h,w,x)=context{let y=measure(block(width:w,x)).height;x;if y < h{v(h - y)}}
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.45pt,inset:5.5pt,breakable:true,x)
 let H(t)=block(sticky:true,above:0pt,below:8pt,text(font:zh-sans,size:14pt,t))
 let P(x)=block(width:100%,above:0pt,below:0pt,stroke:.45pt,inset:(x:4pt,top:4pt,bottom:6pt),breakable:true,x)
 let C(x)=table.cell(breakable:false,x)
 let group(t,w,rows)=table(columns:w,stroke:.43pt,inset:(x:3.2pt,top:2.8pt,bottom:6pt),align:center+horizon,
  table.cell(rowspan:rows.len(),t),..rows.flatten())
 let cover(q)={
  text(font:zh-sans,size:16pt)[附件 1]
  v(40pt*q)
  align(center,{
   set text(font:zh-serif,size:26pt,weight:"bold")
   set par(leading:5.5pt,spacing:5.5pt)
   [安徽省教育厅人文社会科学类#linebreak()科学研究项目#linebreak()（创新团队项目）]
  })
  v(44pt*q)
  align(center,text(font:zh-serif,size:36pt,weight:"bold")[申 请 书])
  v(36pt*q)
  set text(size:16pt)
  let line(t,x)=grid(columns:(118pt,1fr),align:horizon,t,block(width:240pt,above:0pt,below:0pt,stroke:(bottom:.45pt),hc(18pt,x)))
  pad(left:64pt,{
   line([团队名称],safe(meta.title,239pt));v(11pt*q)
   line([团队带头人],safe(n(lead),239pt));v(11pt*q)
   line([所属高校],[#safe(if p("university")==""{u(lead)}else{p("university")},153pt) #h(8pt) （盖章）]);v(11pt*q)
   line([通讯地址],safe(p("address"),239pt));v(11pt*q)
   line([联系电话],safe(p("phone"),239pt));v(11pt*q)
   line([申报日期],safe(p("date"),239pt))
  })
  v(95pt*q)
  align(center,text(font:zh-kai)[安徽省教育厅 制])
  v(15pt*q)
  align(center,text(font:zh-kai)[2026 年 12 月])
 }
 context{
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:442pt,cover(m))).height < 635pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 v(6pt)
 H[一、基本信息]
 set block(spacing:0pt)
 let vert(t)=stack(dir:ttb,spacing:8pt,..t.clusters())
 group(vert("团队情况"),(26pt,108pt,1fr),(
  (hc(29.8pt,[团队名称]),safe(meta.title,300pt)),
  (hc(31.6pt,[所依托研究平台或高峰学科]),safe(p("platform"),300pt)),
 ))
 group(vert("团队带头人"),(26pt,46pt,39pt,43pt,45pt,52pt,56pt,52pt,1fr),(
  (hc(22pt,[姓名]),safe(n(lead),32pt),[性别],safe(c(l,0),38pt),[出生日期],safe(c(l,1),45pt),[民族],safe(c(l,2),74pt)),
  (hc(22pt,[学历]),table.cell(colspan:3,safe(c(l,3),134pt)),[学位],table.cell(colspan:3,safe(c(l,4),137pt))),
  (hc(22pt,[职称]),table.cell(colspan:3,safe(c(l,5),134pt)),[职务],table.cell(colspan:3,safe(c(l,6),137pt))),
  (hc(34pt,[毕业院校]),table.cell(colspan:7,safe(c(l,7),357pt))),
  (table.cell(colspan:4,hc(36.9pt,[所在工作单位#linebreak()（院、系、所、实验室、中心）])),table.cell(colspan:4,safe(u(lead),175pt))),
  (hc(22pt,[电话]),table.cell(colspan:3,safe(p("phone"),134pt)),[电子邮箱],table.cell(colspan:3,safe(c(l,8),137pt))),
 ))
 group(vert("合作单位"),(26pt,46pt,135pt,63pt,1fr),(
  (hc(22pt,[名称]),table.cell(colspan:3,safe(c(co,0),360pt))),
  (hc(22pt,[联系人]),safe(c(co,1),128pt),[电子邮箱],safe(c(co,2),163pt)),
  (hc(22pt,[电话]),table.cell(colspan:3,safe(c(co,3),360pt))),
 ))
 {
  set par(leading:3.6pt,spacing:3.6pt)
  let count=if a.len()==0{7}else{a.len()}
  let chars="创新团队构成情况".clusters()
  table(columns:(26pt,56pt,48pt,62pt,62pt,78pt,52pt,1fr),stroke:.43pt,inset:(x:3.2pt,top:2.8pt,bottom:6pt),align:center+horizon,
   table.header([],..([姓名],[性别],[出生年月],[职称],[工作单位],[团队分工],[本人签字])),
   ..range(count).map(i=>{
    let b=a.at(i,default:(:));let t=m.at(i,default:())
    let lo=int(calc.floor(i*chars.len()/count));let hi=int(calc.floor((i+1)*chars.len()/count))
    (table.cell(stroke:(left:.43pt,right:.43pt,top:none,bottom:if i+1==count{.43pt}else{none}),stack(dir:ttb,spacing:1pt,..chars.slice(lo,hi))),
     ..(hc(15.3pt,safe(n(b),49pt)),safe(c(t,0),41pt),safe(c(t,1),55pt),safe(c(t,2),55pt),safe(u(b),71pt),safe(c(t,3),45pt),[]).map(C))
   }).flatten())
 }
 let stat=split(p("numbers"))
 block(breakable:false,above:0pt,below:0pt,table(columns:(63pt,1fr,1fr,1fr,1fr,1fr,1fr),stroke:.43pt,inset:(x:3.2pt,top:2.8pt,bottom:6pt),align:center+horizon,
  ..([总人数],[高级],[中级],[初级],[博士后],[博士],[硕士]),..range(7).map(i=>hc(14.3pt,safe(c(stat,i),50pt)))))
 pagebreak(weak:true)
 H[二、创新团队的基本情况]
 P[简述创新团队形成的背景，团队依托的研究平台基地等情况，团队人员年龄、学历学位结构情况，发展目标情况等（2000 字以内）。]
 F({room(109pt,430pt,s("body"));if slots.at("bibliography",default:none) not in (none,[]){render-bib(slots.bibliography)}})
 v(6pt)
 H[三、主要学术成绩、创新点、经济社会效益及标志性成果]
 P[着重阐述近五年来在国内外同行中所处的水平、优势和特色，在科学研究及其影响力、社会贡献、经济效益等方面情况，主要标志性成果（3 项）（5000 字以内）。]
 F(room(354pt,430pt,s("achievements")))
 pagebreak(weak:true)
 H[四、创新团队带头人简介]
 P[简述大学以后学历、主要学术任职、主要科研工作经历，包括近五年主持或参加的部省级以上重大科研项目以及所获各种人才计划或基金的资助情况等（1000 字以内）。]
 F({room(285pt,430pt,if blind{[]}else{s("leader-cv")});block(above:8pt,below:20pt,breakable:false,pad(left:303pt,[本人签名：]));v(58pt)})
 H[五、研究骨干简介（不少于 5 人）]
 table(columns:(66pt,82pt,107pt,1fr),stroke:.43pt,inset:(x:3pt,top:3pt,bottom:6pt),align:center+horizon,
  table.header([姓名],[学历、职务],[主要学术任职],[主要科研工作经历]),
  ..range(if kx.len()==0{6}else{kx.len()}).map(i=>{
   let t=kx.at(i,default:())
   (hc(14.5pt,safe(c(t,0),59pt)),safe(c(t,1),75pt),safe(c(t,2),100pt),safe(c(t,3),179pt)).map(C)
  }).flatten())
 pagebreak(weak:true)
 H[六、创新团队成员合作研究的成果（近五年主要论文、专著、研究报告、获奖目录、国家或行业标准）]
 let result(t, heads, k, widths, h)={
  let x=rows(p(k))
  let cc=widths.len()
  table(columns:(36pt,..widths),stroke:.43pt,inset:(x:3pt,top:3pt,bottom:6pt),align:center+horizon,
   table.header(t,..heads.map(v=>hc(h,v))),
   ..range(if x.len()==0 and k in ("reports","awards","standards"){2}else{calc.max(1,x.len())}).map(i=>{
    let y=x.at(i,default:())
    ([],..range(cc).map(j=>C(hc(21pt,safe(c(y,j),widths.at(j) - 7pt)))))
   }).flatten(),
   [],table.cell(colspan:cc,hc(21pt,[……（不超过 10 项）])))
 }
 result([论 文],([作者],[年份],[题目],[期刊（影响因子）],[卷（页）],[引用次数]),"papers",(57pt,44pt,92pt,75pt,57pt,80pt),31pt)
 result([专 著],([著者],[年份],[书名],[出版社],[引用次数]),"books",(57pt,44pt,92pt,75pt,137pt),22pt)
 result([研究报告],([作者],[年份],[名称],[领导批示情况],[党委政府职能部门应用情况]),"reports",(57pt,44pt,92pt,75pt,137pt),40pt)
 result([获 奖],([获奖项目名称],[奖励类别],[获奖等级],[授予单位],[获奖时间],[获奖者名单]),"awards",(64pt,47pt,80pt,76pt,58pt,80pt),37pt)
 result([行业标准],([起草人],[年份],[标准名称],[主要内容],[标准编号],[实施情况]),"standards",(64pt,47pt,80pt,76pt,58pt,80pt),22pt)
 pagebreak(weak:true)
 H[七、拟开展的研究工作]
 P[1. 研究内容（着重阐述研究团队开展的研究工作的创新性构思、主要研究方向和初步研究方案等，可以分方向撰写）]
 F(room(188pt,430pt,s("project-work")))
 P[2. 研究成果（建设期内计划发表的论文、论著，争取国家、省级课题及其成果、影响力及社会经济效益等）]
 F(room(129pt,430pt,s("expected")))
 P[3. 带动学科建设、培养研究团队方面的目标]
 F(room(128pt,430pt,s("capacity")))
 pagebreak(weak:true)
 v(9pt)
 H[八、经费预算（金额单位：万元）]
 let money=split(g("budget"))
 table(columns:(359pt,1fr),stroke:.43pt,inset:3.2pt,align:(left+horizon,center+horizon),
  align(center,hc(35pt,[预算科目])),[总经费],..([1.设备费],[2.业务费],[3.劳务费],[合计]).enumerate().map(((i,t))=>(hc(20pt,t),safe(c(money,i),74pt))).flatten())
 F({
  [备注（根据实际情况填写上述预算科目；若需购入单价超过 1 万元的设备，请在此列出详细清单）]
  room(76pt,430pt,s("budget-note"))
 })
 v(4pt)
 let sign(t,x,w,height)=block(breakable:false,above:0pt,below:0pt,{
  H(t)
  F({v(height);pad(left:x,w);v(6pt);pad(left:373pt,box([年#h(8pt)月#h(8pt)日]))})
 })
 sign([九、学校科研管理部门意见],68pt,[负责人签章　　　　科研管理部门（盖章）],94pt)
 sign([十、高校党委对申请者的科研业绩、发展潜力、预期目标、工作表现、科研作风和意识形态等审查意见],317pt,[依托高校（盖章）],87pt)
 pagebreak(weak:true)
 sign([十一、合作单位对申请者科研业绩、发展潜力、预期目标、工作表现、科研作风和意识形态等审查意见],225pt,[合作单位（盖章）],95pt)
 context{let x=s("appendix");if measure(block(width:430pt,x)).height>0pt{pagebreak(weak:true);x}}
}
