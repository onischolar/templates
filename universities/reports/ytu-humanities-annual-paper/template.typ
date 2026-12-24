#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none {""} else {m(k)}
  let part(k)=slots.at(k,default:[])
  let exists(x)=x not in (none,[], "")
  let blind=m("is_blind")==true
  let authors=meta.at("authors",default:())
  let name=if blind {""} else if authors!=none and authors.len()>0 {authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")} else {arg("author")}
  let title=arg("title")
  let rule=0.55pt
  let cjk=latin-serif+zh-serif
  let tx(body,size:12pt,font:cjk,weight:"regular")=text(body,size:size,font:font,weight:weight)
  let plain(body)={set par(first-line-indent:0pt,justify:false);body}
  let mid(body)=align(center,plain(body))
  let bold(body,size:12pt,font:cjk)=tx(body,size:size,font:font,weight:"bold")
  let next()=pagebreak(weak:true)
  set document(title:title,author:if name=="" {()} else {(name,)})
  set page(paper:"a4",margin:(top:30mm,left:25mm,right:25mm,bottom:25mm),header:none,footer:none)
  set text(font:cjk,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:11.4pt,spacing:11.4pt,justify:true,first-line-indent:(amount:2em,all:true))
  show raw.where(block:true): oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      #v(16pt)
      分类号编号 #arg("class_number")
      #v(1fr)
      #mid(bold([烟台大学],size:26pt,font:zh-sans))
      #v(15pt)
      #mid(bold([学年论文],size:28pt,font:zh-sans))
      #v(20pt)
      #mid(bold(title,size:22pt,font:zh-sans+latin-sans))
      #if exists(m("title_en")) {v(15pt);mid(bold(m("title_en"),size:14pt,font:latin-sans+zh-sans))}
      #v(1fr)
      #align(center,block(width:77%,grid(columns:(83pt,1fr),row-gutter:14pt,align:(right+top,left+top),
        [院系：],plain(arg("school")),[专业：],plain(arg("major")),[姓 名：],plain(name),[学号：],plain(arg("student_id")), 
        [指导老师：],plain([#arg("advisor")#if exists(m("advisor_rank")) {[(#arg("advisor_rank"))]}]))))
      #v(1fr)
      #mid(if exists(m("date")) {m("date")} else {[年　月　日]})
      #v(14pt)
      #grid(columns:(1fr,1fr),[烟台大学],align(right,if exists(m("place")){m("place")}else{[完成地点]}))
      #v(12pt)
    ]
  }
  let abstract(k,title-label,kw-label,keys,en:false)={
    let a=part(k)
    let words=arg(keys)
    if exists(a) or words!=""{
      if not en or exists(m("title_en")) {mid(bold(if en {m("title_en")}else{title},size:if en{14pt}else{18pt}));v(12pt)}
      mid(bold(title-label,size:16pt));v(12pt)
      set text(font:if en{latin-serif+zh-serif}else{cjk})
      set block(above:11.7pt,below:11.7pt)
      if exists(a){a}
      if words!=""{block(plain([#bold(kw-label)#if en {words.replace("; ", ", ").replace(";", ", ")} else {words.replace(", ", "；").replace(";", "；")}]))}
      next()
    }
  }
  abstract("abstract",[摘　要],[关键词：],"keywords")
  abstract("abstract-en",[Abstract],[Key words: ],"keywords_en",en:true)
  set page(header:place(top,dy:14.9mm,block(width:100%,mid(tx([烟台大学学年论文],size:16pt,font:zh-kai)))),
    header-ascent:0pt,footer:context move(dy:-26pt,block(width:100%,mid(tx(counter(page).display("1"),size:10.5pt,font:latin-serif)))),footer-descent:15mm)
  counter(page).update(1)
  let seq(..ns)={let n=ns.pos().last();let d=ns.pos().len();
    if d==1 {numbering("一",n)+ "　　"}
    else if d==2 {"（"+numbering("一",n)+"）　"}
    else if d==3 {str(n)+".　"}
    else {"（"+str(n)+"）　"}}
  set heading(numbering:seq)
  show heading:set text(font:cjk,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:4.7pt,spacing:4.7pt)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set par(leading:17.1pt,spacing:17.1pt)
  show heading.where(level:1):set block(above:17.55pt,below:17.55pt)
  show heading.where(level:1):it=>mid(it)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:2):set block(above:9.75pt,below:9.75pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):set block(above:9.1pt,below:9.1pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:4):set block(above:7.8pt,below:7.8pt)
  set footnote(numbering:n=>if n<=20 {str.from-unicode(0x245f+n)} else if n<=35 {str.from-unicode(0x323c+n)} else if n<=50 {str.from-unicode(0x328d+n)} else {"("+str(n)+")"})
  set footnote.entry(separator:line(length:22%,stroke:rule),clearance:8pt,gap:5pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:3.2pt,spacing:3.2pt)
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let manuscript(body)={
    set table(inset:5pt,align:center)
    show table:it=>if it.stroke==none {it} else {mid(table(columns:it.columns,inset:it.inset,align:it.align,stroke:none,
      table.hline(y:0,stroke:0.8pt),table.hline(y:1,stroke:0.5pt),..it.children,table.hline(stroke:0.8pt)))}
    body
  }
  manuscript(part("body"))
  if exists(part("bibliography")){
    next()
    mid(bold([参考文献],size:18pt))
    v(23.4pt)
    plain(render-bib(part("bibliography"),size:12pt,entry-spacing:11.4pt))
  }
  if exists(part("appendix")){
    next()
    mid(bold([附录],size:18pt))
    v(17.55pt)
    manuscript(part("appendix"))
  }
  if not blind{
    page(header:none,footer:none)[
      #mid(bold([烟台大学学年论文(设计)评审表（指导教师用）],size:16pt))
      #v(18pt)
      #{table(columns:(1fr,1.35fr,0.78fr,1.4fr,0.92fr,1.3fr),stroke:rule,inset:7pt,
          align:(left,center,left,center,left,center),
          [题目],table.cell(colspan:5,plain(title)),
          [学生姓名],plain(name),[学号],plain(arg("student_id")),[专业],plain(arg("major")),
          [指导教师姓名],plain(arg("advisor")),[职称],plain(arg("advisor_rank")),[所学专业],plain(arg("advisor_major")),
          [成绩],table.cell(colspan:5,plain(arg("grade"))),
          table.cell(colspan:6)[#plain([评语：])#if exists(m("review_comment")){plain(m("review_comment"))}#v(114pt)
            #align(right,plain([指导教师（签字）：　　　　　　　　　年　　月　　日]))])
      }
    ]
  }
}
