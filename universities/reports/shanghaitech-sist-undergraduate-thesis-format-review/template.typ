#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let f=(..latin-serif,..zh-serif).dedup()
 let value(k)=if named {let v=meta.at(k,default:none);if v==none {""}else{str(v)}}else{""}
 let t(x,s:12pt,fonts:f,w:"regular")=text(font:fonts,size:s,weight:w,top-edge:s,bottom-edge:0pt,[#x])
 let frame(x)=block(width:100%,above:0pt,below:0pt,breakable:true,x)
 let min(x,h,a:left+top)=grid(columns:(1fr,0pt),align:a,x,block(width:0pt,height:h,breakable:true))
 let lb(x,s:12pt)=t(x,s:s,fonts:zh-sans,w:"bold")
 let sig(x,offset)=frame(pad(left:offset,lb(x)))
 let rule=.55pt
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:65pt,bottom:31pt,x:84.65pt),header:none,footer:none,numbering:none)
 set text(font:f,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
 frame(align(right,t([学院归档-文件1],fonts:zh-kai)))
 v(23pt)
 frame(align(center,t([上海科技大学信息学院],s:18pt,fonts:zh-kai)))
 v(25pt)
 frame(align(center,[#t([学士],s:18pt,fonts:zh-kai,w:"bold")#t([学位论文撰写格式审查表],s:10.5pt)]))
 v(30pt)
 frame(table(columns:(111.75pt,106.3pt,84.35pt,1fr),stroke:rule,inset:(x:5pt,top:0pt,bottom:7pt),align:center+horizon,
  min(lb([学 生 姓 名],s:14pt),24.1pt,a:center+horizon),t(names.join("、")),lb([导师姓名],s:14pt),t(value("advisor")),
  min(lb([最 终 论 文 题 目]),24.1pt,a:center+horizon),table.cell(colspan:3,t(meta.title)),
 ))
 frame(table(columns:(1fr,),stroke:rule,inset:(x:0pt,top:0pt,bottom:7pt),
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,align:left+top,pad(x:5pt,y:11pt,block(width:100%,breakable:true)[
   #frame(t([撰写格式审查意见：],s:14pt,fonts:zh-kai,w:"bold"))
   #v(4pt)
   #frame(t([格式必须符合《上海科技大学本科毕业论文（设计）管理补充说明》、本科毕业论文（设计）模板（详情见： #link("http://oaa.shanghaitech.edu.cn/bylwwsjw/list.htm",underline(text(fill:blue,[http://oaa.shanghaitech.edu.cn/bylwwsjw/list.htm])))）。],s:11pt,fonts:zh-fangsong))
   #v(4pt)
   #min(value("assessment").split("\n").map(x=>t(x)).join(parbreak()),104pt)
   #v(10pt)#sig([学生自查后签名：],174pt)
   #v(30pt)#sig([审核人签名：],182pt)
   #v(30pt)#sig([毕设导师签名：],99pt)
   #v(30pt)#sig([答辩秘书签名：],99pt)
   #v(46pt)#frame(pad(right:44pt,align(right,lb(if value("review_date")=="" {[年　月　日]}else{value("review_date")}))))
  ])),
 ))
 v(10pt)
 frame([注：1. 此表格中导师为本科生的毕业设计导师。])
 v(8pt)
 frame(pad(left:22pt,underline([2. 撰写格式审查意见的审核人，可以是毕设导师，也可以是导师指派的人员。])))
 v(8pt)
 frame(pad(left:22pt,underline([3. 如果导师和审核人为同一人，一次签名即可。])))
 v(8pt)
 frame(pad(left:22pt,[4. 此表格需要在答辩前由学生填写并主动找各位审核老师审核完成，然后由答辩秘书暂存，在答辩后由答辩秘书交学院归档。]))
 if slots.body!=[] or slots.bib_entries.len()>0 or slots.at("appendix",default:[])!=[] {
  pagebreak(weak:true)
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
   block(sticky:true,[参考文献])
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.6pt,entry-spacing:4.6pt)}}
  }
  slots.at("appendix",default:[])
 }
}
