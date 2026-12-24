#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let private(k)=if blind{""}else{g(k)}
  let x(k)=slots.at(k,default:[])
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let serif=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,x:25mm),header:none,numbering:none)
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let centerline(c,n,f:sans,w:"regular")=align(center,text(c,size:n,font:f,weight:w))
  page(..sheet,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    v(21pt)
    align(right,pad(right:88pt,text([学号：#private("student_id")],size:14pt,font:sans,weight:"bold")))
    v(79pt)
    align(center,grid(columns:(48pt,247pt),align:bottom,
      image("official-emblem.png",width:48pt),image("official-wordmark.png",width:247pt)))
    v(20pt)
    centerline([#underline(g("cohort")) 届本科生毕业论文（设计）开题报告],18pt)
    v(52pt)
    pad(left:45pt,text([题目：#meta.title],size:18pt,font:sans))
    v(4fr)
    pad(left:94pt,right:10pt,{
      set text(size:14pt,font:sans)
      grid(columns:(104pt,1fr),row-gutter:15pt,align:left,
        [学　　　院：],[化学与药学院],
        [专　　　业：],private("major"),
        [年 级 班 级：],private("student_class"),
        [学 生 姓 名：],names.join("、"),
        [指 导 教 师：],private("advisor"),
        [协助指导教师：],underline(if private("coadvisor")==""{[　　　　]}else{private("coadvisor")}),
        [开题论证日期：],underline(if private("date")==""{[　　　　]}else{private("date")}),
      )
    })
    v(2fr)
  })
  set page(..sheet,footer-descent:45%,footer:context align(center,text(counter(page).display("1"),size:9pt,font:latin-serif)))
  counter(page).update(1)
  set heading(numbering:"1.1")
  let formhead(c,level:1)={
    let size=if level==1{14pt}else{12pt}
    let f=if level<=2{sans}else{serif}
    block(width:100%,above:.5*size,below:if level==1{.5*size}else{0pt},sticky:true,
      pad(left:2*size,text(c,font:f,size:size,weight:if level<=3{"bold"}else{"regular"})))
  }
  show heading:it=>formhead([#context counter(heading).display(it.numbering)#h(.5em)#it.body],level:it.level)
  let nohead(body)={set par(first-line-indent:0pt);body}
  let section(n,title,key,empty:false)=if empty or key in slots{formhead([#n. #title]);x(key)}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:serif)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(a=>a.func()==table.hline){
        table(columns:t.columns,align:t.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.7pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    set text(size:10.5pt,font:serif)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    f
  }
  section(1,[选题依据],"basis")
  section(2,[研究目标],"research-objective")
  if ("basis","research-objective","research-plan","expected-results","difficulties","risk-assessment","schedule").any(k=>k in slots){
    section(3,[研究内容],"body",empty:true)
  }else{slots.body}
  section(4,[研究方案],"research-plan")
  section(5,[预期结果],"expected-results")
  section(6,[存在困难],"difficulties")
  section(7,[风险评估],"risk-assessment")
  if private("risk_pdf")!=""{oni-embed-pdf-pages(private("risk_pdf"),pages:range(1,calc.max(1,g("risk_pages"))+1))}
  section(8,[进度安排],"schedule")
  if not blind and "advisor-opinion" in slots{
    section(9,[指导教师意见（签名）],"advisor-opinion")
    nohead(align(right,[签名：　　　　　　　年　　月　　日]))
  }
  if slots.bibliography not in (none,[]){
    centerline([参考文献],14pt,w:"bold")
    (slots.at("bib_manual", default: none))
    let entries=slots.bib_entries
    for e in entries{
      let size=if e.lang=="zh"{10.5pt}else{9pt}
      {set text(size:size);oni-bib-default(mode:"hanging",entries:(e,),leading:16pt-size,entry-spacing:16pt-size,hanging-indent:0pt)}
    }
  }
}
