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
 let n(x)={let y=x.at("name",default:"");if y==none{""}else{y}}
 let lead=a.at(0,default:(:))
 let team=a.slice(calc.min(1,a.len()))
 let unit(x)=x.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let g(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
 let p(k)=if blind{""}else{g(k)}
 let s(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   content
  }
 }
 let split(x)=x.replace("｜","|").split("|")
 let ld=split(p("leader"))
 let td=p("team").replace("；",";").split(";").map(split)
 let c(t,i)=t.at(i,default:"")
 show: oni-academic-defaults
 set document(title:meta.title,author:a.map(n))
 set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 show heading: set text(font:zh-sans,size:12pt)
 show heading.where(level:1): set text(size:14pt)
 set par(leading:11pt,spacing:11pt,first-line-indent:(amount:2em,all:true))
 let safe(x,w)=context{
  let v=if x==none{""}else{str(x)};for m in v.matches(regex("[!-~]+|[^!-~]+")){
   let y=m.text
   if y.match(regex("^[!-~]+$"))==none or measure(text(y)).width<=w{text(y)}
   else{let h="";for q in y.clusters(){if h!="" and measure(text(h+q)).width>w{text(h);linebreak();h=q}else{h+=q}};text(h)}
  }
 }
 let H(x)=block(sticky:true,above:0pt,below:8pt,text(font:zh-sans,size:14pt,weight:"bold",x))
 let h2(x)=block(sticky:true,above:0pt,below:6pt,text(font:zh-sans,size:12pt,weight:"bold",x))
 let F(x)=block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.5pt,inset:7pt,x)
 let room(h,w,x)=context {let z=measure(block(width:w,x)).height;if z==0pt {block(height:h,breakable:false,[])} else {x;if z < h{v(h - z)}}}
 let valve(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let cover(q)={
  set text(font:zh-sans,size:16pt)
  set par(first-line-indent:0pt)
  [附件 2]
  v(31pt*q)
  grid(columns:(183pt,1fr),table(columns:(94pt,89pt),stroke:.5pt,align:center+horizon,inset:5pt,
   ..([选题范围],[申报级别],safe(g("topic"),84pt),safe(g("grade"),79pt)).map(k=>valve(19pt,text(size:14pt,k)))),[])
  v(51pt*q)
  align(center,text(font:zh-serif,size:26pt,weight:"bold")[石河子大学 2026 年度本科教育])
  v(29pt*q)
  align(center,text(font:zh-serif,size:26pt,weight:"bold")[教学改革研究项目立项申报书])
  v(100pt*q)
  let L(k,v)=grid(columns:(89pt,1fr),align:horizon,k,block(width:252pt,above:0pt,below:0pt,stroke:(bottom:.5pt),valve(20pt,safe(v,252pt))))
  pad(left:39pt,{
   L([项目名称],meta.title)
   v(16pt*q)
   L([主　持　人],n(lead))
   v(16pt*q)
   L([参　与　人],team.map(n).join("、"))
   v(16pt*q)
   L([学校名称],p("school"))
   v(16pt*q)
   L([联系电话],p("phone"))
   v(16pt*q)
   L([填表时间],p("date"))
  })
  v(44pt*q)
  align(center,text(weight:"bold")[石河子大学教务处 印制])
 }
 context{
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:415pt,cover(m))).height < 687pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 align(center,text(font:zh-serif,size:22pt,weight:"bold")[填 表 说 明])
 v(30pt)
 {
  set text(font:zh-sans,size:16pt)
  set par(leading:16pt,spacing:16pt,first-line-indent:(amount:2em,all:true))
  for t in ("一、按表格填写各项内容时，要实事求是，表达要明确、严谨。","二、申请书采用 A4 纸张，双面打印，于左侧装订成册；正文宋体小四，一级标题黑体四号，二级标题黑体小四号；数字、英文采用 " + latin-serif.first() + "；行距设置为固定值 22–24 磅，首行缩进 2 字符，所有文字字号不得小于五号；由所在学院审查、签署意见后，报送教研科，电子文档按文件要求报送。","三、封面的项目“参与人”一栏应填写所有参与人员名单，并按照顺序填写。","四、在“学院意见”一栏中，应明确学院在人员、时间、条件、政策等方面的保证措施和对配套经费的意见。","五、封面左上角的“选题范围”按重点项目指南（附件 1）中的一级标题填写，如申报项目不在所列范围内的，请填写“其它”；“申报级别”中填“重点项目”或“一般项目”。","六、一般项目选题可参考重点项目指南选题范围进行申报。"){t;
parbreak()}
 }
 pagebreak(weak:true)
 v(37pt)
 set block(spacing:0pt)
 {
  set text(font:zh-sans,size:10.5pt)
  show heading: set text(size:10.5pt)
  show heading.where(level:1): set text(size:10.5pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:0pt)
  table(columns:(27pt,51pt,71pt,50pt,59pt,57pt,1fr),stroke:.5pt,inset:3pt,align:center+horizon,
   table.cell(rowspan:4,[]),[姓 名],safe(n(lead),65pt),[性 别],safe(c(ld,0),44pt),[出生年月],safe(c(ld,1),94pt),
   [专业技术职务],safe(c(ld,2),65pt),[行政职务],safe(c(ld,3),53pt),[从事专业],safe(c(ld,4),94pt),
   [工作单位],safe(unit(lead),65pt),[联系电话],safe(p("phone"),53pt),[邮政编码],safe(c(ld,5),94pt),
   [通讯地址],safe(c(ld,6),65pt),[E—mail],table.cell(colspan:3,safe(c(ld,7),207pt)))
  table(columns:(27pt,1fr),stroke:.5pt,inset:4pt,align:(center+horizon,left+top),
   [项\目\主\持\人\情\况],{[1．主要教学工作简历；2．主要教育教学研究领域及成果];room(326pt,380pt,if blind{[]}else{s("leader-cv")})})
  block(sticky:true,above:3pt,below:3pt,[项目组其他成员])
  table(columns:(61pt,29pt,47pt,42pt,52pt,78pt,64pt,1fr),stroke:.5pt,inset:3pt,align:center+horizon,
   table.header([姓 名],[年龄],[专业技术职务],[行政职务],[工作单位],[主要研究领域],[承担工作],[签章]),
   ..range(if team.len()==0{5}else{team.len()}).map(i=>{
    let v=team.at(i,default:(:));let t=td.at(i,default:())
    (valve(23pt,safe(n(v),55pt)),safe(c(t,0),23pt),safe(c(t,1),41pt),safe(c(t,2),36pt),safe(unit(v),46pt),safe(c(t,3),72pt),safe(c(t,4),58pt),[])
   }).flatten())
 }
 pagebreak(weak:true)
 v(36pt)
 F({
  H[一、立项依据及目标]
  h2[1．研究现状与背景分析（包括已有的研究实践基础）]
  room(222pt,401pt,s("body"))
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography)}
 })
 F({
  h2[2．研究内容、目标、要解决的教学问题，拟采取的方法及主要特色]
  room(335pt,401pt,s("objectives"))
 })
 pagebreak(weak:true)
 v(36pt)
 F({h2[3．预期成果];room(267pt,401pt,s("results"))})
 F({H[二、项目研究的方案设计];h2[1．研究思路、方法和时间安排];room(280pt,401pt,s("plan"))})
 pagebreak(weak:true)
 v(36pt)
 F({h2[2．项目研究保证措施];room(284pt,401pt,s("measures"))})
 F({h2[3．推广应用价值];room(305pt,401pt,s("impact"))})
 pagebreak(weak:true)
 v(36pt)
 F({
  H[三、经费预算]
  h2[（一）资金来源：]
  room(55pt,401pt,s("funding"))
  h2[（二）资金运用：]
  for (k,t) in (("expense-one","1．"),("expense-two","2．"),("expense-three","3．")){t;room(39pt,401pt,s(k))}
 })
 block(breakable:false,F({
  H[四、项目所在学院意见]
  v(89pt)
  align(right,[学院（盖章）])
  align(right,[年　　 月　　 日])
 }))
 block(breakable:false,F({
  H[五、项目所在学校教务部门申报意见]
  v(102pt)
  align(right,[教务处（盖章）])
  align(right,[年　　 月　　 日])
 }))
 context{
  let x=s("appendix")
  if measure(block(width:401pt,x)).height>0pt{pagebreak(weak:true);x}
 }
}
