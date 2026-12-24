#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k,d:"")=meta.at(k,default:d)
  let personal(k)=if blind{""}else{g(k)}
  let author=if blind{()}else{meta.authors.map(a=>a.name)}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:27mm),header:none,numbering:none)
  let dashes(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),c)
  set document(title:meta.title,author:author)
  set text(font:serif,size:12pt,lang:"ru",region:"RU",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:10pt,spacing:10pt)
  page(..sheet,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    v(33pt)
    align(right,pad(right:74pt,text([学号：#personal("student_id")],font:sans,size:14pt)))
    v(31pt)
    align(center,image("official-brand.png",width:351pt))
    v(9pt)
    align(center,text([#underline(g("cohort",d:"2027")) 届本科生毕业论文开题报告],font:sans,size:18pt))
    v(31pt)
    align(left,pad(left:26pt,text([题目：#underline(meta.title)],font:sans,size:22pt)))
    v(5fr)
    pad(left:73pt,right:5pt,block(width:100%,{
      set text(size:14pt,font:sans)
      grid(columns:(100pt,1fr),row-gutter:15pt,align:left,
        [学　　　院：],[语言文化学院],
        [专　　　业：],[俄语],
        [年 级 班 级：],personal("student_class"),
        [学 生 姓 名：],author.join("、"),
        [指 导 教 师：],personal("advisor"),
        [合作指导教师：],block(width:if personal("coadvisor")==""{58pt}else{100%},dashes(personal("coadvisor"))),
        [开题论证日期：],block(width:if personal("date")==""{58pt}else{100%},dashes(personal("date"))),
      )
    }))
    v(2fr)
  })
  let headno(..args)={
    let ns=args.pos()
    if ns.len()==1{[Часть #ns.first().]}else{numbering("1.1",..ns)}
  }
  set heading(numbering:headno)
  show heading:it=>{
    let tag=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(.35em)]}
    block(width:100%,above:if it.level==1{10pt}else{5pt},below:if it.level==1{6pt}else{3pt},sticky:true,
      align(if it.numbering==none{center}else{left},text([#tag#it.body],size:12pt,weight:if it.level==1 and it.numbering!=none{"bold"}else{"regular"})))
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  if nodes(slots.body).any(c=>c.func()==heading and c.depth==1){
    page(..sheet,footer:none,{
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      v(219pt)
      align(center,text([Оглавление],size:16pt))
      v(20pt)
      show outline.entry:set text(size:12pt,font:serif)
      outline(title:none,depth:3,indent:21pt)
    })
  }
  set page(..sheet,footer-descent:15%,footer:context align(center,text(size:9pt,font:serif)[第 #counter(page).display("1") 页 共 #counter(page).final().first() 页]))
  counter(page).update(1)
  show figure.where(kind:image):set figure(supplement:[Рис.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Таблица],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slots.body
  if "research-schedule" in slots{heading([Основные этапы научного исследования],depth:1);slots.at("research-schedule")}
  if slots.bibliography not in (none,[]){
    heading([Список литературы],numbering:none)
    manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries.map(e=>{e.label=none;e}),leading:10pt,entry-spacing:10pt)
  }
}
