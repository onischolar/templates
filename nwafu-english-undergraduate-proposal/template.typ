#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k,d:"")=meta.at(k,default:d)
  let personal(k)=if blind{""}else{g(k)}
  let author=if blind{()}else{meta.authors.map(a=>a.name)}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:17mm),header:none,numbering:none)
  let dashes(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),c)
  set document(title:meta.title,author:author)
  set text(font:serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:10pt,spacing:10pt)
  page(..sheet,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    v(33pt)
    align(right,pad(right:74pt,text([学号：#personal("student_id")],font:sans,size:14pt)))
    v(40pt)
    align(center,image("official-brand.png",width:351pt))
    v(11pt)
    align(center,text([#underline(g("cohort",d:"2027")) 届本科生毕业论文开题报告],font:sans,size:18pt))
    v(40pt)
    align(left,pad(left:26pt,text([题目：#underline(meta.title)],font:sans,size:22pt)))
    v(5fr)
    pad(left:73pt,right:5pt,block(width:100%,{
      set text(size:14pt,font:sans)
      grid(columns:(100pt,1fr),row-gutter:15pt,align:left,
        [学　　　院：],[语言文化学院],
        [专　　　业：],[英语],
        [年 级 班 级：],personal("student_class"),
        [学 生 姓 名：],author.join("、"),
        [指 导 教 师：],personal("advisor"),
        [合作指导教师：],block(width:58pt,dashes(personal("coadvisor"))),
        [开题论证日期：],block(width:58pt,dashes(personal("date"))),
      )
    }))
    v(2fr)
  })
  set page(..sheet,footer-descent:15%,footer:context align(center,text(size:9pt,font:serif)[第 #counter(page).display("1") 页 共 #counter(page).final().first() 页]))
  counter(page).update(1)
  let parts=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten")
  let headno(..args)={
    let ns=args.pos()
    if ns.len()==1{[Part #parts.at(ns.first()-1,default:str(ns.first()))]}else{numbering("1.1",..ns)}
  }
  set heading(numbering:headno)
  show heading:it=>{
    let label=context if it.numbering!=none{[#counter(heading).display(it.numbering)]}
    block(width:100%,above:if it.level==1{10pt}else{4pt},below:if it.level==1{5pt}else{0pt},sticky:true,
      pad(left:if it.level==1{0pt}else if it.level==2{24pt}else{36pt},
        text([#label#if it.numbering!=none{h(.4em)}#it.body],size:12pt,weight:if it.level==1{"bold"}else{"regular"})))
  }
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  for a in nodes(slots.body){
    a
  }
  if slots.bibliography not in (none,[]){
    heading([References],depth:1)
    render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:10pt)
  }
  if "framework" in slots{heading([Framework of the Thesis],depth:1);slots.framework}
  if "research-schedule" in slots{heading([Schedule of the Study],depth:1);slots.at("research-schedule")}
}
