#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:none)
  let vstr(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let author=if blind{""}else if vstr("student_name")!=""{vstr("student_name")}else{vstr("author")}
  let song=(..latin-serif,..zh-serif)
  let pagenum=<xafa-first-numbered>
  let base=11.4pt
  let mid(x)=align(center,x)
  let tx(n,font,x,b:false)=text(font:font,size:n,weight:if b{"bold"}else{"regular"},x)
  let ha(c)=tx(12pt,zh-sans,c,b:true)
  let en(c)=tx(12pt,latin-serif,c,b:true)
  let kw(k)=vstr(k).replace(regex("[,，；;] *")," ")
  let give-title(font:zh-sans,size:18pt)=mid(tx(size,font,[#vstr("title")#if vstr("subtitle")!=""{[ #linebreak()#vstr("subtitle")]}]))
  set document(title:vstr("title"),author:if author==""{()}else{(author,)})
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),header:none,footer:none)
  set text(font:song,size:12pt,lang:"zh",top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:0pt,leading:base,spacing:base,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(top:30mm,bottom:30mm,left:40mm,right:40mm))[
      #set par(leading:10pt,spacing:10pt,justify:false)
      #v(31pt)
      #mid(tx(22pt,zh-kai,[西安美术学院]))
      #v(26pt)
      #mid(tx(26pt,zh-sans,[#vstr("cohort")届学士学位论文]))
      #v(57pt)
      #give-title(size:16pt)
      #v(47pt)
      #grid(columns:(auto,1fr),column-gutter:12pt,row-gutter:12pt,align:(left,left),..(
        ("系别",vstr("department")),("教研室",vstr("unit")),("学生姓名",author),("指导教师",vstr("supervisor")),
        ("学生年级",vstr("grade")),("学号",vstr("student_id")),("论文方向",vstr("research_direction")),
      ).map(((k,x))=>(tx(15pt,song,[#k：]),tx(15pt,song,[#x]))).flatten())
    ]
  }
  if not blind and vstr("preface")!=""{for x in vstr("preface").split("\n").filter(x=>x!=""){block(width:100%,inset:(left:24pt),[ #x ])};pagebreak(weak:true)}
  if has("abstract") or has("abstract-en"){
    give-title()
    v(22pt)
    if has("abstract"){
      ha("[摘要]"); s("abstract")
      if kw("keywords")!=""{parbreak();[ #ha("[关键词]")#h(4pt)#kw("keywords") ]}
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      v(12pt)
      en("〔Abstract〕"); s("abstract-en")
      if kw("keywords_en")!=""{parbreak();[ #en("〔Keywords〕")#h(4pt)#kw("keywords_en") ]}
    }
    pagebreak(weak:true)
  }
  set page(header:mid(tx(10.5pt,song,[西安美术学院学士学位毕业论文])),footer:context{
    let q=query(pagenum).at(0,default:none)
    if q!=none{mid(tx(10.5pt,latin-serif,[#(here().page()-q.location().page()+1)]))}
  })
  [#metadata(none)<xafa-first-numbered>]
  counter(page).update(1)
  set heading(numbering:(..nums)=>{
    let a=nums.pos();let n=a.last()
    if a.len()==1{[第#numbering("一",n)章]}
    else if a.len()==2{[第#numbering("一",n)节]}
    else if a.len()==3{[#numbering("一",n).]}
    else{[（#numbering("一",n)）]}
  },supplement:none)
  show outline.entry:it=>{
    set text(font:song,size:12pt)
    block(above:base,below:base)[#it.indented(it.prefix(),it.inner())]
  }
  mid(tx(16pt,zh-sans,[目录]))
  v(base)
  outline(title:none,depth:3,indent:1.7em)
  pagebreak(weak:true)
  if not (has("abstract") or has("abstract-en")){give-title();v(base)}
  ha("[正文]")
  show heading:it=>context{
    let p=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))+h(.5em)}
    block(width:100%,above:base,below:base,sticky:true,tx(12pt,song,p+it.body,b:true))
  }
  show footnote.entry:set text(font:song,size:10.5pt)
  show quote.where(block:true):set text(font:song,size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:base,spacing:base)
  set figure(gap:5pt)
  set math.equation(numbering:"(1)")
  {
    set par(first-line-indent:(amount:24pt,all:true))
    s("body")
  }
  if has("appendix"){heading(numbering:none,[附录]);s("appendix")}
  if has("bibliography"){
    show heading:it=>block(above:base,below:base,sticky:true,ha(it.body))
    heading(numbering:none,[\[参考文献\]])
    render-bib(s("bibliography"),size:12pt,leading:base,entry-spacing:base)
  }
  if not blind and has("acknowledgements"){heading(outlined:false,numbering:none,[致谢]);s("acknowledgements")}
}
