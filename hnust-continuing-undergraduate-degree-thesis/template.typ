#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let users=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,priv:false)={
  let z=meta.at(k,default:none)
  if z==none or (priv and not named) {""}else{str(z)}
 }
 let s(k)=slots.at(k,default:[])
 let f=(..latin-serif,..zh-serif).dedup()
 let tx(c,size:12pt,font:f,weight:"regular")=text(size:size,font:font,weight:weight,top-edge:size,bottom-edge:0pt,[#c])
 let bold(c,size:12pt,font:f)=tx(c,size:size,font:font,weight:"bold")
 let line(c)=block(width:100%,above:0pt,below:0pt,c)
 let centered(c,size:18pt,font:f)=line(align(center,bold(c,size:size,font:font)))
 let next()=pagebreak(weak:true)
 let pair-title(y,size:22pt,font:f,space:14pt)={
  centered([湖南科技大学高等学历继续教育],size:size,font:font)
  v(space)
  centered(y,size:size,font:font)
 }
 let date(k)=if get(k,priv:true)=="" {[　　年　月　日]}else{get(k,priv:true)}
 let form-line(x)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),x)
 let body-margins=(x:68pt,top:81pt,bottom:70pt)
 set document(title:meta.title,author:users)
 set page(paper:"a4",margin:body-margins,numbering:none,header:none,footer:none)
 set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
 {
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  v(74pt)
  pair-title([学位论文（设计）],space:20pt)
  v(94pt)
  block(width:100%,inset:(left:35pt,right:22pt),above:0pt,below:0pt,
   grid(columns:(117pt,1fr),row-gutter:22pt,
    tx([题　　目],size:18pt),form-line(tx(meta.title,size:18pt)),
    tx([作　　者],size:18pt),form-line(tx(users.join("、"),size:18pt)),
    tx([专　　业],size:18pt),form-line(tx(get("major",priv:true),size:18pt)),
    tx([校外教学点],size:18pt),form-line(tx(get("teaching_center",priv:true),size:18pt)),
    tx([指导教师],size:18pt),form-line(tx(get("advisor",priv:true),size:18pt))))
  v(61pt)
  centered(date("task_end"),size:16pt)
 }
 if named {
  next()
  {
   v(120pt)
   pair-title([学位论文（设计）原创性声明],space:14pt)
   v(65pt)
   set text(size:16pt,font:zh-fangsong,top-edge:16pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:32pt,all:true),leading:14pt,spacing:14pt)
   [本人郑重声明：向湖南科技大学继续教育学院提交的学位论文（设计），是本人在指导教师的指导下独立完成撰写。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。本人完全意识到本声明的法律后果由本人承担。]
   v(103pt)
   align(right,[作者签名：　　　　　　　　\ 年　　月　　日])
  }
  next()
  {
   set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
   v(13pt)
   pair-title([学位论文（设计）任务书],font:zh-kai,space:4pt)
   v(24pt)
   line([#underline([　继续教育　])学院])
   v(20pt)
   line(grid(columns:(1.5fr,1fr,1.45fr),gutter:9pt,
    [学生姓名：#underline(users.join("、"))],[学号：#underline(get("student_id",priv:true))],[专业：#underline(get("major",priv:true))]))
   v(11pt)
   let item(k,x)=line([#k　#x])
   let fill(k,x)=line(grid(columns:(30pt,1fr),k,form-line(x)))
   let counted(k,n)={
    let values=get(k,priv:true).split("\n").filter(x=>x!="")
    for j in range(calc.max(n,values.len())) {fill([〔#(j+1)〕],values.at(j,default:[]))}
   }
   line(grid(columns:(140pt,1fr),[1　论文（设计）题目及专题：],form-line(if get("task_topic",priv:true)=="" {meta.title}else{get("task_topic",priv:true)})))
   item(2,[学生论文（设计）时间：自#date("task_start")开始至#date("task_end")止])
   item(3,[论文（设计）所用资源和参考资料：])
   counted("task_references",7)
   item(4,[论文（设计）完成的主要内容：])
   counted("task_requirements",3)
   item(5,[提交论文（设计）形式（设计说明与图纸或论文等）及要求：])
   line([〔1〕要求认真、独立完成学位论文（设计）的写作。])
   line([〔2〕要求按照学校规定的学位论文（设计）格式撰写论文（设计）。])
   line([〔3〕要求及时同指导教师进行沟通，按步骤完成学位论文（设计）的写作和评审工作。])
   v(12pt)
   item(6,[发题时间：#date("task_issued")])
   align(right,[指导教师（签名）：　　　　　　　　\ 学　生（签名）：　　　　　　　　])
  }
  next()
  {
   set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
   v(25pt)
   pair-title([学位论文（设计）评审表],size:18pt,space:12pt)
   v(18pt)
   let cell(x,sz:14pt)=tx(x,size:sz)
   let span(n,x)=table.cell(colspan:n,x)
   context {
   let title-extra=calc.max(0pt,measure(block(width:278pt,cell(meta.title,sz:12pt))).height - 12pt)
   table(columns:(61pt,104pt,51pt,91pt,55pt,1fr),stroke:.65pt,inset:(x:5pt,y:7pt),
    rows:(auto,auto,auto,auto,calc.max(100pt,393pt - title-extra)),align:(x,y)=>if y==4 {top+left}else{center+horizon},
    cell([姓名]),cell(users.join("、")),cell([性别]),cell(get("gender",priv:true)),cell([学号]),cell(get("student_id",priv:true)),
    cell([院系]),span(2,cell([继续教育学院])),cell([专业]),span(2,cell(get("major",priv:true))),
    span(2,cell([指导教师])),cell(get("advisor",priv:true),sz:12pt),span(2,cell([评阅（或完成）日期],sz:12pt)),cell(date("advisor_completed_on"),sz:10.5pt),
    span(2,cell([论文题目])),span(4,cell(meta.title,sz:12pt)),
    span(6,[
     #[摘要]\
     #if get("review_abstract",priv:true)!="" {get("review_abstract",priv:true)}else{s("abstract")}
    ]))
   }
  }
  next()
  {
   set text(font:zh-serif,size:15pt,top-edge:15pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   v(13pt)
   let opinion(key,role)={
    block(width:100%,get(key,priv:true))
    v(1fr)
    align(right,[#(role)签名：　　　　　　　　　\ 年　　月　　日])
   }
   let vert(t)=align(center+horizon,text(font:zh-fangsong,t.clusters().map(x=>[#x]).join(linebreak())))
   table(columns:(42pt,1fr),rows:(289pt,221pt,141pt),inset:7pt,stroke:.65pt,align:(x,y)=>if x==0 {center+horizon}else{top+left},
    vert("指导教师评阅意见"),opinion("supervisor_review","指导教师"),vert("评审专家评审意见"),opinion("expert_review","评审专家"),vert("评审结果"),tx(get("review_result",priv:true)))
  }
 }
 next()
 if s("abstract")!=[] or meta.keywords_list.len()>0 {
  v(39pt)
  centered(meta.title)
  v(33pt)
  centered([摘　　要])
  v(20pt)
  s("abstract")
  if meta.keywords_list.len()>0 {
   v(19.5pt)
   line([#bold([关键词：],font:zh-sans)#meta.keywords_list.join("；")])
  }
  next()
 }
 if s("abstract-en")!=[] or meta.keywords_en_list.len()>0 {
  centered([ABSTRACT],font:latin-serif)
  v(20pt)
  {
   set text(font:latin-serif)
   set par(first-line-indent:(amount:24pt,all:true),leading:5.25pt,spacing:5.25pt)
   s("abstract-en")
  }
  if meta.keywords_en_list.len()>0 {
   v(17.25pt)
   line([#bold([Key words: ],font:latin-serif)#tx(meta.keywords_en_list.join("; "),font:latin-serif)])
  }
  next()
 }
 let footer(n)=context align(center,tx(counter(page).display(n),size:10.5pt,font:latin-serif))
 counter(page).update(1)
 set page(numbering:"i",footer:footer("i"),footer-descent:17pt)
 let num(..ns)={
  let n=ns.pos()
  if n.len()==1 {numbering("第一章",n.first())}
  else if n.len() <= 3 {n.map(str).join(".")}
  else {numbering(if n.len()==4 {"（1）"}else{"1）"},n.last())}
 }
 set heading(numbering:num)
 context if query(heading).any(h=>h.outlined and h.level<=3) {
  v(33pt)
  centered([目　　录],size:16pt,font:zh-sans)
  v(42pt)
  set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt)
  show outline.entry.where(level:1):set text(size:14pt,weight:"bold")
  outline(title:none,depth:3,indent:24pt)
  next()
 }
 counter(page).update(1)
 set page(numbering:"1",footer:footer("1"))
 show heading:set block(above:9.75pt,below:9.75pt,sticky:true)
 show heading:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
 show heading.where(level:1):set text(font:f,size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold")
 show heading.where(level:1):set align(center)
 show heading.where(level:1):it=>if it.numbering==none {it}else{
  next()
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  it
 }
 show heading.where(level:2):set text(font:f,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold")
 show heading.where(level:3):set text(font:f,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold")
 show heading.where(level:4):set text(font:f,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold")
 show heading.where(level:5):set text(font:f,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold")
 show heading.where(level:4):set pad(left:24pt)
 show heading.where(level:5):set pad(left:24pt)
 set footnote(numbering:"①")
 show footnote.entry:set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show raw.where(block:true):oni-raw-block
 let chlabel(n)={
  let h=query(heading.where(level:1)).filter(x=>x.numbering!=none and (x.location().page() < here().page() or (x.location().page()==here().page() and x.location().position().y <= here().position().y)))
  let ch=if h==() {1}else{counter(heading).at(h.last().location()).first()}
  if h!=() and h.last().numbering=="附录A：" {str(numbering("A",ch))+"."+str(n)}else{str(ch)+"."+str(n)}
 }
 show figure.where(kind:table):set figure(supplement:[表],numbering:chlabel)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[图],numbering:chlabel)
 show figure.caption:set text(font:f,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
 set math.equation(numbering:n=>[（#chlabel(n)）],number-align:right+horizon)
 show table:set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
 set table(stroke:(x,y)=>(top:if y==0 {1pt}else{none},bottom:if y==0 {.5pt}else{none}),align:center,inset:(x:5pt,y:4pt))
 s("body")
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  next()
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  heading(level:1,numbering:none,[参考文献])
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:7.5pt,entry-spacing:7.5pt)
 }
 if named and s("acknowledgements")!=[] {next();heading(level:1,numbering:none,[致　　谢]);s("acknowledgements")}
 if s("appendix")!=[] {
  next()
  counter(heading).update(0)
  set heading(numbering:"附录A：")
  let has-heading(x)=(x.func()==heading or (x.has("children") and x.children.any(has-heading)) or (x.has("body") and has-heading(x.body)))
  let ax=if s("appendix").func()==[].func(){s("appendix").children}else{(s("appendix"),)}
  let k=ax.position(x=>x.func()==heading and x.at("depth",default:1)==1)
  if k==none{heading(level:1,numbering:none,[附录]);s("appendix")}else{
    let prefix=ax.slice(0,k)

    ax.at(k);prefix.join();ax.slice(k+1).join()
  }
 }
}
