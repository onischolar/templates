#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let exists(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let authors=meta.at("authors",default:())
  let name=if blind{""}else if authors!=none and authors.len()>0{authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")}else{arg("author")}
  let title=arg("title")
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let sans(x,size:14pt,bold:false)=text(x,font:zh-sans+latin-sans,size:size,weight:if bold{"bold"}else{"regular"})
  let br()=pagebreak(weak:true)
  set document(title:title,author:if name==""{()}else{(name,)})
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:22mm),header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:14pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind {
    page[
      #image("assets/cover-mark.png",width:207.2pt)
      #v(109pt)
      #mid(text(tracking:5.9pt,sans([实习报告],size:45pt,bold:true)))
      #v(1fr)
      #align(left,pad(left:75pt,grid(columns:(84pt,1fr),row-gutter:17.2pt,
        sans([学　院：],bold:true),plain(sans(arg("school"))),
        sans([专　业：],bold:true),plain(sans(arg("major"))),
        sans([班　级：],bold:true),plain(sans(arg("class_name"))),
        sans([姓　名：],bold:true),plain(sans(name)),
        sans([指导教师：],bold:true),plain(sans(if exists(m("advisor")){m("advisor")}else{underline([　　　　　])})),
        sans([提交日期：],bold:true),plain(sans(if exists(m("date")){m("date")}else{underline([　年　月　日])})),
      )))
      #v(66pt)
      #mid(sans([广东财经大学教务部　制],size:12pt))
    ]
    page[
      #v(95pt)
      #grid(columns:(118pt,1fr),plain(sans([姓名　#name],bold:true)),plain(sans([实习报告成绩　#arg("grade")],bold:true)))
      #v(43pt)
      #plain(sans([评语：],bold:true))
      #if exists(m("instructor_comment")){v(14pt);arg("instructor_comment")}
      #v(1fr)
      #align(right,plain(sans([指导教师（签名）　　　　　　　　　],bold:true)))
      #v(14pt)
      #align(right,plain(sans([年　　月　　日　　　　　　　　　],bold:true)))
      #v(26pt)
      #plain(sans([说明：指导教师评分后，实习报告交院（系）办公室保存。],size:9pt))
    ]
  }
  let seq(..ns)={
    let xs=ns.pos();let n=xs.last()
    if xs.len()==1{numbering("一、",n)}else if xs.len()==2{numbering("（一）",n)}
    else if xs.len()==3{str(n)+"."}else{"（"+str(n)+"）"}
  }
  set heading(numbering:seq)
  show heading:set text(font:zh-sans,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  if exists(s("body")){
    v(73pt)
    plain(sans([题目：#title],size:18pt,bold:true))
    v(57pt)
    mid(sans([目　录],size:18pt,bold:true))
    v(38pt)
    {
      show outline.entry:e=>context{
        let item=e.element;let at=item.location()
        let n=if item.numbering!=none{numbering(item.numbering,..counter(heading).at(at))}else{[]}
        link(at,block(width:100%,above:9pt,below:9pt,plain(sans([#if e.level>1{h(24pt)}#n#item.body #box(width:1fr,repeat([…])) #counter(page).at(at).first()],size:12pt))))
      }
      outline(title:none,depth:2)
    }
    br()
  }
  set page(footer:context move(dy:-21pt,block(width:100%,mid(sans(counter(page).display("1"),size:12pt,bold:true)))),footer-descent:13mm)
  counter(page).update(1)
  mid(sans(title,size:18pt,bold:true))
  v(12pt)
  if exists(s("abstract")){plain(sans([摘要],size:14pt,bold:true));s("abstract");v(8pt)}
  if exists(s("abstract-en")){plain(sans([Abstract],size:14pt,bold:true));s("abstract-en");v(8pt)}
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  s("body")
  if exists(s("bibliography")){v(8pt);mid(sans([参考文献],size:14pt,bold:true));plain(render-bib(s("bibliography"),size:12pt))}
  if exists(s("appendix")){v(8pt);mid(sans([附录],size:14pt,bold:true));s("appendix")}
}
