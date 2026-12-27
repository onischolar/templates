#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 let blind=meta.is_blind
 let a=if blind{()}else{meta.authors}
 let lead=a.at(0,default:(:))
 let members=a.slice(calc.min(1,a.len()))
 let n(x)={let z=x.at("name",default:"");if z==none{""}else{z}}
 let g(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
 let p(k)=if blind{""}else{g(k)}
 let u(x)=x.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let td=p("team").replace("；",";").split(";").map(x=>x.replace("｜","|").split("|"))
 let c(x,i)=x.at(i,default:"")
 let s(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 23.2pt)
   content
  }
 }
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:a.map(n))
 set page(paper:"a4",margin:(left:84.3pt,right:78.6pt,top:105.2pt,bottom:73.7pt))
 set text(font:zh-fangsong,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:19.2pt,spacing:19.2pt)
 set block(spacing:0pt)
 let safe(x,w)=context{
  let y=if x==none{""}else{str(x)}
  for m in y.matches(regex("[!-~]+|[^!-~]+")){
   let z=m.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let b="";for c in z.clusters(){if b!="" and measure(text(b+c)).width>w{text(b);linebreak();b=c}else{b+=c}};text(b)}
  }
 }
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let room(h,w,x)=context{let y=measure(block(width:w,x)).height;x;if y < h{v(h - y)}}
 let B(x)=text(weight:"bold",x)
 let side(t,k,h)=table(columns:(59.8pt,1fr),align:(left+horizon,left+top),stroke:.5pt,inset:(x:5.2pt,top:5.2pt,bottom:6.5pt),t,{set par(leading:19.2pt,spacing:19.2pt);room(h,362pt,s(k))})
 let lab(t,more:[])=if more==[]{B(t)}else{[ #B(t)#linebreak() #more]}
 move(dx:-4.9pt,text(font:zh-sans,size:16pt)[附件 2])
 v(38pt)
 align(center,{
  set text(font:zh-serif,size:22pt,weight:"bold")
  set par(leading:6pt,spacing:6pt)
  [2027-2028年度广东省文化和旅游公共服务#linebreak()研究课题申报书]
 })
 v(31pt)
 let line(k,t)=grid(columns:(72pt,1fr),align:horizon,B(k),block(width:100%,above:0pt,below:0pt,stroke:(bottom:.45pt),hc(16pt,safe(t,352pt))))
 {
  set text(size:14pt)
  line([申报课题：],meta.title)
  v(14pt)
  line([申报单位：],if p("unit")==""{u(lead)}else{p("unit")})
 }
 v(7pt)
 table(columns:(59.8pt,160.5pt,82.5pt,1fr),stroke:.5pt,align:center+horizon,inset:5pt,
  hc(52.8pt,B([课题#linebreak()负责人])),safe(n(lead),150pt),B[联系电话],safe(p("phone"),119pt),
  hc(21.7pt,B([单位地址])),safe(p("address"),150pt),B[邮政编码],safe(p("zip_code"),119pt),
  hc(52.8pt,B([具体#linebreak()联系人])),safe(p("contact"),150pt),B[电话#linebreak()（电子邮箱）],safe(p("contact_info"),119pt))
 table(columns:(59.8pt,1fr),align:(left+top,left+top),stroke:.5pt,inset:(x:5.2pt,top:5.2pt,bottom:6.5pt),
  {
   set par(leading:16pt,spacing:16pt)
   lab([课题立项#linebreak()论证],more:[（包括研究意义、工作基础、实践经验、队伍研究能力等）])
  },
  {
   set par(leading:19.2pt,spacing:19.2pt)
   room(248pt,362pt,s("body"))
   if (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
  })
 pagebreak(weak:true)
 v(31.7pt)
 side(lab([研究计划],more:[（包括目标、任务、进度安排等）]),"plan",150.6pt)
 side(B([预期#linebreak()成果]),"outcomes",121.2pt)
 side(B([保障#linebreak()措施#linebreak()和条#linebreak()件]),"support",295.7pt)
 pagebreak(weak:true)
 let rails(h)=table(columns:(59.8pt,1fr),stroke:.5pt,inset:0pt,hc(h,[]),[])
 rails(94.1pt)
 {
  set par(leading:7pt,spacing:7pt)
  let count=if members.len()==0{9}else{members.len()}
  table(columns:(59.8pt,41.2pt,30.6pt,40.4pt,28.7pt,102.2pt,56.2pt,1fr),stroke:.5pt,align:center+horizon,inset:(x:4.5pt,top:3pt,bottom:6.5pt),
   table.header([],..([姓名],[性#linebreak()别],[出生#linebreak()年月],[民#linebreak()族],[单位],[职务或#linebreak()职称],[联系方式]).map(x=>hc(53.9pt,x))),
   ..range(count).map(i=>{
    let x=members.at(i,default:(:));let t=td.at(i,default:())
    let cell=table.cell(stroke:(top:none,bottom:if i+1==count{.5pt}else{none},left:.5pt,right:.5pt),if i==calc.min(3,int(calc.floor(count/2))){B([课题组成#linebreak()员（不超#linebreak()过 9 人）])}else{[]})
    (cell, ..(hc(38.9pt,safe(n(x),32pt)),safe(c(t,0),21pt),safe(c(t,1),31pt),safe(c(t,2),19pt),safe(u(x),93pt),safe(c(t,3),47pt),safe(c(t,4),64pt)).map(v=>table.cell(breakable:false,v)))
   }).flatten())
  if members.len()==0{rails(45.2pt)}
 }
 pagebreak(weak:true)
 let sign(h,t,sign,x,y)=table(columns:(59.8pt,1fr),stroke:.5pt,align:(left+horizon,left+top),inset:5.2pt,
  B(t),
  block(height:h,width:100%,above:0pt,below:0pt,{
   v(y)
   pad(left:x,sign)
   v(32pt)
   pad(left:210pt,[年　　月　　日])
  }))
 sign(286.5pt,[本单位或#linebreak()本单位科#linebreak()研部门审#linebreak()核意见],[课题负责人签字（盖章）：],147pt,174pt)
 sign(256pt,[各地市文#linebreak()广旅体局#linebreak()推荐意见],[签字（盖章）：],192pt,145pt)
 rails(73.9pt)
 pagebreak(weak:true)
 sign(146.1pt,[省文化和#linebreak()旅游厅专#linebreak()家评审组#linebreak()意见],[评审专家签字：],0pt,81pt)
 context{let x=s("appendix");if measure(block(width:420pt,x)).height>0pt{pagebreak(weak:true);x}}
}
