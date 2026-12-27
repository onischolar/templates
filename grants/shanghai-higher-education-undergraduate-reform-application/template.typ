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
 let slot(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 12pt)
   content
  }
 }
 let c(x,i)=x.at(i,default:"")
 let sel=g("directions").replace("；",";").split(";")
 let unit=if p("unit")==""{u(lead)}else{p("unit")}
 let team=rows(p("team"))
 let ld=split(p("lead_info"))
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:6pt,breakable:true,x)
 let H(x)=block(sticky:true,above:5pt,below:7pt,text(font:zh-kai,size:16pt,x))
 let C(x)=table.cell(breakable:false,x)
 let check(k)={box(width:10pt,height:10pt,stroke:.55pt,baseline:1pt,if k in sel{align(center,text(font:zh-sans,size:8pt)[✓])});h(3pt);k}
 let room(h,w,x)=context {let z=measure(block(width:w,x)).height;x;if z < h{v(h - z)}}
 show: oni-academic-defaults
 set document(title:meta.title,author:authors.map(n))
 set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt))
 set text(font:zh-fangsong,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 show heading: set text(size:14pt)
 set par(leading:8pt,spacing:8pt)
 show figure.where(kind:"proof"):set block(above:5pt,below:5pt)
 show figure.where(kind:"algorithm"): it=>block(above:6pt,below:6pt,{
  show line:rule=>block(above:3pt,below:3pt,rule)
  it
 })
 show raw.where(block:true):set block(above:5pt,below:5pt)
 let cover(q)={
  text(size:16pt)[附件1]
  v(46pt*q)
  align(center,text(font:zh-serif,size:24pt,weight:"bold")[上海高校本科教育教学改革项目])
  v(31pt*q)
  align(center,text(font:zh-serif,size:26pt,weight:"bold")[申 报 书])
  v(92pt*q)
  set text(size:16pt)
  let line(k,x)=grid(columns:(105pt,1fr),align:horizon,k,block(width:305pt,above:0pt,below:0pt,stroke:(bottom:.45pt),hc(16pt,x)))
  line([申报单位：],[（公章）#h(11pt)#safe(unit,227pt)])
  v(24pt*q)
  line([项目名称：],safe(meta.title,305pt))
  v(23pt*q)
  line([研究方向：],stack(dir:ttb,spacing:18pt,
   [#check("01")； #check("02")； #check("03")； #check("04")；],
   [#check("05")； #check("06")； #check("07")； #check("08")]))
  v(24pt*q)
  line([推荐排序：],if p("recommend")==""{[序号/总推荐数]}else{safe(p("recommend"),305pt)})
  v(22pt*q)
  line([项目负责人：],safe(n(lead),305pt))
  v(22pt*q)
  line([填表时间：],if p("date")==""{[年　　月　　日]}else{safe(p("date"),305pt)})
  v(49pt*q)
  align(center,text(font:zh-kai,size:16pt)[上海市教育委员会制])
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:415pt,cover(m))).height < 680pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 v(36pt)
 align(center,text(font:zh-sans,size:22pt)[填 表 说 明])
 v(50pt)
 {
  set text(size:16pt)
  set par(leading:16pt,spacing:16pt)
  for t in ("1.项目名称：字数（含符号）不超过35个汉字。","2.研究方向：01-建立以需求为导向的专业优化调整机制，02-人工智能赋能本科教育教学改革，03-课程体系与教材资源建设，04-实践教学改革，05-科研反哺育人，06-拔尖创新人才和复合型人才分类培养，07-教学治理现代化与质量保障体系建设，08-其他。","3.本申报书统一用A4纸双面打印，正文内容所用字型应不小于4号字。需签字、盖章处打印复印无效。","4.如有附件材料，应提供附件目录，将所有附件合并扫描成一个文件，不再加其他封面。"){[#h(1.25em)#t];parbreak()}
 }
 pagebreak(weak:true)
 H[一、项目负责人情况（限1人）]
 set block(spacing:0pt)
 table(columns:(70pt,97pt,102pt,1fr),stroke:.5pt,inset:(x:5pt,y:3pt),align:center+horizon,
  hc(19pt,[姓名]),safe(n(lead),86pt),[性别],safe(c(ld,0),133pt),
  hc(19pt,[出生年月]),safe(c(ld,1),86pt),[最后学历],safe(c(ld,2),133pt),
  hc(42pt,[专业技术职称]),safe(c(ld,3),86pt),[现任党政职务],safe(c(ld,4),133pt),
  hc(42pt,[现从事工作及专长]),safe(c(ld,5),86pt),[移动电话],safe(c(ld,6),133pt))
 let owner-row(x,t,h)=table(columns:(70pt,1fr),stroke:.5pt,inset:(x:5pt,y:5pt),align:center+horizon,
  hc(h,x),table.cell(align:left+top,if blind{[]}else{slot(t)}))
 owner-row([主要教育教学工作简历、所获成果及奖励],"leader-cv",270pt)
 owner-row([在项目中主要承担的工作],"leader-work",198pt)
 pagebreak(weak:true)
 H[二、项目主要成员情况（限5人）]
 let th=([姓名],[工作单位],[出生年月],[专业技术职务],[现任党政职务],[项目中承担的任务])
 table(columns:(46pt,94pt,65pt,59pt,59pt,1fr),stroke:.5pt,inset:(x:4pt,y:4pt),align:center+horizon,
  table.header(..th.map(x=>hc(33pt,x))),
  ..range(if authors.len() <= 1{5}else{authors.len() - 1}).map(i=>{
   let a=authors.at(i+1,default:(:));let t=team.at(i,default:())
   (C(hc(33pt,safe(n(a),37pt))),C(safe(u(a),85pt)),C(safe(c(t,0),56pt)),C(safe(c(t,1),50pt)),C(safe(c(t,2),50pt)),C(safe(c(t,3),84pt)))
  }).flatten())
 H[三、项目概况]
 let sections=(
  ("body",[（一）项目简介及拟主要解决的教育教学问题（包括已有研究和实践基础）],276pt),
  ("methods",[（二）项目拟解决教育教学问题的方法],115pt),
  ("innovation",[（三）项目的创新点],116pt),
  ("effects",[（四）项目预期达到的效果],73pt),
  ("schedule",[（五）项目进度安排（包括实践进度安排）],175pt),
  ("results",[（六）项目预期成果形式（如研究论文、总结报告、实施方案、制度文件等）],184pt),
  ("other",[（七）其他情况说明],210pt),
 )
 for (k,t,h) in sections {
  F({
   block(sticky: true,below:4pt,t)
   room(h,403pt,slot(k))
   if k=="body" and slots.at("bibliography",default:none) not in (none,[]){render-bib(slots.bibliography)}
  })
 }
 v(9pt)
 H[四、审核意见]
 block(breakable:false,F({
  [（一）项目承诺]
  v(19pt)
  set par(leading:17pt,spacing:17pt)
  [#h(1.45em)项目负责人及主要成员恪守诚信与纪律，近五年无违规违纪、无违反师德规范情形；对申报内容负责，保证申报材料真实可靠、无知识产权争议、无弄虚作假与剽窃他人成果。]
  parbreak()
  [#h(1.45em)因项目负责人及主要成员提供信息材料不齐全、不真实或违反纪律规定所造成的后果，由项目负责人及主要成员承担相应责任。]
  v(28pt)
  pad(left:129pt,[项目负责人签字：])
  v(20pt)
  pad(left:79pt,[项目主要成员逐一签字：])
  v(29pt)
  pad(left:252pt,[年　　月　　日])
  v(13pt)
 }))
 block(breakable:false,F({
  [（二）公示情况]
  v(23pt)
  [本项目已于　　年　月　日至　　年　月　日在单位内公示，公示结果：]
  v(28pt)
 }))
 block(breakable:false,F({
  [（三）申报单位意见]
  v(65pt)
  pad(left:16pt,grid(columns:(1fr,1fr),[单位（盖章）],[负责人（签字）]))
  v(12pt)
  pad(left:236pt,[年　　月　　日])
 }))
 text(font:zh-kai,size:14pt)[注：申报书盖章扫描版上传到平台。]
 context{
  let dir=slot("appendix-directory")
  let materials=slot("appendix")
  let has-dir=measure(block(width:403pt,dir)).height > 0pt
  if has-dir or measure(block(width:403pt,materials)).height > 0pt{
   pagebreak(weak:true)
   if has-dir{H[附件目录];dir}
   materials
  }
 }
}
