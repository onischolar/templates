#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
  let s(k,d:[])={let a=slots.at(k,default:d);if a==none{d}else{a}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}
  let cn=zh-serif
  let blackface=zh-sans
  let headingface=zh-kai
  let title=m("title")
  let keywords=m("keywords_list",d:())
  let term=m("term",d:"spring")
  let brief(t,z:12pt,f:cn,strong:false,pace:6pt)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,fill:black,weight:if strong {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:pace,spacing:pace,justify:false)
    t
  }
  let cover-val(t,rule:false)={
    if not has(t) {
      if rule {place(bottom+left,dy:2.7pt,line(length:60.4pt,stroke:.55pt))}
    }else{
      let v=brief(t,z:18pt,pace:3pt)
      if rule {underline(offset:2.7pt,stroke:.55pt,v)} else {v}
    }
  }
  let sq(x,y,w,t)=place(top+left,dx:x,dy:y,block(width:w,align(center,t)))
  set document(title:title, author:names)
  if not blind {
    page(paper:"a4",margin:0pt,header:none,footer:none)[
      #place(top+left,dx:54.05pt,dy:56.70pt,image("assets/cau-emblem.jpg",width:90.1pt,alt:"中国农业大学校徽"))
      #place(top+left,dx:479.2pt,dy:80.45pt,block(width:59.4pt,height:46.8pt,stroke:.5pt)[
        #place(top+left,dy:23.5pt,line(length:59.4pt,stroke:.5pt))
        #place(top+center,dy:6.3pt,brief([成绩],z:12pt,f:blackface,strong:true))
      ])
      #sq(0pt,154.9pt,100%,brief([中国农业大学],z:42pt,f:blackface))
      #sq(0pt,232.9pt,100%,brief([课程论文],z:42pt,f:blackface))
      #sq(0pt,310.25pt,100%,brief([（#m("academic-year") 学年 #if term=="autumn" {[秋]}else{[春]}季学期）],z:26pt))
      #place(top+left,dx:127.6pt,dy:462.05pt,block(width:397pt,
        grid(columns:(72pt,18pt,1fr),rows:auto,
          align:(left+top,left+top,left+top),
          ..(("论文题目",title,true),("课程名称",m("course"),true),("任课教师",m("teacher"),true),
            ("班　　级",m("class-name"),false),("学　　号",m("student-id"),false),("姓　　名",names.join("，"),false))
          .map(((k,val,r))=>(block(inset:(bottom:if k=="论文题目" {25.4pt}else{22pt}),brief(k,z:18pt,f:blackface,strong:true)),brief([：],z:18pt,f:blackface,strong:true),block(inset:(bottom:9pt),cover-val(val,rule:r)))).flatten(),
        )
      ))
    ]
    page(paper:"a4",margin:0pt,header:none,footer:none)[
      #let rule-note(x,y,t,strong:false)=place(top+left,dx:x,dy:y - 14pt,brief(t,z:14pt,strong:strong))
      #rule-note(54.1pt,192.4pt,[课程论文格式要求（封皮的背面）：],strong:true)
      #rule-note(74.8pt,223.6pt,[1．使用统一封面，沿左侧装订成册。])
      #rule-note(74.8pt,280.55pt,[2．论文使用标准 A4 复印纸打印，也可用同规格纸张])
      #rule-note(54.1pt,342.95pt,[手写后提交。])
      #rule-note(82.1pt,399.9pt,[3．打印稿的字体和行距：])
      #rule-note(75.1pt,456.85pt,[论文标题用二号隶书加粗。一级、二级、三级标题分别用])
      #rule-note(54.1pt,519.25pt,[三号、四号、小四号宋体加粗。])
      #rule-note(75.1pt,576.2pt,[摘要、关键字为小四号宋体。])
      #rule-note(75.1pt,633.15pt,[正文为小四号宋体，行距 20 磅。])
      #rule-note(75.1pt,690.1pt,[参考文献为五号宋体。])
    ]
  }
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:context align(center,brief(counter(page).display("1"),z:10.5pt)),footer-descent:12mm)
  counter(page).update(1)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: it=>context {
    let n=counter(heading).at(it.location())
    let z=if it.level==1 {16pt}else if it.level==2 {14pt}else{12pt}
    let t=if it.numbering==none {it.body}else{[#numbering(it.numbering,..n) #it.body]}
    block(width:100%,sticky:true,above:9pt,below:8pt,align(left,brief(t,z:z,strong:true)))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image): q=>context{
    if q.placement==none {block(above:20pt,below:20pt,q)}
    else {set place(clearance:calc.max(20pt,place.clearance.to-absolute()));q}
  }
  show figure.where(kind:table):set block(above:20pt,below:20pt,breakable:true)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show table.cell:set text(font:cn,size:10.5pt)
  block(width:100%,sticky:true,below:12pt,align(center,brief(title,z:22pt,f:headingface,strong:true,pace:8pt)))
  if has(s("abstract")) {[摘要：#s("abstract")];parbreak()}
  if keywords.len()>0 {[关键字：#keywords.join("；")];parbreak()}
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none,[附录])})}
  if has(s("bibliography")) {
    block(width:100%,sticky:true,above:12pt,below:8pt,align(left,brief([参考文献],z:10.5pt,strong:true)))
    render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
  }
}
